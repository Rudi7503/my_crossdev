# ADPX Studio V27 · Schneller Durchlauf mit gezielter Nachsuche

[Encoder V27](../Encoder_V27.html) · [Vollständiger Lauf](all-modes-v27-final.csv) · [V26-Referenz](all-modes-v26-final.csv) · [Direkter Zeitvergleich](v27-timing.csv)

## Empfehlung

Die adaptive Suche spart über die 18 Formate und zwei Testausschnitte im Mittel **46,1 % der Zeit** gegenüber der regulären V26-Suche. Der schnelle Durchlauf allein spart **57,2 %**. Wer vor allem kurze Wartezeiten möchte, kann die Nachsuche weglassen. Wer die bisherige Qualität bevorzugt, behält die Voreinstellung „Qualität · 12 / 256“.

Die Nachsuche kostet im direkten Zeitvergleich zusätzlich 26,1 % gegenüber dem schnellen Durchlauf. Auf 36 vollständigen Kodierungen steigt der SNR durch die Nachsuche im Mittel um 0,006 dB, der gewichtete Fehler sinkt um 0,004 dB. Der schnelle erste Durchlauf bestimmt damit weitgehend die Endqualität. Die Nachsuche hat ihren größten mittleren SNR-Gewinn bei 6 Bit mit 0,024 dB. Ein Hörtest steht noch aus.

## Bedienung

1. Im Feld **Trellis-Suche** den Eintrag **Schnell + gezielt · adaptiv** wählen. Das funktioniert in allen 18 festen Formaten und mit Stereo-Automatik.
2. **Gezielte Nachsuche** ausschalten, um nur den schnellen Durchlauf zu hören. Für den direkten Vergleich dasselbe Format beibehalten, Stereo-Automatik ausschalten und den Haken wieder setzen. Bei einer Änderung wird erneut kodiert.
3. Der Bericht zeigt die Laufzeit der beiden Phasen, den ursprünglichen SNR und die Zahl der geprüften und übernommenen Kanalabschnitte. Der JSON-Export enthält unter `metrics.adaptive` die Werte des gewählten Kandidaten. Bei Stereo-Automatik umfasst die Gesamtzeit auch den Vergleich der Kandidaten.
4. Bei separatem Noise Shaping einschließlich Shaping-Automatik oder einem aktiven Filter mit Post-Gewichtung pausiert der adaptive Modus. Die Oberfläche weist auf den Wechsel zur regulären Suche mit zwölf Pfaden hin. Die profilinterne Fehlergewichtung für 2 und 3 Bit kann aktiv bleiben.

## Vergleich je Format

Für die Laufzeit wurden je Titel 8.192 Frames ab einem Drittel der verfügbaren Startpositionen verwendet. Nach dem Aufwärmen wechselte die Reihenfolge der drei Verfahren, sodass jedes einmal an jeder Position lief. Angegeben ist der Mittelwert der Mediane aus drei Durchläufen je Titel. Die Messung umfasst JS-Kodierung und Analyse. Import, separate Verifikation und Kontrollmessung des gewichteten Fehlers sind ausgenommen. Im [ersten Lauf](v27-timing-first.csv) fiel bei 2-Bit-Mono eine auffällige Startverzögerung auf. Der Hauptlauf wärmt die Worker beim allerersten Fall sechsmal auf. Alle weiteren Fälle erhalten einen Aufwärmlauf.

Die Qualitätsspalten vergleichen **vollständige Dateien**. „Kakao bei Lotte“ und „Satt und stolz“ umfassen je 1.357.056 Frames mit 44,1 kHz. Die Referenz ist das aus den MP3s dekodierte und auf 16 Bit gerundete PCM, bei Mono der gerundete Mittelwert beider Kanäle. Je Titel und Format zählen die Differenzen V27 adaptiv minus V26 regulär gleich stark. Ein positiver Wert beim gewichteten Fehler bedeutet mehr Rauschen. Die Zeitersparnis bezieht sich auf die Summe der Laufzeiten aller gleich langen Ausschnitte. Die Laufzeiten der vollständigen Dateien wurden mit vier parallelen Prozessen bei unterschiedlicher Systemlast erfasst und dienen hier nicht dem Geschwindigkeitsvergleich.

