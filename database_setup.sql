-- LERNWELT – KOMPLETTE ERSTE DATENBANKEINRICHTUNG
-- Für eine noch leere Cloudflare-D1-Datenbank.
-- Dieses Skript genau einmal vollständig ausführen.
-- Fächer: Mathematik, Deutsch, Französisch, Englisch, Geschichte und Physik.
-- Lehrwerke: Softfrutti (Mathematik/Physik), Klett Découvertes (Französisch), Klett Green Line 3 (Englisch).

-- ==================== migrations/0001_initial_schema.sql ====================
-- Lernwelt: initiales Datenbankschema (Cloudflare D1 / SQLite)
PRAGMA foreign_keys = ON;

CREATE TABLE IF NOT EXISTS users (
  id TEXT PRIMARY KEY,
  email TEXT NOT NULL UNIQUE COLLATE NOCASE,
  display_name TEXT NOT NULL,
  password_hash TEXT NOT NULL,
  role TEXT NOT NULL DEFAULT 'student' CHECK (role IN ('student', 'admin')),
  created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
  is_active INTEGER NOT NULL DEFAULT 1 CHECK (is_active IN (0, 1))
);

CREATE TABLE IF NOT EXISTS sessions (
  id_hash TEXT PRIMARY KEY,
  user_id TEXT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  expires_at TEXT NOT NULL,
  created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
);
CREATE INDEX IF NOT EXISTS idx_sessions_user ON sessions(user_id);
CREATE INDEX IF NOT EXISTS idx_sessions_expiry ON sessions(expires_at);

