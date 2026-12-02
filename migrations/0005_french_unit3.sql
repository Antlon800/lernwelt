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
