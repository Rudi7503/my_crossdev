# ADPX Studio V28 · Adaptive Suche mit Noise Shaping

[Encoder V28 öffnen](../Encoder_V28.html) · [V27 und bisherige Suchmodi](Quality_V27.md)

## Empfehlung für die beiden Testtitel

In **Trellis-Suche** den Eintrag **Schnell + gezielt · adaptiv** wählen und **Gezielte Nachsuche** eingeschaltet lassen. Für durchgehend aktives Noise Shaping direkt ein Profil wählen. Die bisherige Automatik kann „Aus“ auswählen.

- **4 und 5 Bit** profitieren in den Messungen am klarsten von **Feedback 2. Ordnung**. Der gewichtete Fehler sinkt im Mittel um 2,10 und 2,26 dB. Der 32-Band-Modellwert verbessert sich ebenfalls. Der ungewichtete SNR sinkt um 1,07 und 1,13 dB.
- **2 Bit** gewinnt beim gewichteten Fehler 0,21 dB, der Modellwert verschlechtert sich leicht. Für **3 Bit und 3/2** schneidet die interne Klanggewichtung ohne separates Shaping in beiden Qualitätsmaßen besser ab. Bei **6 Bit** sinkt der gewichtete Fehler mit Feedback 2. Ordnung um 2,06 dB, während SNR und Modellwert schlechter ausfallen.
- **16 Bänder** bleibt experimentell. Auf allen 36 vollständigen Kodierungen stiegen der gewichtete Fehler und der Modellwert. Die Voreinstellungen bleiben unverändert.

### Bedienung

Alle fünf festen Profile und die Shaping-Automatik unterstützen die adaptive Nachsuche. Die vierstufige 2-Bit-Vorausschau ist auch mit aktivem Shaping verfügbar. Separates Shaping ersetzt die interne Klanggewichtung bei 2 und 3 Bit. Für den direkten Vergleich mit dem ersten Durchlauf „Gezielte Nachsuche“ ausschalten und beide Automatiken deaktivieren.

Ein aktiver Wiedergabefilter mit Post-Anteil pausiert die adaptive Suche weiter. Mit 100 % Pre oder Bypass ist sie verfügbar. Bei fester Pfadzahl bleibt die bisherige Suche erhalten. Das ADPX-Dateiformat und der Decoder bleiben unverändert. Alle Messungen betreffen den JavaScript-Encoder auf dem PC.

## Qualität über vollständige Titel

„Kakao bei Lotte“ und „Satt und stolz“ umfassen je 1.357.056 Frames mit 44,1 kHz. Die Referenz ist das dekodierte, auf 16 Bit gerundete PCM der lokalen MP3s. Mono verwendet den gerundeten Mittelwert von links und rechts. Beide Profile wurden in Mono, L/R und M/S für 2 bis 6 Bit sowie in 3/2, 4/2 und 5/3 M/S gemessen. Alle 72 Ausgaben bestanden die unabhängige ADPX-Dekodierung und hatten die erwartete Dateigröße.

Die Tabelle zeigt V28 mit dem jeweiligen Profil abzüglich [V27 adaptiv ohne separates Shaping](all-modes-v27-final.csv). Jeder Titel und jedes Format zählt gleich. Höherer SNR ist besser, beim gewichteten Fehler und Modellwert sind kleinere Zahlen besser. Die unabhängige [Fehlermessung](weighted24.cjs) verwendet RMS mit einer Annäherung an die Frequenzgewichtung von ITU-R BS.468. Sie misst keinen Quasi-Spitzenwert. Der 32-Band-Modellwert ist ein internes Vergleichsmaß.

| Bit | Feedback 2 Δ SNR (dB) | Δ gew. Fehler (dB) | Δ Modell | 16 Bänder Δ SNR (dB) | Δ gew. Fehler (dB) | Δ Modell |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| alle | -0,88 | -1,16 | +0,030 | -0,59 | +2,17 | +0,483 |
| 2 | -0,47 | -0,21 | +0,034 | -0,16 | +2,29 | +0,805 |
| 3 | -0,21 | +0,40 | +0,242 | -0,08 | +3,35 | +0,859 |
| 4 | -1,07 | -2,10 | -0,162 | -0,69 | +1,33 | +0,304 |
| 5 | -1,13 | -2,26 | -0,069 | -0,84 | +1,61 | +0,250 |
| 6 | -1,82 | -2,06 | +0,045 | -1,45 | +2,13 | +0,206 |
| 3/2 | -0,26 | +0,26 | +0,210 | -0,08 | +3,03 | +0,763 |
| 4/2 | -0,78 | -1,17 | -0,020 | -0,41 | +1,69 | +0,302 |
| 5/3 | -0,73 | -1,16 | +0,086 | -0,50 | +2,18 | +0,357 |