CREATE TABLE IF NOT EXISTS subjects (
  id TEXT PRIMARY KEY,
  title TEXT NOT NULL,
  description TEXT NOT NULL DEFAULT '',
  icon TEXT NOT NULL DEFAULT 'book',
  sort_order INTEGER NOT NULL DEFAULT 0,
  is_published INTEGER NOT NULL DEFAULT 0,
  created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS topics (
  id TEXT PRIMARY KEY,
  subject_id TEXT NOT NULL REFERENCES subjects(id) ON DELETE CASCADE,
  title TEXT NOT NULL,
  description TEXT NOT NULL DEFAULT '',
  sort_order INTEGER NOT NULL DEFAULT 0,
  is_published INTEGER NOT NULL DEFAULT 0,
  UNIQUE(subject_id, title)
);

CREATE TABLE IF NOT EXISTS chapters (
  id TEXT PRIMARY KEY,
  topic_id TEXT NOT NULL REFERENCES topics(id) ON DELETE CASCADE,
  title TEXT NOT NULL,
  description TEXT NOT NULL DEFAULT '',
  sort_order INTEGER NOT NULL DEFAULT 0,
  is_published INTEGER NOT NULL DEFAULT 0
);

CREATE TABLE IF NOT EXISTS lessons (
  id TEXT PRIMARY KEY,
  chapter_id TEXT NOT NULL REFERENCES chapters(id) ON DELETE CASCADE,
  title TEXT NOT NULL,
  content_json TEXT NOT NULL DEFAULT '{}',
  sort_order INTEGER NOT NULL DEFAULT 0,
  is_published INTEGER NOT NULL DEFAULT 0,
  updated_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS questions (
  id TEXT PRIMARY KEY,
  lesson_id TEXT REFERENCES lessons(id) ON DELETE CASCADE,
  chapter_id TEXT REFERENCES chapters(id) ON DELETE CASCADE,
  question_type TEXT NOT NULL CHECK (question_type IN (
    'multiple_choice', 'free_text', 'fill_blank', 'matching',
    'true_false', 'vocabulary', 'exam'
  )),
  prompt TEXT NOT NULL,
  explanation TEXT NOT NULL DEFAULT '',
  answer_config_json TEXT NOT NULL DEFAULT '{}',
  difficulty TEXT NOT NULL DEFAULT 'normal' CHECK (difficulty IN ('easy', 'normal', 'hard')),
  points REAL NOT NULL DEFAULT 1,
  sort_order INTEGER NOT NULL DEFAULT 0,
  is_published INTEGER NOT NULL DEFAULT 0,
  CHECK (lesson_id IS NOT NULL OR chapter_id IS NOT NULL)
);
CREATE INDEX IF NOT EXISTS idx_questions_lesson ON questions(lesson_id);
CREATE INDEX IF NOT EXISTS idx_questions_chapter ON questions(chapter_id);

CREATE TABLE IF NOT EXISTS answer_concepts (
  id TEXT PRIMARY KEY,
  question_id TEXT NOT NULL REFERENCES questions(id) ON DELETE CASCADE,
  concept_label TEXT NOT NULL,
  aliases_json TEXT NOT NULL DEFAULT '[]',
  required INTEGER NOT NULL DEFAULT 1 CHECK (required IN (0, 1)),
  sort_order INTEGER NOT NULL DEFAULT 0
);

CREATE TABLE IF NOT EXISTS vocabulary_sets (
  id TEXT PRIMARY KEY,
  chapter_id TEXT NOT NULL REFERENCES chapters(id) ON DELETE CASCADE,
  title TEXT NOT NULL,
  direction TEXT NOT NULL DEFAULT 'both' CHECK (direction IN ('forward', 'reverse', 'both')),
  is_published INTEGER NOT NULL DEFAULT 0
);

CREATE TABLE IF NOT EXISTS vocabulary_items (
  id TEXT PRIMARY KEY,
  set_id TEXT NOT NULL REFERENCES vocabulary_sets(id) ON DELETE CASCADE,
  front TEXT NOT NULL,
  back TEXT NOT NULL,
  example TEXT NOT NULL DEFAULT '',
  sort_order INTEGER NOT NULL DEFAULT 0
);

CREATE TABLE IF NOT EXISTS attempts (
  id TEXT PRIMARY KEY,
  user_id TEXT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  question_id TEXT REFERENCES questions(id) ON DELETE SET NULL,
  mode TEXT NOT NULL CHECK (mode IN ('practice', 'exam', 'vocabulary')),
  user_answer TEXT NOT NULL DEFAULT '',
  is_correct INTEGER NOT NULL CHECK (is_correct IN (0, 1)),
  points_earned REAL NOT NULL DEFAULT 0,
  points_possible REAL NOT NULL DEFAULT 0,
  answered_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
);
CREATE INDEX IF NOT EXISTS idx_attempts_user_date ON attempts(user_id, answered_at);

CREATE TABLE IF NOT EXISTS learning_progress (
  user_id TEXT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  chapter_id TEXT NOT NULL REFERENCES chapters(id) ON DELETE CASCADE,
  completed_count INTEGER NOT NULL DEFAULT 0,
  correct_count INTEGER NOT NULL DEFAULT 0,
  last_position TEXT NOT NULL DEFAULT '',
  last_activity_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY(user_id, chapter_id)
);

CREATE TABLE IF NOT EXISTS exam_results (
  id TEXT PRIMARY KEY,
  user_id TEXT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  chapter_id TEXT REFERENCES chapters(id) ON DELETE SET NULL,
  title TEXT NOT NULL,
  score REAL NOT NULL DEFAULT 0,
  max_score REAL NOT NULL DEFAULT 0,
  duration_seconds INTEGER NOT NULL DEFAULT 0,
  completed_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
);
CREATE INDEX IF NOT EXISTS idx_exam_results_user ON exam_results(user_id, completed_at);

CREATE TABLE IF NOT EXISTS user_settings (
  user_id TEXT PRIMARY KEY REFERENCES users(id) ON DELETE CASCADE,
  settings_json TEXT NOT NULL DEFAULT '{}',
  updated_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- ==================== migrations/0002_auth_rate_limits.sql ====================
-- Schutz vor automatisierten Anmelde- und Registrierungsversuchen
CREATE TABLE IF NOT EXISTS auth_rate_limits (
  key_hash TEXT PRIMARY KEY,
  attempts INTEGER NOT NULL DEFAULT 0,
  window_started_at TEXT NOT NULL,
  blocked_until TEXT
);
CREATE INDEX IF NOT EXISTS idx_auth_rate_limits_blocked ON auth_rate_limits(blocked_until);

-- ==================== migrations/0003_username_auth.sql ====================
-- Lernwelt: Anmeldung künftig mit Benutzername statt E-Mail-Adresse.
-- Bestehende Konten behalten einen nutzbaren Benutzernamen auf Basis ihres bisherigen Anzeigenamens.
ALTER TABLE users ADD COLUMN username TEXT;

UPDATE users
SET username = CASE
  WHEN trim(display_name) = '' THEN 'user_' || substr(id, 1, 8)
  WHEN (
    SELECT COUNT(*) FROM users AS earlier
    WHERE lower(trim(earlier.display_name)) = lower(trim(users.display_name))
      AND earlier.id < users.id
  ) = 0 THEN trim(display_name)
  ELSE trim(display_name) || '_' || substr(id, 1, 6)
END;

CREATE UNIQUE INDEX IF NOT EXISTS idx_users_username ON users(username COLLATE NOCASE);

-- ==================== migrations/0004_owner_role.sql ====================
-- Owner-Berechtigung ergänzen. Die bestehende role-Spalte bleibt für student/admin erhalten.
-- Der partielle Unique-Index garantiert, dass es höchstens einen Owner gibt.
ALTER TABLE users ADD COLUMN is_owner INTEGER NOT NULL DEFAULT 0 CHECK (is_owner IN (0, 1));
CREATE UNIQUE INDEX IF NOT EXISTS idx_users_single_owner ON users(is_owner) WHERE is_owner = 1;

-- ==================== migrations/0005_french_unit3.sql ====================
-- Lernwelt: erste Französisch-Inhalte (Unité 3 – En famille à Grenoble)
INSERT OR IGNORE INTO subjects (id,title,description,icon,sort_order,is_published)
VALUES ('francais','Französisch','Klett Découvertes (2. Fremdsprache) – Vokabeln, Grammatik und Schreiben. Aktueller Lernstoff: Unité 3 – En famille à Grenoble.','languages',4,1);

INSERT OR IGNORE INTO topics (id,subject_id,title,description,sort_order,is_published)
VALUES ('fr_u3','francais','Unité 3 – En famille à Grenoble','Vokabeln und Grammatik der dritten Unité.',1,1);

INSERT OR IGNORE INTO chapters (id,topic_id,title,description,sort_order,is_published) VALUES
('fr_u3_vocab','fr_u3','Vokabeln','Wichtige Wörter aus Unité 3.',1,1),
('fr_u3_grammar','fr_u3','Grammatik','Savoir, devoir und passé composé mit avoir.',2,1),
('fr_u3_writing','fr_u3','Schreiben','Eigene Sätze auf Französisch formulieren.',3,1);

INSERT OR IGNORE INTO lessons (id,chapter_id,title,content_json,sort_order,is_published) VALUES
('fr_u3_vocab_l1','fr_u3_vocab','Wortschatz-Grundlage','{"intro":"Lerne die Wörter in beide Richtungen. Dies ist ein erster Grundwortschatz; die vollständige Vokabelliste wird anschließend ergänzt."}',1,1),
('fr_u3_grammar_l1','fr_u3_grammar','Savoir und devoir','{"intro":"Savoir bedeutet wissen/können. Devoir bedeutet müssen/sollen. Beide Verben sind unregelmäßig."}',1,1),
('fr_u3_grammar_l2','fr_u3_grammar','Passé composé mit avoir','{"intro":"Das passé composé besteht aus avoir im Präsens und dem participe passé. Regelmäßige -er-Verben enden auf -é. Découvrir wird zu découvert, ouvrir zu ouvert."}',2,1),
('fr_u3_writing_l1','fr_u3_writing','Eigene Sätze bilden','{"intro":"Schreibe kurze, verständliche Sätze und achte auf die richtige Verbform."}',1,1);

INSERT OR IGNORE INTO questions (id,lesson_id,chapter_id,question_type,prompt,explanation,answer_config_json,difficulty,points,sort_order,is_published) VALUES
('frq_savoir_1','fr_u3_grammar_l1','fr_u3_grammar','multiple_choice','Wie heißt „ich weiß“ auf Französisch?','Die richtige Form lautet „je sais“.','{"options":["je sais","je sait","je savons"],"correct":"je sais"}','easy',1,1,1),
('frq_savoir_2','fr_u3_grammar_l1','fr_u3_grammar','multiple_choice','Welche Form gehört zu „nous“ bei savoir?','Bei nous heißt es „nous savons“.','{"options":["nous savez","nous savons","nous savent"],"correct":"nous savons"}','normal',1,2,1),
('frq_devoir_1','fr_u3_grammar_l1','fr_u3_grammar','multiple_choice','Wie heißt „du musst“ auf Französisch?','Die Form von devoir für tu lautet „tu dois“.','{"options":["tu doit","tu dois","tu devons"],"correct":"tu dois"}','easy',1,3,1),
('frq_devoir_2','fr_u3_grammar_l1','fr_u3_grammar','multiple_choice','Welche Form ist richtig: „vous …“ (devoir)?','Bei vous heißt es „vous devez“.','{"options":["vous devons","vous devez","vous doivent"],"correct":"vous devez"}','normal',1,4,1),
('frq_pc_er_1','fr_u3_grammar_l2','fr_u3_grammar','multiple_choice','Wie lautet das participe passé von parler?','Regelmäßige Verben auf -er bilden das participe passé mit -é: parlé.','{"options":["parler","parlé","parlais"],"correct":"parlé"}','easy',1,1,1),
('frq_pc_er_2','fr_u3_grammar_l2','fr_u3_grammar','multiple_choice','Wähle die richtige Form: „J’ai …“ (regarder).','J’ai regardé = Ich habe angeschaut.','{"options":["regardé","regarder","regardais"],"correct":"regardé"}','easy',1,2,1),
('frq_decouvrir','fr_u3_grammar_l2','fr_u3_grammar','multiple_choice','Wie lautet das participe passé von découvrir?','Découvrir ist unregelmäßig: découvert.','{"options":["découvri","découvert","découvré"],"correct":"découvert"}','normal',1,3,1),
('frq_ouvrir','fr_u3_grammar_l2','fr_u3_grammar','multiple_choice','Wie lautet das participe passé von ouvrir?','Ouvrir ist unregelmäßig: ouvert.','{"options":["ouvri","ouvert","ouvré"],"correct":"ouvert"}','normal',1,4,1),
('frq_vocab_lettre','fr_u3_vocab_l1','fr_u3_vocab','multiple_choice','Was bedeutet „une lettre“?','„Une lettre“ bedeutet „ein Brief“ oder „ein Buchstabe“ – hier ist der Brief gemeint.','{"options":["ein Brief","ein Prospekt","ein Wochenende"],"correct":"ein Brief"}','easy',1,1,1),
('frq_vocab_prospectus','fr_u3_vocab_l1','fr_u3_vocab','multiple_choice','Was bedeutet „un prospectus“?','Un prospectus bedeutet ein Prospekt.','{"options":["ein Onkel","ein Prospekt","eine Tante"],"correct":"ein Prospekt"}','easy',1,2,1),
('frq_vocab_oncle','fr_u3_vocab_l1','fr_u3_vocab','multiple_choice','Was bedeutet „un oncle“?','Un oncle bedeutet ein Onkel.','{"options":["ein Onkel","eine Tante","eine Wohnung"],"correct":"ein Onkel"}','easy',1,3,1),
('frq_vocab_tante','fr_u3_vocab_l1','fr_u3_vocab','multiple_choice','Was bedeutet „une tante“?','Une tante bedeutet eine Tante.','{"options":["ein Wochenende","eine Tante","ein Brief"],"correct":"eine Tante"}','easy',1,4,1);

INSERT OR IGNORE INTO questions (id,lesson_id,chapter_id,question_type,prompt,explanation,answer_config_json,difficulty,points,sort_order,is_published) VALUES
('frq_write_meet','fr_u3_writing_l1','fr_u3_writing','multiple_choice','Wie heißt „Ich treffe meinen Onkel“ auf Französisch?','Rencontrer bedeutet treffen. „Mon oncle“ heißt mein Onkel.','{"options":["Je rencontre mon oncle.","Je découvre mon oncle.","Je dois mon oncle."],"correct":"Je rencontre mon oncle."}','normal',1,1,1),
('frq_write_visit','fr_u3_writing_l1','fr_u3_writing','multiple_choice','Welche Übersetzung ist richtig: „Wir müssen unsere Tante besuchen“?','Devoir wird bei nous zu devons.','{"options":["Nous savons visiter notre tante.","Nous devons visiter notre tante.","Nous devez visiter notre tante."],"correct":"Nous devons visiter notre tante."}','normal',1,2,1);

INSERT OR IGNORE INTO vocabulary_sets (id,chapter_id,title,direction,is_published)
VALUES ('fr_u3_vocab_set','fr_u3_vocab','Unité 3 – Grundwortschatz','both',1);

INSERT OR IGNORE INTO vocabulary_items (id,set_id,front,back,example,sort_order) VALUES
('frv_01','fr_u3_vocab_set','une lettre','ein Brief','J’écris une lettre.',1),
('frv_02','fr_u3_vocab_set','un prospectus','ein Prospekt','Je lis un prospectus.',2),
('frv_03','fr_u3_vocab_set','découvrir','entdecken','Je découvre la ville.',3),
('frv_04','fr_u3_vocab_set','rencontrer','treffen / begegnen','Je rencontre mon oncle.',4),
('frv_05','fr_u3_vocab_set','un oncle','ein Onkel','Mon oncle habite à Grenoble.',5),
('frv_06','fr_u3_vocab_set','une tante','eine Tante','Ma tante est gentille.',6),
('frv_07','fr_u3_vocab_set','savoir','wissen / können','Je sais parler français.',7),
('frv_08','fr_u3_vocab_set','un appartement','eine Wohnung','J’habite dans un appartement.',8),
('frv_09','fr_u3_vocab_set','un week-end','ein Wochenende','Bon week-end !',9),
('frv_10','fr_u3_vocab_set','devoir','müssen / sollen','Je dois travailler.',10);

-- ==================== migrations/0006_first_subject_exercises.sql ====================
-- Lernwelt: erste Übungsthemen für Mathematik, Deutsch, Geschichte und Physik
INSERT OR IGNORE INTO subjects (id,title,description,icon,sort_order,is_published) VALUES
('mathematik','Mathematik','Softfrutti – Terme vereinfachen, Rechengesetze, Klammern auflösen und Ausklammern.','calculator',1,1),
('deutsch','Deutsch','Lineare Erörterung: Argumente aufbauen und begründen.','book',2,1),
('geschichte','Geschichte','Die heutige Stadt: Bürgermeister, Gemeinderat, Stadtverwaltung und kommunale Aufgaben.','landmark',3,1),
('physik','Physik','Softfrutti – Hebelkräfte und das Hebelgesetz.','atom',5,1),
('englisch','Englisch','Klett Green Line 3 (Bundesausgabe ab 2014) – Unit 4: Indirect Speech.','languages',6,1)
;

INSERT OR IGNORE INTO topics (id,subject_id,title,description,sort_order,is_published) VALUES
('ma_proportionalitaet','mathematik','Terme vereinfachen und umformen','Gleichartige Terme zusammenfassen, Rechengesetze anwenden, Klammern auflösen und ausklammern.',1,1),
('de_erorterung','deutsch','Lineare Erörterung','Einleitung, Argumente und Schluss.',1,1),
('gk_kommune','geschichte','Die heutige Stadt','Bürgermeister, Gemeinderat, Stadtverwaltung, kommunale Aufgaben und Einnahmen.',1,1),
('phy_hebel','physik','Hebelkräfte','Drehpunkt, Hebelarme und Kräftegleichgewicht – nach eurem Softfrutti-Material.',1,1),
('en_greenline3_u4','englisch','Green Line 3 – Unit 4: Indirect Speech','Vokabeln, Grammatik, Lese- und Schreibübungen passend zum Lehrwerk.',1,1)
;

INSERT OR IGNORE INTO chapters (id,topic_id,title,description,sort_order,is_published) VALUES
('ma_prop_ch','ma_proportionalitaet','Terme und Rechengesetze','Terme zusammenfassen, Klammern auflösen und gemeinsame Faktoren ausklammern.',1,1),
('de_ero_ch','de_erorterung','Eine lineare Erörterung schreiben','Eine Meinung mit geordneten Argumenten begründen.',1,1),
('gk_kommune_ch','gk_kommune','Bürgermeister und Gemeinderat','Aufbau der heutigen Stadt, Zuständigkeiten und kommunale Aufgaben.',1,1),
('phy_hebel_ch','phy_hebel','Das Hebelgesetz','Kräfte und Abstände am Hebel berechnen.',1,1),
('en_greenline3_u4_ch','en_greenline3_u4','Vokabeln und Grammatik','Übungen zum aktuellen Kapitel aus Green Line 3.',1,1)
;

INSERT OR IGNORE INTO lessons (id,chapter_id,title,content_json,sort_order,is_published) VALUES
('ma_prop_l1','ma_prop_ch','Terme vereinfachen und ausklammern','{"intro":"Gleichartige Terme darfst du zusammenfassen: 3x + 2x = 5x. Beim Distributivgesetz gilt a(b + c) = ab + ac. Rückwärts kannst du ausklammern: 6x + 9 = 3(2x + 3). Achte auf Vorzeichen und fasse nur gleichartige Terme zusammen."}',1,1),
('de_ero_l1','de_ero_ch','Argumente überzeugend aufbauen','{"intro":"Eine lineare Erörterung beginnt mit einer Einleitung und der Fragestellung. Danach folgen Argumente in sinnvoller Reihenfolge. Ein starkes Argument besteht aus Behauptung, Begründung und Beispiel. Am Schluss steht ein begründetes Fazit."}',1,1),
('gk_kommune_l1','gk_kommune_ch','So funktioniert eine heutige Stadt','{"intro":"Die Bürgerinnen und Bürger wählen den Gemeinderat. Er entscheidet über wichtige Angelegenheiten der Stadt, etwa den Haushalt und größere Vorhaben. Der Bürgermeister leitet die Stadtverwaltung, vertritt die Stadt und führt Beschlüsse aus. Die Stadt kümmert sich unter anderem um Straßen, Schulen, Kitas, Abfall und öffentliche Einrichtungen. Zu den Einnahmen gehören Steuern, Gebühren, Beiträge und Zuweisungen."}',1,1),
('phy_hebel_l1','phy_hebel_ch','Das Hebelgesetz anwenden','{"intro":"Ein Hebel ist im Gleichgewicht, wenn die Drehmomente gleich groß sind: Kraft mal Kraftarm auf der einen Seite = Kraft mal Kraftarm auf der anderen Seite. Kurz: F1 · l1 = F2 · l2. Achte auf gleiche Einheiten für die Hebelarme."}',1,1),
('en_greenline3_u4_l1','en_greenline3_u4_ch','Green Line 3 – Lernbereich','{"intro":"Hier übst du Indirect Speech: Aussagen in die indirekte Rede umformen, Zeitformen verschieben und Pronomen sowie Zeitangaben anpassen."}',1,1)
;

INSERT OR IGNORE INTO questions (id,lesson_id,chapter_id,question_type,prompt,explanation,answer_config_json,difficulty,points,sort_order,is_published) VALUES
('ma_q1','ma_prop_l1','ma_prop_ch','multiple_choice','Fasse zusammen: 4x + 3x − 2x.','Gleichartige Terme zusammenfassen: (4 + 3 − 2)x = 5x.','{"options":["5x","9x","5x²"],"correct":"5x"}','easy',1,1,1),
('ma_q2','ma_prop_l1','ma_prop_ch','multiple_choice','Vereinfache: 3(a + 4).','Mit dem Distributivgesetz wird 3 mit beiden Klammertermen multipliziert: 3a + 12.','{"options":["3a + 4","3a + 12","a + 12"],"correct":"3a + 12"}','normal',1,2,1),
('ma_q3','ma_prop_l1','ma_prop_ch','multiple_choice','Klammere vollständig aus: 8x + 12.','Der größte gemeinsame Faktor ist 4: 8x + 12 = 4(2x + 3).','{"options":["4(2x + 3)","2(4x + 12)","4(2x + 12)"],"correct":"4(2x + 3)"}','normal',1,3,1),
('ma_q4','ma_prop_l1','ma_prop_ch','free_text','Erkläre, was gleichartige Terme sind, und nenne ein Beispiel für das Zusammenfassen.','Gleichartige Terme haben denselben Variablenteil mit denselben Exponenten, zum Beispiel 3x und 5x. Sie lassen sich zu 8x zusammenfassen.','{"requiredKeywords":["variablenteil","gleich","3x","5x","8x"],"minMatches":3}','normal',2,4,1),
('de_q1','de_ero_l1','de_ero_ch','multiple_choice','Aus welchen drei Teilen besteht ein überzeugendes Argument?','Ein Argument besteht aus Behauptung, Begründung und Beispiel/Beleg.','{"options":["Behauptung, Begründung, Beispiel","Einleitung, Überschrift, Schluss","These, Gegenargument, Quellenangabe"],"correct":"Behauptung, Begründung, Beispiel"}','easy',1,1,1),
('de_q2','de_ero_l1','de_ero_ch','multiple_choice','Was gehört in die Einleitung einer linearen Erörterung?','Die Einleitung führt zum Thema hin und nennt die Fragestellung.','{"options":["Eine Hinführung zum Thema und die Fragestellung","Alle Argumente ausführlich","Nur die eigene Schlussmeinung"],"correct":"Eine Hinführung zum Thema und die Fragestellung"}','easy',1,2,1),
('de_q3','de_ero_l1','de_ero_ch','multiple_choice','Wie ordnet man die Argumente bei einer linearen Erörterung normalerweise?','Die Argumente werden meist vom schwächeren zum stärksten Argument gesteigert.','{"options":["Vom stärksten zum schwächsten","Vom schwächeren zum stärksten","Ohne erkennbare Reihenfolge"],"correct":"Vom schwächeren zum stärksten"}','normal',1,3,1),
('de_q4','de_ero_l1','de_ero_ch','free_text','Nenne die drei Bestandteile eines Arguments.','Erwartet werden Behauptung, Begründung und Beispiel oder Beleg.','{"requiredKeywords":["behauptung","begründung","beispiel"],"minMatches":3}','easy',2,4,1),
('gk_q1','gk_kommune_l1','gk_kommune_ch','multiple_choice','Wer entscheidet in einer Stadt über wichtige kommunale Angelegenheiten?','Der Gemeinderat beziehungsweise Stadtrat ist das gewählte Vertretungsorgan und trifft wichtige Entscheidungen.','{"options":["Der Gemeinderat / Stadtrat","Die Polizei","Die Schulleitung"],"correct":"Der Gemeinderat / Stadtrat"}','easy',1,1,1),
('gk_q2','gk_kommune_l1','gk_kommune_ch','multiple_choice','Welche Aufgabe hat der Bürgermeister typischerweise?','Der Bürgermeister leitet die Verwaltung und vertritt die Stadt nach außen.','{"options":["Er leitet die Stadtverwaltung und vertritt die Stadt.","Er entscheidet allein über alle Gesetze.","Er leitet alle Schulen des Landes."],"correct":"Er leitet die Stadtverwaltung und vertritt die Stadt."}','normal',1,2,1),
('gk_q3','gk_kommune_l1','gk_kommune_ch','multiple_choice','Wie kommt der Gemeinderat normalerweise zu seinem Amt?','Der Gemeinderat wird von den Bürgerinnen und Bürgern gewählt.','{"options":["Er wird von den Bürgerinnen und Bürgern gewählt.","Er wird von der Polizei ernannt.","Er wird von den Schulen ausgelost."],"correct":"Er wird von den Bürgerinnen und Bürgern gewählt."}','easy',1,3,1),
('gk_q4','gk_kommune_l1','gk_kommune_ch','free_text','Nenne zwei Aufgaben, um die sich eine heutige Stadt oder Gemeinde kümmert.','Beispiele sind Straßen, Schulen, Kitas, Abfallentsorgung, öffentliche Einrichtungen und Stadtplanung.','{"requiredKeywords":["straße","schule","kita","abfall","öffentliche einrichtung","stadtplanung"],"minMatches":2}','normal',2,4,1),
('phy_q1','phy_hebel_l1','phy_hebel_ch','multiple_choice','Wie lautet die Formel für das Hebelgesetz im Gleichgewicht?','Die Drehmomente auf beiden Seiten sind gleich: F1 · l1 = F2 · l2.','{"options":["F1 · l1 = F2 · l2","F1 + l1 = F2 + l2","F1 : l1 = F2 : l2"],"correct":"F1 · l1 = F2 · l2"}','easy',1,1,1),
('phy_q2','phy_hebel_l1','phy_hebel_ch','multiple_choice','Eine Kraft von 4 N wirkt im Abstand von 3 cm. Wie groß ist das Drehmoment?','M = F · l = 4 N · 3 cm = 12 Ncm.','{"options":["7 Ncm","12 Ncm","1,3 Ncm"],"correct":"12 Ncm"}','normal',1,2,1),
('phy_q3','phy_hebel_l1','phy_hebel_ch','multiple_choice','Links wirken 2 N im Abstand von 6 cm. Rechts wirken 3 N. Welcher Abstand ist für Gleichgewicht nötig?','2 · 6 = 3 · l, also l = 4 cm.','{"options":["3 cm","4 cm","6 cm"],"correct":"4 cm"}','normal',1,3,1),
('phy_q4','phy_hebel_l1','phy_hebel_ch','free_text','An einem Hebel wirken 5 N im Abstand von 8 cm. Wie groß ist das Drehmoment? Schreibe auch die Einheit dazu.','M = 5 N · 8 cm = 40 Ncm.','{"acceptedAnswers":["40 Ncm","40 N cm","40"],"requiredKeywords":["40"],"minMatches":1}','normal',2,4,1);

 
-- Zusätzliche Aufgaben zu Klammern und kommunalen Aufgaben
INSERT OR IGNORE INTO questions (id,lesson_id,chapter_id,question_type,prompt,explanation,answer_config_json,difficulty,points,sort_order,is_published) VALUES
('ma_q5','ma_prop_l1','ma_prop_ch','multiple_choice','Löse die Klammer auf: −(2x − 5).','Das Minus vor der Klammer ändert beide Vorzeichen: −2x + 5.','{"options":["−2x + 5","−2x − 5","2x − 5"],"correct":"−2x + 5"}','normal',1,5,1),
('ma_q6','ma_prop_l1','ma_prop_ch','multiple_choice','Klammere den größtmöglichen gemeinsamen Faktor aus: 12a − 8.','Der größte gemeinsame Faktor ist 4: 12a − 8 = 4(3a − 2).','{"options":["4(3a − 2)","2(6a − 8)","4(3a − 8)"],"correct":"4(3a − 2)"}','normal',1,6,1),
('ma_q7','ma_prop_l1','ma_prop_ch','free_text','Vereinfache den Term: 5a + 2b − 3a.','5a − 3a = 2a. Der Term lautet 2a + 2b.','{"acceptedAnswers":["2a + 2b","2b + 2a"],"requiredKeywords":["2a","2b"],"minMatches":2}','easy',2,7,1),
('gk_q5','gk_kommune_l1','gk_kommune_ch','multiple_choice','Was ist ein Beispiel für eine freiwillige Aufgabe einer Stadt?','Eine Stadt muss bestimmte Pflichtaufgaben erfüllen. Bei freiwilligen Aufgaben kann sie stärker selbst entscheiden, zum Beispiel ob sie ein Schwimmbad oder ein Kulturangebot unterstützt.','{"options":["Ein freiwilliges Kulturangebot unterstützen","Gesetze des Bundes beschließen","Die Landesregierung wählen"],"correct":"Ein freiwilliges Kulturangebot unterstützen"}','normal',1,5,1),
('gk_q6','gk_kommune_l1','gk_kommune_ch','free_text','Nenne zwei Einnahmequellen einer Stadt oder Gemeinde.','Mögliche Antworten sind Gewerbesteuer, Grundsteuer, Gebühren, Beiträge und Zuweisungen.','{"requiredKeywords":["steuer","gebühr","beitrag","zuweisung"],"minMatches":2}','normal',2,6,1);


-- Englisch: Green Line 3 (Bundesausgabe ab 2014), Unit 4 – Indirect Speech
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
