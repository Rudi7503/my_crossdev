# ADPX V24 – Arbeitsplan und Abnahme

Als Referenz dient das auf 16 Bit gerundete PCM der geladenen Datei. Mono wird gegen den gleichen Downmix geprüft. Alle Messungen betreffen die ungefilterte Rekonstruktion. Die 18 Modi, das ADPX-Layout und der Decoder bleiben unverändert. V23 bleibt für Vergleiche erhalten.

| Phase | Aufgabe in JavaScript | Nachweis |
|---|---|---|
| 1 | NMR aus 32 gehörorientierten Bändern je Kanal berechnen | Identität und zunehmendes Rauschen prüfen |
| 2 | Anteil gestörter Fenster, schlechtestes Prozent und Zeitmarken bestimmen | Kurze Störung in langem Testsignal lokalisieren |
| 3 | Periodische Strukturen im Fehler der linearen Frequenzachse suchen | Harmonische Störung und gleich starkes Rauschen vergleichen |
| 4 | Einsätze erkennen, Fehler davor und danach getrennt messen | Impuls mit und ohne Vorgeräusch |
| 5 | Pegel-, Phasen- und Kohärenzabweichung je Band bewerten | Pegelsprung, Phasendrehung, Dekorrelation, Mono und Stille |
| 6 | Shaping- und Stereo-Kandidaten nach denselben Kriterien vergleichen | Gleiche Größe, V23-Schutzgrenzen, Ergebnis mit Einzelwerten im JSON |
| 7 | Auffällige Stellen gezielt erneut kodieren | Nur bei korrektem Zustandsanschluss, geringerem PCM-Fehler, ohne mehr M/S-Clips und mit besserer Gesamtbewertung übernehmen |
| 8 | Unabhängig kontrollieren und Hörvergleich anbieten | Separater JS-Decoder und frequenzgewichteter Fehler, 2 × 18 Volltests, Browserprüfung und verdecktes A/B mit Referenz |

Für jede Änderung am Encoder Zeit und Qualität protokollieren. Den automatisierten Funktionstest von der noch ausstehenden subjektiven Bewertung trennen. NMR, EHS und die übrigen Modelle sind projektspezifische Näherungen. Es wird kein PEAQ-ODG oder MOS ausgewiesen.

Die Modellideen stammen aus [ITU-R BS.1387-2](https://www.itu.int/rec/R-REC-BS.1387-2-202305-I/en) und [AudioLabs Erlangen](https://www.audiolabs-erlangen.de/content/resources/aesCodingTutorial/stereoimaging.html). Für die separate Frequenzgewichtung dient [ITU-R BS.468-4, Tabelle 1](https://www.itu.int/dms_pubrec/itu-r/rec/bs/R-REC-BS.468-4-198607-I%21%21PDF-E.pdf#page=2) als Grundlage. Der RMS-Vergleich ersetzt keine normgerechte Quasi-Spitzenmessung.