| Modus | Pfade | V26 ms | Schnell ms | Mit Nachsuche ms | Zeitersparnis | Δ SNR (dB) | Δ gew. Fehler (dB) | Übernommen / geprüft |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| 2Mono | 6 | 67,7 | 33,8 | 40,3 | 40,4 % | -0,079 | 0,120 | 2 / 638 |
| 2LR | 6/6 | 129,2 | 58,9 | 70,2 | 45,7 % | -0,080 | 0,124 | 11 / 1276 |
| 2MS | 6/6 | 138,1 | 63,6 | 75,8 | 45,1 % | -0,081 | 0,125 | 45 / 1276 |
| 3Mono | 6 | 99,1 | 43,8 | 53,4 | 46,1 % | -0,102 | 0,470 | 57 / 638 |
| 3LR | 6/6 | 186,2 | 86,1 | 102,7 | 44,9 % | -0,103 | 0,480 | 92 / 1276 |
| 3MS | 6/6 | 198,0 | 86,7 | 108,2 | 45,4 % | -0,107 | 0,472 | 90 / 1276 |
| 4Mono | 5 | 60,8 | 20,1 | 27,4 | 55,0 % | -0,112 | 0,084 | 48 / 638 |
| 4LR | 5/5 | 120,4 | 39,2 | 55,6 | 53,8 % | -0,117 | 0,100 | 61 / 1276 |
| 4MS | 5/5 | 122,1 | 39,0 | 55,4 | 54,6 % | -0,114 | 0,075 | 90 / 1276 |
| 5Mono | 6 | 66,3 | 25,3 | 33,2 | 49,9 % | -0,168 | 0,136 | 46 / 638 |
| 5LR | 6/6 | 131,8 | 50,3 | 67,9 | 48,5 % | -0,164 | 0,134 | 130 / 1276 |
| 5MS | 6/6 | 137,4 | 50,2 | 67,5 | 50,9 % | -0,169 | 0,125 | 222 / 1276 |
| 6Mono | 8 | 76,2 | 40,2 | 49,7 | 34,8 % | -0,289 | 0,216 | 139 / 638 |
| 6LR | 8/8 | 154,7 | 79,7 | 100,4 | 35,1 % | -0,294 | 0,234 | 273 / 1276 |
| 6MS | 8/8 | 157,9 | 79,3 | 98,9 | 37,3 % | -0,331 | 0,217 | 0 / 1276 |
| 32MS | 6/6 | 168,9 | 73,5 | 89,3 | 47,1 % | -0,097 | 0,371 | 115 / 1276 |
| 42MS | 5/6 | 130,5 | 50,8 | 63,8 | 51,1 % | -0,094 | 0,098 | 64 / 1276 |
| 53MS | 6/6 | 165,1 | 67,5 | 86,4 | 47,7 % | -0,150 | 0,262 | 246 / 1276 |
| Alle | – | 128,3 | 54,9 | 69,2 | 46,1 % | -0,147 | 0,214 | 1731 / 19778 |

Der SNR sinkt gegenüber V26 im Mittel um 0,147 dB, der gewichtete Fehler steigt um 0,214 dB. Bei 3 Bit beträgt der Anstieg 0,474 dB. Bei „Satt und stolz“ entsteht je ein zusätzlicher übersteuerter Kanalwert bei 4-Bit-M/S und 6-Bit-M/S. Bei 5-Bit-M/S bleiben es zwei. Diese Übersteuerungen waren bereits im schnellen ersten Durchlauf vorhanden. Die adaptive Nachsuche selbst erhöhte weder die Clipzahl noch den Spitzenfehler. Der [separate FIR-Filter](weighted24.cjs) nähert die BS.468-Frequenzkurve an und misst RMS. Das ist keine normgerechte Quasi-Spitzenmessung.

## Ablauf

- Die erste Suche verwendet fünf Pfade bei 4 Bit, acht bei 6 Bit und sechs bei 2, 3 und 5 Bit. Hybridformate bekommen pro Kanal die passende Breite. Rund um abrupte Pegelsprünge steigt die Breite auf zwölf, direkt an den erkannten Flanken wie bisher auf bis zu 64.
- Der Encoder rekonstruiert das Signal und ordnet 256-Frame-Abschnitte nach der 32-Band-Analyse, Fehlerenergie, Spitzenfehler und Signalpegel. M/S-Übersteuerung erhält Vorrang.
- Je unabhängig kodiertem Kanal werden bis zu 6 % der Abschnitte, aufgerundet auf ganze Abschnitte, erneut mit regulär 16 Pfaden durchsucht. M/S berücksichtigt dabei das rekonstruierte Partnersignal. Die bisherige zusätzliche ungewichtete Nachsuche vor der Hörmodell-Analyse entfällt im adaptiven Modus.
- Der Austausch eines Präfixes erfordert eine Verringerung des quadratischen Fehlers. Vor dem unveränderten Rest müssen Prädiktor und Schrittindex exakt mit dem alten Zustand übereinstimmen. Das kann direkt oder mit einem oder zwei Anschlusscodes gelingen. Am Dateiende entfällt die Anschlussbedingung.
- Die Änderungen werden als Satz geprüft. Der Modellwert muss sinken. SNR, Spitzenfehler und Anzahl übersteuerter Werte dürfen gegenüber dem schnellen Ergebnis nicht schlechter werden. Das schlechteste Prozent der Fenster darf sich um höchstens 0,05 dB, der Pegel vor erkannten Einsätzen um höchstens 0,1 dB verschlechtern. Andernfalls bleibt der schnelle Durchlauf erhalten. Der unabhängig gemessene gewichtete Fehler ist kein Annahmekriterium.