Bei [Feedback 2. Ordnung](all-modes-v28-feedback2.csv) sinkt der gewichtete Fehler gegenüber V27 ohne separates Shaping in 28 von 36 Fällen. Der Modellwert sinkt in 14 Fällen. Der SNR fällt in allen 36 Fällen. Über alle Ausgaben traten fünf M/S-Clips mit Feedback 2. Ordnung, zwei mit [16 Bändern](all-modes-v28-final.csv) und vier bei der Referenz auf.

## Zeitvergleich bei gleichem Shaping

Je Titel und Format wurden 8.192 Frames ab Frame 449.621 verwendet. V27 arbeitet bei aktivem Shaping regulär mit zwölf Pfaden. V28 wurde einmal nur mit dem schnellen Durchlauf und einmal mit eingeschalteter Nachsuche gemessen. Die Messung umfasst die JS-Kodierung und Analyse. Import und separate Verifikation sind ausgenommen. Nach dem Aufwärmen wechselte die Reihenfolge der Verfahren. Die Werte sind Mittelwerte der 36 Mediane aus je drei Läufen. Die parallelen Volldateiläufe mit vier Workern dienen der Qualitätsprüfung.

| Profil | V27 regulär | V28 schnell | V28 mit Nachsuche | Zeitersparnis mit Nachsuche | Δ SNR zu V27 | Δ gew. Fehler zu V27 |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| [Feedback 2. Ordnung](v28-feedback2-timing.csv) | 71,69 ms | 41,40 ms | 50,81 ms | 29,1 % | −0,10 dB | +0,24 dB |
| [16 Bänder](v28-timing.csv) | 88,11 ms | 52,65 ms | 62,56 ms | 29,0 % | −0,12 dB | +0,11 dB |

Der zusätzliche Qualitätsgewinn der Nachsuche gegenüber dem schnellen Durchlauf ist klein. Bei Feedback 2. Ordnung wurden auf den vollständigen Titeln 1.629 von 19.778 geprüften Kanalabschnitten übernommen. Der mittlere SNR stieg um 0,0054 dB und der gewichtete Fehler sank um 0,0044 dB. Bei 16 Bändern wurden 1.414 von 19.778 Abschnitten übernommen. Der mittlere SNR stieg um 0,0034 dB und der gewichtete Fehler sank um 0,0025 dB.

## Alle Shaping-Profile

Die [252 Kurztests](v28-profiles.csv) umfassen jeweils 36 Ausschnitte pro Einstellung mit Aufwärmlauf. Die Zeiten dieser Einzelmessungen wurden unter wechselnder Systemlast protokolliert. Für Laufzeitvergleiche gelten die seriellen Mediane oben. Die Automatik verglich „Aus“, „Dynamisch“, „FFT“ und „16 Bänder“. 35-mal gewann „Aus“ und einmal „Dynamisch“. Feedback 1. und 2. Ordnung sind nur direkt wählbar.

| Profil | SNR (dB) | Gew. Fehler (dBFS) | Modellwert |
| --- | ---: | ---: | ---: |
| Aus · Klangprofil | 33,48 | −42,62 | 2,055 |
| Feedback 1. Ordnung | 32,88 | −43,02 | 2,181 |
| Feedback 2. Ordnung | 32,62 | −43,75 | 2,093 |
| Dynamisch | 32,91 | −42,98 | 2,177 |
| FFT | 33,24 | −41,92 | 2,321 |
| 16 Bänder | 32,98 | −40,12 | 2,595 |
| Automatik | 33,45 | −42,65 | 2,052 |

## Wie V28 eine Änderung prüft

