const COOKIE="__Host-lernwelt_session", DAYS=14, ITERATIONS=100000, enc=new TextEncoder();
const json=(data,status=200,headers={})=>Response.json(data,{status,headers:{"Cache-Control":"no-store",...headers}});
function randomToken(){const a=crypto.getRandomValues(new Uint8Array(32));return btoa(String.fromCharCode(...a)).replace(/\+/g,"-").replace(/\//g,"_").replace(/=+$/g,"");}
async function digest(s){const d=await crypto.subtle.digest("SHA-256",enc.encode(s));return [...new Uint8Array(d)].map(x=>x.toString(16).padStart(2,"0")).join("");}
function readCookie(req){const s=(req.headers.get("Cookie")||"").split(";").map(x=>x.trim()).find(x=>x.startsWith(COOKIE+"="));return s?s.slice(COOKIE.length+1):"";}
const setCookie=(v,age)=>`${COOKIE}=${v}; Path=/; HttpOnly; Secure; SameSite=Lax; Max-Age=${age}`;
const b64=a=>btoa(String.fromCharCode(...new Uint8Array(a)));
const un64=s=>Uint8Array.from(atob(s),c=>c.charCodeAt(0));
async function passwordHash(password,salt=crypto.getRandomValues(new Uint8Array(16))){const k=await crypto.subtle.importKey("raw",enc.encode(password),"PBKDF2",false,["deriveBits"]);const b=await crypto.subtle.deriveBits({name:"PBKDF2",salt,iterations:ITERATIONS,hash:"SHA-256"},k,256);return `pbkdf2$${ITERATIONS}$${b64(salt)}$${b64(b)}`;}
async function verifyPassword(password,stored){const [kind,it,salt,hash]=String(stored).split("$");if(kind!=="pbkdf2"||Number(it)!==ITERATIONS)return false;const k=await crypto.subtle.importKey("raw",enc.encode(password),"PBKDF2",false,["deriveBits"]);const b=new Uint8Array(await crypto.subtle.deriveBits({name:"PBKDF2",salt:un64(salt),iterations:ITERATIONS,hash:"SHA-256"},k,256)),e=un64(hash);let diff=b.length^e.length;for(let i=0;i<Math.min(b.length,e.length);i++)diff|=b[i]^e[i];return diff===0;}
function publicUser(u){return {id:u.id,username:u.username||u.display_name,displayName:u.username||u.display_name,role:Number(u.is_owner)===1?"owner":u.role};}
async function userFor(req,env){const t=readCookie(req);if(!t)return null;return await env.DB.prepare("SELECT u.id,u.username,u.display_name,u.role,u.is_owner FROM sessions s JOIN users u ON u.id=s.user_id WHERE s.id_hash=? AND julianday(s.expires_at) > julianday('now') AND u.is_active=1").bind(await digest(t)).first();}
async function newSession(user,env){const t=randomToken(),expiry=new Date(Date.now()+DAYS*86400000).toISOString();await env.DB.prepare("INSERT INTO sessions(id_hash,user_id,expires_at) VALUES(?,?,?)").bind(await digest(t),user.id,expiry).run();return t;}
async function allowAttempt(req,identifier,env,kind){const ip=req.headers.get("CF-Connecting-IP")||"unknown",key=await digest(kind+":"+ip+":"+identifier.toLowerCase()),now=new Date();const r=await env.DB.prepare("SELECT attempts,window_started_at,blocked_until FROM auth_rate_limits WHERE key_hash=?").bind(key).first();if(r?.blocked_until&&new Date(r.blocked_until)>now)return false;const reset=!r||now-new Date(r.window_started_at)>900000,n=reset?1:Number(r.attempts)+1,blocked=n>=8?new Date(now.getTime()+900000).toISOString():null;await env.DB.prepare("INSERT INTO auth_rate_limits(key_hash,attempts,window_started_at,blocked_until) VALUES(?,?,?,?) ON CONFLICT(key_hash) DO UPDATE SET attempts=excluded.attempts,window_started_at=excluded.window_started_at,blocked_until=excluded.blocked_until").bind(key,n,reset?now.toISOString():r.window_started_at,blocked).run();return !blocked;}
async function auth(req,env,url){const p=url.pathname;
 if(p==="/api/me"&&req.method==="GET"){const u=await userFor(req,env);return json({user:u?publicUser(u):null});}
 if(p==="/api/learning/subject"&&req.method==="GET"){
  const user=await userFor(req,env);if(!user)return json({error:"Bitte melde dich zuerst an."},401);
  const subjectId=String(url.searchParams.get("subjectId")||"");
  const subject=await env.DB.prepare("SELECT id,title,description FROM subjects WHERE id=? AND is_published=1").bind(subjectId).first();
  if(!subject)return json({error:"Fach nicht gefunden."},404);
  const lessons=await env.DB.prepare("SELECT l.id,l.title,l.content_json,c.id AS chapter_id,c.title AS chapter_title FROM lessons l JOIN chapters c ON c.id=l.chapter_id JOIN topics t ON t.id=c.topic_id WHERE t.subject_id=? AND l.is_published=1 ORDER BY t.sort_order,c.sort_order,l.sort_order").bind(subjectId).all();
  const questions=await env.DB.prepare("SELECT q.id,q.lesson_id,q.prompt,q.question_type,q.answer_config_json,q.difficulty,q.points FROM questions q JOIN lessons l ON l.id=q.lesson_id JOIN chapters c ON c.id=l.chapter_id JOIN topics t ON t.id=c.topic_id WHERE t.subject_id=? AND q.is_published=1 ORDER BY t.sort_order,c.sort_order,l.sort_order,q.sort_order").bind(subjectId).all();
  const shaped=(questions.results||[]).map(q=>{let cfg={};try{cfg=JSON.parse(q.answer_config_json||"{}");}catch{}return {id:q.id,lessonId:q.lesson_id,prompt:q.prompt,type:q.question_type,difficulty:q.difficulty,points:q.points,options:cfg.options||[]};});
  return json({subject,lessons:(lessons.results||[]).map(l=>{let content={};try{content=JSON.parse(l.content_json||"{}");}catch{}return {id:l.id,title:l.title,intro:content.intro||"",chapterId:l.chapter_id,chapterTitle:l.chapter_title,questions:shaped.filter(q=>q.lessonId===l.id)};})});
 }
 if(p==="/api/learning/french"&&req.method==="GET"){
  const user=await userFor(req,env);if(!user)return json({error:"Bitte melde dich zuerst an."},401);
  const lessons=await env.DB.prepare("SELECT l.id,l.title,l.content_json,c.id AS chapter_id,c.title AS chapter_title FROM lessons l JOIN chapters c ON c.id=l.chapter_id JOIN topics t ON t.id=c.topic_id WHERE t.subject_id='francais' AND l.is_published=1 ORDER BY c.sort_order,l.sort_order").all();
  const questions=await env.DB.prepare("SELECT q.id,q.lesson_id,q.prompt,q.question_type,q.answer_config_json,q.difficulty,q.points FROM questions q JOIN lessons l ON l.id=q.lesson_id JOIN chapters c ON c.id=l.chapter_id JOIN topics t ON t.id=c.topic_id WHERE t.subject_id='francais' AND q.is_published=1 ORDER BY c.sort_order,l.sort_order,q.sort_order").all();
  const items=await env.DB.prepare("SELECT v.id,v.front,v.back,v.example FROM vocabulary_items v JOIN vocabulary_sets s ON s.id=v.set_id WHERE s.id='fr_u3_vocab_set' AND s.is_published=1 ORDER BY v.sort_order").all();
  const shaped=(questions.results||[]).map(q=>{let cfg={};try{cfg=JSON.parse(q.answer_config_json||"{}");}catch{}return {id:q.id,lessonId:q.lesson_id,prompt:q.prompt,type:q.question_type,difficulty:q.difficulty,points:q.points,options:cfg.options||[]};});
  return json({lessons:(lessons.results||[]).map(l=>{let content={};try{content=JSON.parse(l.content_json||"{}");}catch{}return {id:l.id,title:l.title,intro:content.intro||"",chapterId:l.chapter_id,chapterTitle:l.chapter_title,questions:shaped.filter(q=>q.lessonId===l.id)};}),vocabulary:items.results||[]});
 }
 if(p==="/api/learning/answer"&&req.method==="POST"){
  const user=await userFor(req,env);if(!user)return json({error:"Bitte melde dich zuerst an."},401);
  let b;try{b=await req.json();}catch{return json({error:"Ungültige Anfrage."},400);}
  const q=await env.DB.prepare("SELECT q.id,q.chapter_id,q.question_type,q.answer_config_json,q.explanation,q.points FROM questions q WHERE q.id=? AND q.is_published=1").bind(String(b.questionId||"")).first();
  if(!q)return json({error:"Aufgabe nicht gefunden."},404);
  let cfg={};try{cfg=JSON.parse(q.answer_config_json||"{}");}catch{}
  const submitted=String(b.answer||"").trim(),correct=String(cfg.correct||"").trim();
  const norm=s=>String(s).normalize("NFD").replace(/[\\u0300-\\u036f]/g,"").toLocaleLowerCase("de").replace(/[’']/g,"'").replace(/[^\\p{L}\\p{N}]+/gu," ").trim();
  let isCorrect=false;
  if(q.question_type==="free_text"){
   const exact=(cfg.acceptedAnswers||[]).some(a=>norm(a)===norm(submitted));
   const keys=Array.isArray(cfg.requiredKeywords)?cfg.requiredKeywords:[];
   const matched=keys.filter(k=>norm(submitted).includes(norm(k))).length;
   isCorrect=Boolean(submitted&&(exact||(keys.length>0&&matched>=Number(cfg.minMatches||keys.length))));
  }else isCorrect=Boolean(submitted&&correct&&norm(submitted)===norm(correct));
  await env.DB.prepare("INSERT INTO attempts(id,user_id,question_id,mode,user_answer,is_correct,points_earned,points_possible) VALUES(?,?,?,?,?,?,?,?)").bind(crypto.randomUUID(),user.id,q.id,"practice",submitted,isCorrect?1:0,isCorrect?Number(q.points):0,Number(q.points)).run();
  await env.DB.prepare("INSERT INTO learning_progress(user_id,chapter_id,completed_count,correct_count,last_position,last_activity_at) VALUES(?,?,1,?,?,CURRENT_TIMESTAMP) ON CONFLICT(user_id,chapter_id) DO UPDATE SET completed_count=completed_count+1,correct_count=correct_count+excluded.correct_count,last_position=excluded.last_position,last_activity_at=CURRENT_TIMESTAMP").bind(user.id,q.chapter_id,isCorrect?1:0,q.id).run();
  return json({isCorrect,correctAnswer:correct,explanation:q.explanation||""});
 }
 if(p==="/api/owner/users"){
  const owner=await userFor(req,env);if(!owner||Number(owner.is_owner)!==1)return json({error:"Nur der Owner darf Benutzerrollen verwalten."},403);
  if(req.method==="GET"){const rows=await env.DB.prepare("SELECT id,username,display_name,role,is_owner,created_at FROM users WHERE is_active=1 ORDER BY created_at ASC").all();return json({users:(rows.results||[]).map(u=>({...publicUser(u),createdAt:u.created_at}))});}
  if(req.method==="PATCH"){
   const origin=req.headers.get("Origin");if(origin&&origin!==url.origin)return json({error:"Ungültige Anfragequelle."},403);
   let b;try{b=await req.json();}catch{return json({error:"Ungültige Anfrage."},400);}
   const targetId=String(b.userId||""),role=String(b.role||"");if(!targetId||!["student","admin"].includes(role))return json({error:"Ungültige Rollenänderung."},400);
   if(targetId===owner.id)return json({error:"Deine eigene Owner-Rolle kann hier nicht geändert werden."},400);
   const target=await env.DB.prepare("SELECT id,is_owner FROM users WHERE id=? AND is_active=1").bind(targetId).first();if(!target)return json({error:"Benutzer nicht gefunden."},404);
   if(Number(target.is_owner)===1)return json({error:"Die Owner-Rolle kann nicht geändert werden."},403);
   await env.DB.prepare("UPDATE users SET role=?,updated_at=CURRENT_TIMESTAMP WHERE id=?").bind(role,targetId).run();
   return json({ok:true});
  }
  return json({error:"Methode nicht erlaubt."},405,{Allow:"GET, PATCH"});
 }
 if(!["/api/register","/api/login","/api/logout"].includes(p))return null;
 if(req.method!=="POST")return json({error:"Methode nicht erlaubt."},405,{Allow:"POST"});
 const origin=req.headers.get("Origin");if(origin&&origin!==url.origin)return json({error:"Ungültige Anfragequelle."},403);
 if(p==="/api/logout"){const t=readCookie(req);if(t)await env.DB.prepare("DELETE FROM sessions WHERE id_hash=?").bind(await digest(t)).run();return json({ok:true},200,{"Set-Cookie":setCookie("",0)});}
 let b;try{b=await req.json();}catch{return json({error:"Ungültige Anfrage."},400);}
 const username=String(b.username||b.displayName||"").trim().replace(/\s+/g," "),pw=String(b.password||"");
 if(username.length<2||username.length>30)return json({error:"Der Benutzername muss 2 bis 30 Zeichen lang sein."},400);
 if(pw.length<10||pw.length>200)return json({error:"Das Passwort muss mindestens 10 Zeichen lang sein."},400);
 if(!await allowAttempt(req,username,env,p==="/api/register"?"register":"login"))return json({error:"Zu viele Versuche. Bitte warte 15 Minuten."},429);
 if(p==="/api/register"){
  if(!/^[\p{L}\p{N}_.-]{2,30}$/u.test(username))return json({error:"Erlaubt sind Buchstaben, Zahlen, Punkt, Bindestrich und Unterstrich (2 bis 30 Zeichen)."},400);
  const exists=await env.DB.prepare("SELECT id FROM users WHERE username=? COLLATE NOCASE").bind(username).first();if(exists)return json({error:"Dieser Benutzername ist bereits vergeben. Bitte wähle einen anderen."},409);
  const codeValid=Boolean(env.ADMIN_SIGNUP_CODE&&b.adminCode&&String(b.adminCode)===env.ADMIN_SIGNUP_CODE);
  const existingOwner=await env.DB.prepare("SELECT id FROM users WHERE is_owner=1 LIMIT 1").first();
  const isOwner=codeValid&&!existingOwner;
  const u={id:crypto.randomUUID(),username,display_name:username,role:"student",is_owner:isOwner?1:0};
  const internalEmail=username.toLowerCase()+"@accounts.lernwelt.invalid";
  try{await env.DB.prepare("INSERT INTO users(id,email,username,display_name,password_hash,role,is_owner) VALUES(?,?,?,?,?,?,?)").bind(u.id,internalEmail,username,username,await passwordHash(pw),u.role,u.is_owner).run();}catch(e){console.error("Lernwelt registration insert:",e);return json({error:"Konto konnte nicht gespeichert werden. Bitte prüfe die Datenbankmigrationen."},500);}
  const t=await newSession(u,env);return json({ok:true,user:publicUser(u)},201,{"Set-Cookie":setCookie(t,DAYS*86400)});
 }
 const u=await env.DB.prepare("SELECT id,username,display_name,role,is_owner,password_hash FROM users WHERE username=? COLLATE NOCASE AND is_active=1").bind(username).first();
 if(!u||!await verifyPassword(pw,u.password_hash))return json({error:"Benutzername oder Passwort ist falsch."},401);
 const t=await newSession(u,env);return json({ok:true,user:publicUser(u)},200,{"Set-Cookie":setCookie(t,DAYS*86400)});
}
export default {async fetch(req,env){const url=new URL(req.url);if(url.pathname==="/api/health"){let ready=false;try{await env.DB.prepare("SELECT 1 AS ok").first();ready=true;}catch{}return json({status:"ok",app:"Lernwelt",databaseConfigured:Boolean(env.DB),databaseReady:ready});}
 if(url.pathname.startsWith("/api/")){try{const r=await auth(req,env,url);return r||json({error:"Dieser API-Endpunkt ist noch nicht eingerichtet."},404);}catch(e){console.error("Lernwelt API:",e);return json({error:"Serverfehler. Bitte versuche es später erneut."},500);}}
 return env.ASSETS.fetch(req);
}};