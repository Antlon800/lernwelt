-- Lernwelt: Themen an den aktuellen Unterricht anpassen
-- Mathematik: Terme vereinfachen, Rechengesetze und Ausklammern
UPDATE topics SET title='Terme vereinfachen und umformen',
 description='Terme zusammenfassen, Rechengesetze anwenden, Klammern auflösen und ausklammern.'
 WHERE id='ma_proportionalitaet';
UPDATE chapters SET title='Terme und Rechengesetze',
 description='Gleichartige Terme zusammenfassen, Klammern auflösen und gemeinsame Faktoren ausklammern.'
 WHERE id='ma_prop_ch';
UPDATE lessons SET title='Terme vereinfachen und ausklammern',
 content_json='{"intro":"Gleichartige Terme darfst du zusammenfassen: 3x + 2x = 5x. Beim Distributivgesetz gilt a(b + c) = ab + ac. Rückwärts kannst du ausklammern: 6x + 9 = 3(2x + 3). Achte auf Vorzeichen und darauf, nur gleichartige Terme zusammenzufassen."}'
 WHERE id='ma_prop_l1';

UPDATE questions SET prompt='Fasse zusammen: 4x + 3x − 2x.',
 explanation='Gleichartige Terme zusammenfassen: (4 + 3 − 2)x = 5x.',
 answer_config_json='{"options":["5x","9x","5x²"],"correct":"5x"}'
 WHERE id='ma_q1';
UPDATE questions SET prompt='Vereinfache: 3(a + 4).',
 explanation='Mit dem Distributivgesetz wird 3 mit beiden Klammertermen multipliziert: 3a + 12.',
 answer_config_json='{"options":["3a + 4","3a + 12","a + 12"],"correct":"3a + 12"}'
 WHERE id='ma_q2';
UPDATE questions SET prompt='Klammere vollständig aus: 8x + 12.',
 explanation='Der größte gemeinsame Faktor ist 4: 8x + 12 = 4(2x + 3).',
 answer_config_json='{"options":["4(2x + 3)","2(4x + 12)","4(2x + 12)"],"correct":"4(2x + 3)"}'
 WHERE id='ma_q3';
UPDATE questions SET prompt='Erkläre kurz, was gleichartige Terme sind, und nenne ein Beispiel für das Zusammenfassen.',
 explanation='Gleichartige Terme haben denselben Variablenteil mit denselben Exponenten, zum Beispiel 3x und 5x. Sie lassen sich zu 8x zusammenfassen.',
 answer_config_json='{"requiredKeywords":["variablenteil","gleich","3x","5x","8x"],"minMatches":3}'
 WHERE id='ma_q4';

-- Geschichte: heutige Stadt, Bürgermeister und Gemeinderat
UPDATE topics SET title='Die heutige Stadt',
 description='Aufbau und Aufgaben einer heutigen Stadt sowie die Arbeit von Bürgermeister und Gemeinderat.'
 WHERE id='ge_aug_topic';
UPDATE chapters SET title='Bürgermeister und Gemeinderat',
 description='Wer leitet die Stadt, wer entscheidet und wie werden die Vertreter gewählt?'
 WHERE id='ge_aug_ch';
UPDATE lessons SET title='So funktioniert eine heutige Stadt',
 content_json='{"intro":"Die Bürgerinnen und Bürger wählen den Gemeinderat. Er entscheidet über wichtige Angelegenheiten der Stadt, zum Beispiel den Haushalt und größere Vorhaben. Der Bürgermeister wird je nach Bundesland direkt von den Bürgerinnen und Bürgern gewählt oder nach den dort geltenden Regeln bestimmt. Er leitet die Stadtverwaltung, vertritt die Stadt und führt die Beschlüsse aus. Die Stadt kümmert sich unter anderem um Straßen, Schulen, Kitas, Abfall und öffentliche Einrichtungen."}'
 WHERE id='ge_aug_l1';
UPDATE questions SET prompt='Wer entscheidet in einer Stadt über wichtige kommunale Angelegenheiten?',
 explanation='Der Gemeinderat beziehungsweise Stadtrat ist das gewählte Vertretungsorgan und trifft wichtige Entscheidungen.',
 answer_config_json='{"options":["Der Gemeinderat / Stadtrat","Die Polizei","Die Schulleitung"],"correct":"Der Gemeinderat / Stadtrat"}'
 WHERE id='ge_q1';