Der schnelle Durchlauf behält 5 bis 8 Pfade pro Kanal, bei Pegelsprüngen vorübergehend mehr. Bei der Nachsuche prüft V28 bis zu 6 % der 256-Frame-Abschnitte pro Kanal mit 16 Pfaden. Die Begrenzung wird je Kanal aufgerundet.

1. Der erste Durchlauf speichert die beiden zurückliegenden Fehlerwerte des gewählten Pfades an jeder Blockgrenze. Bei M/S zählt die gemeinsame Pfadwahl. Dynamische Gewichte, FFT-Maske und 16-Band-Koeffizienten stammen aus der Analyse des gesamten Kanals.
2. Die Nachsuche startet mit dem ursprünglichen Prädiktor, Schrittindex und den Fehlerwerten. Sie liest die Gewichte an der ursprünglichen Zeitposition. Ein abweichendes Ende des geänderten Abschnitts kann über einen oder zwei Codes an den alten Pfad anschließen.
3. V28 spielt den gesamten betroffenen Block vor und nach der Änderung durch, einschließlich unveränderter Codes nach der Anschlussstelle. Am nächsten Blockanfang müssen PCM, Index und Filterzustand exakt übereinstimmen. Am Dateiende entfällt dieser Anschluss. Die Summe der quadrierten Fehler zum rückgekoppelten Ziel inklusive eines etwaigen FFT-Terms darf in keinem geänderten Block steigen.
4. Zum Schluss prüft V28 die komplette gerenderte Datei. Die Änderung muss den 32-Band-Modellwert senken. SNR, Spitzenfehler und Clipping dürfen sich nicht verschlechtern. Für das schlechteste Prozent und das Vorgeräusch vor Einsätzen gelten die bisherigen Toleranzen von 0,05 und 0,1 dB. Bei Ablehnung bleibt der erste Durchlauf erhalten.

Das JSON-Protokoll enthält unter `metrics.adaptive` die beiden Laufzeiten und die Zahl der geprüften Blöcke (`tested`). `feedbackChecks` zählt konkrete Änderungsvorschläge. `feedbackRejected` und `shapeRejected` zählen Abbrüche wegen Filterzustand und höherem Shaping-Fehler. `proposed` zählt die verbleibenden Änderungen vor dem abschließenden Dateivergleich, `accepted` die endgültigen Übernahmen. Bei Automatik stehen die Einzelwerte unter `candidates[].adaptive`.

## Prüfung und Wiederholung

- [Regression](v27-check.cjs) mit 522 separat dekodierten Streams einschließlich Stille, kurzer Blöcke, duplizierter Kanäle und M/S. Bei den fünf festen Shaping-Profilen in allen 18 Formaten war die reguläre Suche auf dem Testsignal bytegleich zu V27. Auch ohne separates Shaping blieb die adaptive Ausgabe bytegleich.
- [Belastungstest](v28-joins.cjs) mit künstlichen Pegelsprüngen, M/S, asymmetrischen Bitbreiten und vier Schritten bei 2 Bit. Nur für diesen Test prüft die Nachsuche 100 % der Blöcke. Der Test berechnet den Fehlerzustand durchgehend ab Sample null neu. Bei 63 verbesserten inneren Blöcken stimmte der Anschluss exakt. 31 Vorschläge scheiterten am Filterzustand, 43 am Shaping-Fehler.
- [Browserprüfung](v24-ui.cjs) in Chrome mit Worker, Profilwechsel, kombinierter Automatik mit zwölf Kandidaten, Post-Gewichtung, ABX-Bedienung und JSON-Export. Die ABX-Prüfung testet die Bedienlogik. Ein verblindeter Hörvergleich steht aus.

Aus dem Projektordner mit Node.js, Playwright, Chrome und den lokalen MP3s ausführen. Für die letzte Zeile genügen die eingecheckten CSVs und Node.js. Die seriellen Zeitvergleiche erst nach Abschluss der parallelen Messungen starten.

~~~powershell
node tests/v27-check.cjs 28
node tests/v28-joins.cjs
$env:ADPX_VERSION="28"
node tests/v24-ui.cjs
$env:V24_JOBS="4"
node tests/v24-full.cjs 28
node tests/v24-full.cjs 28 2
node tests/v28-profiles.cjs
node tests/v27-timing.cjs 28
node tests/v27-timing.cjs 28 2
node tests/v28-results.cjs
~~~