Geprüft wurden **19.778 Kanalabschnitte**. 3.503 lokale Änderungen waren möglich. Die Gesamtprüfung übernahm 1.731 Änderungen in 22 der 36 Dateien. Die übrigen 14 Ergebnisse entsprechen dem schnellen Durchlauf. Die Dateigrößen bleiben bei festem Format erhalten. Die JS-Tests nutzten den [unabhängigen Decoder](verify-adpx.cjs), der jedes rekonstruierte Sample mit der Vorschau vergleicht. Der 68080-Decoder und das ADPX-Format bleiben unverändert.

## Entwicklungsprotokoll

Jede Zeile enthält einen Zwischenstand mit 72 Messungen über alle Formate, zwei Titel und je zwei Stellen zu 8.192 Frames. Die Zeiten sind Mittelwerte der Mediane nach Aufwärmen. Wegen anderer Ausschnitte und unterschiedlicher Last sind sie getrennt vom direkten Zeitvergleich zu lesen. Die Endfassung verwendet 256 Frames, eine einstufige oder zweistufige Rückkehr zum ursprünglichen Zustand und zusätzlich die Prüfung des Spitzenfehlers. Die CSV-Spalte `base_weighted_dbfs` im V27-Gesamtlauf bezeichnet den gewichteten Fehler des schnellen ersten Durchlaufs.

| Protokoll | Versuch | ms | Δ SNR (dB) | Δ gew. Fehler (dB) | Δ Modell |
| --- | --- | --- | --- | --- | --- |
| [reference](all-modes-v27_reference.csv) | V26 mit 12 Pfaden und beiden Nachsuchen | 139,5 | 0,000 | 0,000 | 0,000 |
| [fast](all-modes-v27_fast.csv) | 4 Pfade ohne Nachsuche | 35,9 | -0,315 | 0,382 | 0,091 |
| [oldrefine](all-modes-v27_oldrefine.csv) | 4 Pfade mit beiden bisherigen Nachsuchen | 59,6 | -0,315 | 0,382 | 0,091 |
| [pair](all-modes-v27_pair.csv) | 4 Pfade, 8 % mit 16 Pfaden und Zwei-Code-Anschluss | 62,9 | -0,285 | 0,349 | 0,089 |
| [scaled](all-modes-v27_scaled.csv) | 4–8 Pfade je nach Bit-Tiefe, 6 % mit 16 Pfaden | 80,9 | -0,140 | 0,196 | 0,051 |
| [peaks](all-modes-v27_peaks.csv) | 5–8 Pfade, zeitweise 12 an Flanken | 77,7 | -0,122 | 0,166 | 0,058 |
| [short](all-modes-v27_short.csv) | 128 Frames je Abschnitt und längerer Schutz vor Pegelsprüngen | 77,2 | -0,134 | 0,163 | 0,056 |
| [join3](all-modes-v27_join3.csv) | 256 Frames und bis zu drei Codes zum Wiederanschluss | 81,1 | -0,129 | 0,158 | 0,055 |

## Wiederholen

Aus dem Projektordner mit Node.js, Playwright, Chrome und den lokalen MP3s ausführen. Für die reine Auswertung der gespeicherten CSVs genügt Node.js.

~~~powershell
node tests/v27-check.cjs
$env:ADPX_VERSION="27"
node tests/v24-ui.cjs
$env:V24_JOBS="4"
node tests/v24-full.cjs 27
node tests/v27-timing.cjs
node tests/v27-results.cjs
~~~

[Regressionstests](v27-check.cjs) · [Browserprüfung](v24-ui.cjs) · [Zeitmessung](v27-timing.cjs) · [Auswertung](v27-results.cjs)