UPDATE questions SET prompt='Welche Aufgabe hat der Bürgermeister typischerweise?',
 explanation='Der Bürgermeister leitet die Verwaltung und vertritt die Stadt nach außen.',
 answer_config_json='{"options":["Er leitet die Stadtverwaltung und vertritt die Stadt.","Er entscheidet allein über alle Gesetze.","Er leitet alle Schulen des Landes."],"correct":"Er leitet die Stadtverwaltung und vertritt die Stadt."}'
 WHERE id='ge_q2';
UPDATE questions SET prompt='Wie kommt der Gemeinderat normalerweise zu seinem Amt?',
 explanation='Der Gemeinderat wird von den Bürgerinnen und Bürgern gewählt.',
 answer_config_json='{"options":["Er wird von den Bürgerinnen und Bürgern gewählt.","Er wird von der Polizei ernannt.","Er wird von den Schulen ausgelost."],"correct":"Er wird von den Bürgerinnen und Bürgern gewählt."}'
 WHERE id='ge_q3';
UPDATE questions SET prompt='Nenne zwei Aufgaben, um die sich eine heutige Stadt oder Gemeinde kümmert.',
 explanation='Beispiele sind Straßen, Schulen, Kitas, Abfallentsorgung, öffentliche Einrichtungen und Stadtplanung.',
 answer_config_json='{"requiredKeywords":["straße","schule","kita","abfall","öffentliche einrichtung","stadtplanung"],"minMatches":2}'
 WHERE id='ge_q4';


-- Gemeinschaftskunde behandelt dasselbe aktuelle Thema: die heutige Stadt
UPDATE topics SET title='Die heutige Stadt',
 description='Bürgermeister, Gemeinderat, Stadtverwaltung und Aufgaben der Stadt.'
 WHERE id='gk_kommune';
UPDATE chapters SET title='Bürgermeister und Gemeinderat',
 description='Aufbau der heutigen Stadt und Zusammenarbeit ihrer Organe.'
 WHERE id='gk_kommune_ch';
UPDATE lessons SET title='So funktioniert eine heutige Stadt',
 content_json='{"intro":"Die Bürgerinnen und Bürger wählen den Gemeinderat. Er entscheidet über wichtige Angelegenheiten der Stadt, zum Beispiel den Haushalt und größere Vorhaben. Der Bürgermeister leitet die Stadtverwaltung, vertritt die Stadt und führt Beschlüsse aus. Die Stadt kümmert sich unter anderem um Straßen, Schulen, Kitas, Abfall und öffentliche Einrichtungen."}'
 WHERE id='gk_kommune_l1';
UPDATE questions SET prompt='Wer entscheidet in einer Stadt über wichtige kommunale Angelegenheiten?',
 explanation='Der Gemeinderat beziehungsweise Stadtrat ist das gewählte Vertretungsorgan und trifft wichtige Entscheidungen.',
 answer_config_json='{"options":["Der Gemeinderat / Stadtrat","Die Polizei","Die Schulleitung"],"correct":"Der Gemeinderat / Stadtrat"}'
 WHERE id='gk_q1';
UPDATE questions SET prompt='Welche Aufgabe hat der Bürgermeister typischerweise?',
 explanation='Der Bürgermeister leitet die Verwaltung und vertritt die Stadt nach außen.',
 answer_config_json='{"options":["Er leitet die Stadtverwaltung und vertritt die Stadt.","Er entscheidet allein über alle Gesetze.","Er leitet alle Schulen des Landes."],"correct":"Er leitet die Stadtverwaltung und vertritt die Stadt."}'
 WHERE id='gk_q2';
UPDATE questions SET prompt='Wie kommt der Gemeinderat normalerweise zu seinem Amt?',
 explanation='Der Gemeinderat wird von den Bürgerinnen und Bürgern gewählt.',
 answer_config_json='{"options":["Er wird von den Bürgerinnen und Bürgern gewählt.","Er wird von der Polizei ernannt.","Er wird von den Schulen ausgelost."],"correct":"Er wird von den Bürgerinnen und Bürgern gewählt."}'
 WHERE id='gk_q3';
UPDATE questions SET prompt='Nenne zwei Aufgaben, um die sich eine heutige Stadt oder Gemeinde kümmert.',
 explanation='Beispiele sind Straßen, Schulen, Kitas, Abfallentsorgung, öffentliche Einrichtungen und Stadtplanung.',
 answer_config_json='{"requiredKeywords":["straße","schule","kita","abfall","öffentliche einrichtung","stadtplanung"],"minMatches":2}'
 WHERE id='gk_q4';
