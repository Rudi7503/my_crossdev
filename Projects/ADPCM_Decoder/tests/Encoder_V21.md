# ADPX Studio V21

[Encoder_V21.html](../Encoder_V21.html) im Browser öffnen. Die Bedienung entspricht [V20](Encoder_V20.md). Die JS-Datei im HTML arbeitet lokal. V20 bleibt zum Vergleich erhalten. Als Einstieg 4 Bit, Normal, Shaping aus und Bypass wählen. Mit Stereo-Automatik werden bei gleichem Bitbudget auch 4-Bit-M/S und 5+3 M/S bewertet. Zum Vergleich der beiden Rohfassungen dient der pegelangepasste Blindtest.

## Änderungen

- Die Trellis-Suche hält die Pfade über 256 Frames offen. Die Basisbreite ist wählbar. Bei einem Sprung über 512 PCM-Einheiten und dem Sechsfachen des geglätteten Änderungspegels bleiben ab acht Frames davor kurz bis zu 64 Pfade erhalten. Dadurch kann der Encoder den Step-Index vor dem Sprung anpassen.
- Die Rangfolge berücksichtigt zusätzlich den minimal unvermeidlichen Amplitudenfehler der nächsten zwei Frames aus den jeweils maximal erreichbaren Schritten. In die laufende Summe gehen nur bereits realisierte Kosten ein. Bei Shaping ist die Vorschau eine Heuristik.
- Innerhalb einer Vorzeichengruppe steigt die Delta-Magnitude monoton. Wenn schon der Rohfehler jenseits des Ziels die Kostengrenze erreicht, entfallen größere Codes. Gleiche L/R-Kanäle benötigen nur eine Suche. Bei reinem Nullsignal ab 4 Bit im unabhängigen Modus genügt Code 0 mit Startindex 0.
- Beim MP3-Import prüft V21 nach einem möglichen ID3v2-Tag zwei aufeinanderfolgende Layer-III-Header. Der Browser dekodiert mit der erkannten Rate. Ohne bestätigte Header gilt die Browser-Rate. Ein MP3 ist bereits verlustbehaftet. Die Metriken beziehen sich auf das dekodierte PCM.

## Messungen

[CSV aller Versuche](encoder-mp3.csv). Nur Messwerte, keine Audiodaten. Die MP3s stammen aus dem lokalen Ordner audiodecoder/build und sind keine mitgelieferten Testdaten. Chrome dekodierte für den direkten Versionsvergleich einheitlich auf 44.100 Hz. Die Messung unter Node.js umfasst den JS-Worker inklusive Analyse, ohne MP3-Import, einmal Aufwärmen und drei Durchläufe, Median. Start und Anzahl sind in PCM-Frames angegeben. 4 Bit, acht Basispfade, Shaping aus, Bypass. Bei jedem Durchlauf der Testreihe wird die letzte Datei durch einen getrennten JS-Bitreader geprüft.

| 5 s L/R, je 220.521 Byte | Zeit V20 → V21 | SNR V20 → V21 | Größter absoluter Fehler V20 → V21 |
|---|---:|---:|---:|
| audsong | 660 → 688 ms | 49,75 → 50,05 dB | 679 → 256 |
| apollo-cut | 717 → 697 ms | 54,09 → 54,62 dB | 567 → 545 |

Music20 ist die Referenz, Burst der Endstand. Die kurzen Ausschnitte starten jeweils bei einem Drittel der nach Abzug der Ausschnittslänge übrigen Frames. Sie sind keine unabhängigen Musikstücke. Für die Ein-Sekunden-Vergleiche gehören V20 und Final sowie Auto20 und FinalAuto zusammen. Auf allen sechs nicht stillen Ausschnitten stieg der Gesamt-SNR. Der Spitzenfehler bei audpulse stieg in L/R von 1.738 auf 1.973, mit Automatik sank er von 1.724 auf 1.512. Bei Stille bedeutet SNR 0 im Log null Signal und null Fehler. Laufzeiten schwanken und V21 ist nicht durchgängig schneller. Ein Hörvorteil wurde nicht durch menschliche Blindtests bestätigt.

Zwischenstände im Log sind Reach und Reach4 (Vorausschau), Long64 und Long256 (Suchfenster und Abbruch), Attack (breitere Suche), V21 und Auto21 (Import), Music21 (längerer Ausschnitt), Peak (Fehlerstrafe) und Double (zwei Folgeschritte). Die Fehlerstrafe allein brachte keinen Vorteil. Jeder Endstand behält die ADPX-Bytezahl bei derselben Rate und Frameanzahl bei.

Chrome-Export mit nativer Rate und festem Modus, je ein Lauf inklusive Workerstart und Analyse

| Eingabe | Hz | Frames | Zeit | SNR | Bytes |
|---|---:|---:|---:|---:|---:|
| audmono | 32000 | 65664 | 249 ms | 36,19 dB | 32856 |
| audvbr | 48000 | 97920 | 483 ms | 46,30 dB | 97941 |
| audsong | 44100 | 441000 | 1757 ms | 48,68 dB | 441021 |
| apollo-cut | 44100 | 441000 | 1725 ms | 48,68 dB | 441021 |

## Nachmessen

Aus Projects/ADPCM_Decoder. Für den MP3-Test sind Playwright und Chrome erforderlich. MP3_DIR und MP3_FILES (kommagetrennte Namen ohne Endung) sind optional. Der erste Parameter bezeichnet den Logeintrag. Es folgen Version, Basisbreite, Automatik, Bittiefe und Sekunden. Die synthetische Prüfung braucht nur Node.js und die vorhandene lokale C-Quelldatei als Tabellenreferenz.

```sh
node tests/mp3-bench.cjs Vergleich20 20 8 0 4 1
node tests/mp3-bench.cjs Vergleich21 21 8 0 4 1
node tests/mp3-bench.cjs VergleichAuto 21 8 1 4 1
node tests/encoder.cjs "" 21 0 8
node tests/encoder.cjs "" 21 1024 4 1
```
