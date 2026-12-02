-- Lernwelt: erste Übungsthemen für Mathematik, Deutsch, Geschichte und Physik
INSERT OR IGNORE INTO subjects (id,title,description,icon,sort_order,is_published) VALUES
('mathematik','Mathematik','Softfrutti – Terme vereinfachen, Rechengesetze, Klammern auflösen und Ausklammern.','calculator',1,1),
('deutsch','Deutsch','Lineare Erörterung: Argumente aufbauen und begründen.','book',2,1),
('geschichte','Geschichte','Die heutige Stadt: Bürgermeister, Gemeinderat, Stadtverwaltung und kommunale Aufgaben.','landmark',3,1),
('physik','Physik','Softfrutti – Hebelkräfte und das Hebelgesetz.','atom',5,1),
('englisch','Englisch','Klett Green Line 4 – Vokabeln, Grammatik und aktuelle Units.','languages',6,1)
;

INSERT OR IGNORE INTO topics (id,subject_id,title,description,sort_order,is_published) VALUES
('ma_proportionalitaet','mathematik','Terme vereinfachen und umformen','Gleichartige Terme zusammenfassen, Rechengesetze anwenden, Klammern auflösen und ausklammern.',1,1),
('de_erorterung','deutsch','Lineare Erörterung','Einleitung, Argumente und Schluss.',1,1),
('gk_kommune','geschichte','Die heutige Stadt','Bürgermeister, Gemeinderat, Stadtverwaltung, kommunale Aufgaben und Einnahmen.',1,1),
('phy_hebel','physik','Hebelkräfte','Drehpunkt, Hebelarme und Kräftegleichgewicht – nach eurem Softfrutti-Material.',1,1),
('en_greenline4','englisch','Green Line 4 – aktuelle Unit','Vokabeln, Grammatik, Lese- und Schreibübungen passend zum Lehrwerk.',1,1)
;

INSERT OR IGNORE INTO chapters (id,topic_id,title,description,sort_order,is_published) VALUES
('ma_prop_ch','ma_proportionalitaet','Terme und Rechengesetze','Terme zusammenfassen, Klammern auflösen und gemeinsame Faktoren ausklammern.',1,1),
('de_ero_ch','de_erorterung','Eine lineare Erörterung schreiben','Eine Meinung mit geordneten Argumenten begründen.',1,1),
('gk_kommune_ch','gk_kommune','Bürgermeister und Gemeinderat','Aufbau der heutigen Stadt, Zuständigkeiten und kommunale Aufgaben.',1,1),
('phy_hebel_ch','phy_hebel','Das Hebelgesetz','Kräfte und Abstände am Hebel berechnen.',1,1),
('en_greenline4_ch','en_greenline4','Vokabeln und Grammatik','Übungen zum aktuellen Kapitel aus Green Line 4.',1,1)
;

INSERT OR IGNORE INTO lessons (id,chapter_id,title,content_json,sort_order,is_published) VALUES
('ma_prop_l1','ma_prop_ch','Terme vereinfachen und ausklammern','{"intro":"Gleichartige Terme darfst du zusammenfassen: 3x + 2x = 5x. Beim Distributivgesetz gilt a(b + c) = ab + ac. Rückwärts kannst du ausklammern: 6x + 9 = 3(2x + 3). Achte auf Vorzeichen und fasse nur gleichartige Terme zusammen."}',1,1),
('de_ero_l1','de_ero_ch','Argumente überzeugend aufbauen','{"intro":"Eine lineare Erörterung beginnt mit einer Einleitung und der Fragestellung. Danach folgen Argumente in sinnvoller Reihenfolge. Ein starkes Argument besteht aus Behauptung, Begründung und Beispiel. Am Schluss steht ein begründetes Fazit."}',1,1),
('gk_kommune_l1','gk_kommune_ch','So funktioniert eine heutige Stadt','{"intro":"Die Bürgerinnen und Bürger wählen den Gemeinderat. Er entscheidet über wichtige Angelegenheiten der Stadt, etwa den Haushalt und größere Vorhaben. Der Bürgermeister leitet die Stadtverwaltung, vertritt die Stadt und führt Beschlüsse aus. Die Stadt kümmert sich unter anderem um Straßen, Schulen, Kitas, Abfall und öffentliche Einrichtungen. Zu den Einnahmen gehören Steuern, Gebühren, Beiträge und Zuweisungen."}',1,1),
('phy_hebel_l1','phy_hebel_ch','Das Hebelgesetz anwenden','{"intro":"Ein Hebel ist im Gleichgewicht, wenn die Drehmomente gleich groß sind: Kraft mal Kraftarm auf der einen Seite = Kraft mal Kraftarm auf der anderen Seite. Kurz: F1 · l1 = F2 · l2. Achte auf gleiche Einheiten für die Hebelarme."}',1,1),
('en_greenline4_l1','en_greenline4_ch','Green Line 4 – Lernbereich','{"intro":"Hier kommen die Vokabeln, Grammatikregeln und Übungen zu eurer aktuellen Unit aus Green Line 4 hinein."}',1,1)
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
