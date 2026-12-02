
UPDATE topics
SET subject_id = 'geschichte',
    title = 'Die heutige Stadt',
    description = 'Bürgermeister, Gemeinderat, Stadtverwaltung, kommunale Aufgaben und Einnahmen.'
WHERE id = 'gk_kommune'
  AND subject_id = 'gemeinschaftskunde';

UPDATE subjects
SET description = 'Augsburger Bekenntnis und die heutige Stadt: historische und kommunale Themen.',
    icon = 'landmark',
    sort_order = 3
WHERE id = 'geschichte';

UPDATE subjects SET sort_order = 4 WHERE id = 'francais';
UPDATE subjects SET sort_order = 5 WHERE id = 'physik';

DELETE FROM subjects
WHERE id = 'gemeinschaftskunde'
  AND NOT EXISTS (SELECT 1 FROM topics WHERE subject_id = 'gemeinschaftskunde');

UPDATE topics
SET title = 'Terme vereinfachen und umformen',
    description = 'Gleichartige Terme zusammenfassen, Rechengesetze anwenden, Klammern auflösen und ausklammern.'
WHERE id = 'ma_proportionalitaet';

UPDATE chapters
SET title = 'Terme und Rechengesetze',
    description = 'Terme zusammenfassen, Klammern auflösen und gemeinsame Faktoren ausklammern.'
WHERE id = 'ma_prop_ch';

INSERT OR IGNORE INTO subjects (id,title,description,icon,sort_order,is_published)
VALUES ('englisch','Englisch','Klett Green Line 3 (Bundesausgabe ab 2014) – Unit 4: Indirect Speech.','languages',6,1);

INSERT OR IGNORE INTO topics (id,subject_id,title,description,sort_order,is_published)
VALUES ('en_greenline3_u4','englisch','Green Line 3 – Unit 4: Indirect Speech','Vokabeln, Grammatik, Lese- und Schreibübungen passend zum Lehrwerk.',1,1);

INSERT OR IGNORE INTO chapters (id,topic_id,title,description,sort_order,is_published)
VALUES ('en_greenline3_u4_ch','en_greenline3_u4','Vokabeln und Grammatik','Übungen zum aktuellen Kapitel aus Green Line 3.',1,1);

INSERT OR IGNORE INTO lessons (id,chapter_id,title,content_json,sort_order,is_published)
VALUES ('en_greenline3_u4_l1','en_greenline3_u4_ch','Green Line 3 – Lernbereich','{"intro":"Hier übst du Indirect Speech: Aussagen in die indirekte Rede umformen, Zeitformen verschieben und Pronomen sowie Zeitangaben anpassen."}',1,1);

INSERT OR IGNORE INTO questions (id,lesson_id,chapter_id,question_type,prompt,explanation,answer_config_json,difficulty,points,sort_order,is_published) VALUES
('en_u4_q1','en_greenline3_u4_l1','en_greenline3_u4_ch','multiple_choice','Tom says: “I am tired.” Wie lautet die Aussage in Indirect Speech?','Bei einer Einleitung in der Vergangenheit wird das Present Simple hier zu Past Simple: “I am” wird zu “he was”.','{"options":["Tom said that he was tired.","Tom said that I am tired.","Tom says that he was tired."],"correct":"Tom said that he was tired."}','easy',1,1,1),
('en_u4_q2','en_greenline3_u4_l1','en_greenline3_u4_ch','multiple_choice','Lisa says: “I play tennis.” Welche indirekte Rede ist richtig?','Present Simple wird bei einer Vergangenheits-Einleitung normalerweise zu Past Simple: play → played.','{"options":["Lisa said that she played tennis.","Lisa said that she plays tennis.","Lisa said that she had play tennis."],"correct":"Lisa said that she played tennis."}','easy',1,2,1),
('en_u4_q3','en_greenline3_u4_l1','en_greenline3_u4_ch','multiple_choice','Ben says: “I will help you.” Wie wird “will” in der indirekten Rede normalerweise verändert?','Will wird bei der Zeitverschiebung zu would. “You” muss außerdem zum Zusammenhang passen.','{"options":["Ben said that he would help me.","Ben said that he will help you.","Ben said that he can help me."],"correct":"Ben said that he would help me."}','easy',1,3,1),
('en_u4_q4','en_greenline3_u4_l1','en_greenline3_u4_ch','multiple_choice','Anna says: “I can swim.” Welche Form passt in der indirekten Rede?','Can wird normalerweise zu could.','{"options":["Anna said that she could swim.","Anna said that she can swim.","Anna said that she would swim."],"correct":"Anna said that she could swim."}','easy',1,4,1),
('en_u4_q5','en_greenline3_u4_l1','en_greenline3_u4_ch','multiple_choice','Paul says: “I am watching TV.” Welche indirekte Rede ist richtig?','Present Continuous wird bei einer Vergangenheits-Einleitung normalerweise zu Past Continuous: am watching → was watching.','{"options":["Paul said that he was watching TV.","Paul said that he watched TV.","Paul said that he is watching TV."],"correct":"Paul said that he was watching TV."}','normal',1,5,1),
('en_u4_q6','en_greenline3_u4_l1','en_greenline3_u4_ch','multiple_choice','Mia says: “My brother is ill.” Welches Pronomen passt, wenn Mia über sich selbst spricht?','My brother wird in der indirekten Rede zu her brother, wenn Mia die sprechende Person ist.','{"options":["her brother","my brother","your brother"],"correct":"her brother"}','normal',1,6,1),
('en_u4_q7','en_greenline3_u4_l1','en_greenline3_u4_ch','multiple_choice','Welche Zeitangabe wird in der indirekten Rede häufig aus “today”?','Today wird bei einer passenden Zeitverschiebung häufig zu that day.','{"options":["that day","tomorrow","yesterday"],"correct":"that day"}','normal',1,7,1),
('en_u4_q8','en_greenline3_u4_l1','en_greenline3_u4_ch','multiple_choice','Direkte Frage: “Where do you live?” Welche indirekte Frage ist richtig?','In indirekten Fragen steht die normale Satzstellung (Subjekt vor Verb). Das Hilfsverb do fällt weg.','{"options":["He asked me where I lived.","He asked me where did I live.","He asked me where do I live."],"correct":"He asked me where I lived."}','hard',1,8,1),
('en_u4_q9','en_greenline3_u4_l1','en_greenline3_u4_ch','free_text','Setze in die indirekte Rede: “I like music.” (Emma said …)','Musterlösung: Emma said that she liked music. Achte auf she und liked.','{"acceptedAnswers":["Emma said that she liked music","Emma said she liked music"],"requiredKeywords":["emma","said","she","liked"],"minMatches":4}','normal',2,9,1),
('en_u4_q10','en_greenline3_u4_l1','en_greenline3_u4_ch','free_text','Setze in die indirekte Rede: “We will visit you tomorrow.” (They said …)','Musterlösung: They said that they would visit me the next day. Pronomen und Zeitangabe hängen vom Zusammenhang ab.','{"acceptedAnswers":["They said that they would visit me the next day","They said they would visit me the next day"],"requiredKeywords":["they","said","would","visit","next day"],"minMatches":5}','hard',2,10,1);
