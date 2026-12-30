# ADPX Studio V26 · 3 Bit und längere Vorausschau bei 2 Bit

[Encoder V26](../Encoder_V26.html) · [V25](../Encoder_V25.html) · [36 Ergebnisse V26](all-modes-v26-final.csv) · [36 Referenzwerte V25](all-modes-v25-final.csv)

## Empfehlung für Musik

Für die neue Suche **3 Bit** und **Klang · gewichtet** wählen. Noise Shaping ausschalten, damit das profilinterne Fehlerfilter wirkt. Wer den klassischen Signal-Rausch-Abstand maximieren möchte, kann **Neutral · SNR** wählen. **V25 · Vergleich** verwendet die bisherige 3-Bit-Suche. V26 behält die allgemeine Voreinstellung von 4 Bit bei.

Das 3-Bit-Profil gilt für Mono, L/R und M/S sowie für die Mitte bei 3/2 und die Seite bei 5/3. Bei 3/2 bleibt das Profil der 2-Bit-Seite separat wählbar. Die Stereo-Automatik kann weitere gleich große Formate in die Auswahl einbeziehen. Verlauf und JSON dokumentieren das tatsächlich gewählte Ergebnis.

Für den Hörvergleich zuerst V25 und anschließend Klang mit derselben Quelle, derselben Bitrate und demselben Stereomodus kodieren. Die Stereo-Automatik dafür ausschalten. Der verdeckte A/B-Vergleich stellt beide Fassungen der Quelle gegenüber. ABX prüft die Unterscheidbarkeit von der Quelle. Die automatisierten Tests prüfen die Bedienung und die Ausgabe. Ein menschlicher Hörtest steht noch aus.

## 3 Bit auf vollständigen Dateien

„Kakao bei Lotte“ und „Satt und stolz“ enthalten jeweils 1.357.056 Frames mit 44,1 kHz. Die Referenz ist das aus den MP3s dekodierte und auf 16 Bit gerundete PCM, bei Mono der gerundete Mittelwert beider Kanäle. Die Messung zeigt den zusätzlichen Fehler der ADPX-Kodierung. Ein Vergleich mit dem ursprünglichen Studiomaster ist damit nicht möglich.

Alle Angaben mit Δ sind V26 minus V25, jeweils im selben Format. Größere SNR-Werte sind besser. Kleinere Fehlerpegel, NMR und Modellwerte sind besser. Die Mittelwerte gewichten jeden Titel und Modus gleich. Der [separate FIR-Filter](weighted24.cjs) nähert die BS.468-Frequenzkurve an und misst RMS. Er liefert keine normgerechte Quasi-Spitzenmessung. NMR und Modellwert beruhen auf der [32-Band-Analyse](Quality_V24.md). Der Modellwert ist keine Hörnote.

Mit **Klang** sinkt der gewichtete Fehler gegenüber V25 in allen sechs reinen 3-Bit-Fällen um 2,49 bis 2,60 dB. Gleichzeitig sinkt der klassische SNR um durchschnittlich 0,49 dB. Der Fehler direkt vor erkannten Einsätzen steigt um 0,46 dB und die mittlere Bandabweichung um 0,80 dB. Während der Einsätze sinkt der relative Fehler um 0,73 dB. [Neutral](v26-neutral3-full.csv) verbessert sowohl SNR als auch gewichteten Fehler gegenüber V25, der Zugewinn beim gewichteten Fehler fällt kleiner aus.

Im direkten Vergleich beider Standardprofile unter V26 liegt der gewichtete Fehler bei 3 Bit um **7,45 dB niedriger** als bei 2 Bit. Der SNR ist um 5,56 dB höher. Hierfür werden 50 % mehr Nutzdaten je Kanal benötigt. Gegenüber V25 bleiben bei gleichem Format alle Dateigrößen identisch und bei allen 26 Ergebnissen ohne 3-Bit-Kanal bleiben auch die protokollierten Qualitätswerte gleich.

| Profil | Δ gew. Fehler (dB) | Δ SNR (dB) | Δ Tiefpass-SNR (dB) | Δ NMR (dB) | Δ schlechtestes 1 % (dB) | Δ Modell |
| --- | --- | --- | --- | --- | --- | --- |
| Klang, 3 Bit | -2,538 | -0,489 | +1,317 | -2,126 | -2,024 | -0,626 |
| Neutral, 3 Bit | -0,349 | +0,144 | +0,283 | -0,280 | -0,459 | -0,158 |
| Klang, 3/2 und 5/3 | -1,444 | -0,287 | +0,778 | -1,281 | -1,389 | -0,321 |

| Titel | Modus | SNR V26 (dB) | Δ SNR (dB) | Δ gew. Fehler (dB) | Δ NMR (dB) | Spitze V25 → V26 | Clips V25 → V26 |
| --- | --- | --- | --- | --- | --- | --- | --- |
| Kakao | 3Mono | 26,70 | -0,51 | -2,56 | -2,26 | 7657 → 7506 | 0 → 0 |
| Kakao | 3LR | 26,82 | -0,51 | -2,60 | -2,26 | 8471 → 7036 | 0 → 0 |
| Kakao | 3MS | 26,84 | -0,49 | -2,53 | -2,23 | 7698 → 8173 | 0 → 0 |
| Satt | 3Mono | 26,24 | -0,48 | -2,52 | -2,03 | 17890 → 13077 | 0 → 0 |
| Satt | 3LR | 26,23 | -0,48 | -2,54 | -2,00 | 18851 → 14405 | 0 → 0 |
| Satt | 3MS | 26,27 | -0,47 | -2,49 | -1,98 | 18094 → 13219 | 0 → 0 |
| Kakao | 32MS | 26,33 | -0,41 | -2,08 | -1,68 | 7781 → 8146 | 0 → 0 |
| Kakao | 53MS | 35,70 | -0,14 | -0,80 | -1,00 | 2838 → 2621 | 0 → 0 |
| Satt | 32MS | 25,40 | -0,35 | -1,78 | -1,22 | 18070 → 13252 | 0 → 0 |
| Satt | 53MS | 34,11 | -0,24 | -1,11 | -1,23 | 2795 → 3094 | 2 → 0 |

Die 36 Standardtests verwenden zwölf Pfade, 256 Frames, 3 % Nachsuche mit gezielter Nachsuche, keinen Ausgangsfilter, keine Stereo-Automatik und kein separates Noise Shaping. Für den Versionsvergleich zählen die Endwerte beider Dateien. Die Spalten mit `base_` betreffen die Nachsuche innerhalb einer Version.

## Was „länger“ bei 2 Bit bewirkt

Ein Suchfenster legt fest, wann der Encoder sich auf einen Pfad festlegt. Die Reichweite beschreibt, wie weit der Prädiktor mit maximaler Schrittweite gelangen könnte. Bei der exakten Vorausschau bewertet der Encoder konkrete mögliche Codes. Das sind drei unterschiedliche Einstellungen.

- Fenster mit 1.024 oder 4.096 statt 256 Frames zeigten auf den Ausschnitten keinen verlässlichen Vorteil beim gewichteten Fehler. Die längeren Reichweiten von 48 und 96 Samples ergaben dieselben protokollierten Qualitätswerte wie 24 Samples. Mehr konkurrierende Pfade kosteten deutlich mehr Zeit.
- Vier konkrete Folgeschritte halfen vor allem an steilen Pegelsprüngen. Bei der Option **4 Schritte bei Einsätzen** prüft der Encoder dort bis zu 256 Kombinationen. Er probiert zuerst den nächsten Pegel und verwirft Äste, sobald ihre bisherigen Kosten den besten Pfad nicht mehr unterbieten können.
- Die bisherige **2-Schritt-Suche** bleibt Standard. Der Fehler direkt vor einzelnen Einsätzen kann bei längerer Suche zunehmen. Die Option wirkt bei den 2-Bit-Profilen Klang und Neutral, auch im Seitenkanal bei 3/2 und 4/2. Mit dem 2-Bit-V24-Profil oder aktivem Noise Shaping ist sie ausgeschaltet. Bei automatischem Shaping gilt sie nur für den Kandidaten ohne separates Shaping.

Über die [sechs vollständigen Kodierungen mit vier Schritten bei Einsätzen](v26-long2-full.csv) sinkt der gewichtete Fehler im Mittel um 0,007 dB. Der SNR steigt um 0,002 dB. Der relative Fehler bei erkannten Einsätzen sinkt im Mittel um 0,445 dB. Die größten Einzelabweichungen sinken bei „Satt und stolz“ deutlich. Der feste Messbereich unmittelbar vor dem ersten Einsatz fällt bei beiden Titeln je nach Kanalwahl ungünstiger aus. Der über alle erkannten Einsätze gemessene Vorlaufpegel ändert sich im Mittel um −0,004 dB.

| Titel | Modus | Δ gew. Fehler (dB) | Δ Fehler beim Einsatz (dB) | Spitze 2 → 4 Schritte |
| --- | --- | --- | --- | --- |
| Kakao | 2Mono | -0,006 | -0,204 | 9826 → 9826 |
| Kakao | 2LR | -0,001 | -0,102 | 10297 → 10297 |
| Kakao | 2MS | 0,000 | -0,330 | 9842 → 9842 |
| Satt | 2Mono | -0,006 | -0,486 | 16081 → 12982 |
| Satt | 2LR | -0,011 | -0,522 | 16496 → 13735 |
| Satt | 2MS | -0,020 | -1,026 | 16183 → 12069 |

## Umsetzung der 3-Bit-Suche

Die Suche bewertet den ersten Folgecode in der Nähe des fehlerkompensierten Ziels und dessen direkten Nachbarn. Der zweite Code folgt aus den tatsächlichen Quantisierungsstufen. Bei möglicher PCM-Sättigung prüft sie alle acht zweiten Codes. Die angenäherte Suche spart Arbeit gegenüber der vollständigen Prüfung aller ersten Codes. Sie garantiert kein globales Optimum.

Das Klangprofil bewertet zusätzlich zum momentanen quadratischen Fehler die Größe `0,90 · (e[i] + e[i−1] − 0,16 · e[i−2] − 0,42 · e[i−3])²`. Beim lokalen Neustart übernimmt die Suche die drei vorangegangenen Fehler. Zusätzliches Noise Shaping deaktiviert diesen Term. Die Schrittweite kann sich bei 3 Bit pro Sample höchstens um zwei Tabellenindizes erhöhen. Daher schätzt der Encoder den künftigen Bedarf vor steilen Flanken ab und berücksichtigt die erreichbaren Pegel nach 3, 5, 8, 12, 16 und 24 Samples. Diese Prognose dient der Auswahl und wird nicht mehrfach als bereits entstandener Fehler verbucht.

## Zeitmessung

Zunächst liefen alle Messungen der einen Fassung, anschließend die der anderen. Pro Titel und Modus wurden drei Ausschnitte mit je 8.192 Frames nach einem Aufwärmlauf je dreimal kodiert. Die Tabelle vergleicht die Mittelwerte der Mediane einschließlich JS-Analyse. MP3-Import, Wiedergabe und externe Prüfung sind ausgenommen. Die Messzeiten der vollständigen Musikdateien entstanden bei paralleler Last und sind für direkte Geschwindigkeitsvergleiche nur eingeschränkt geeignet.

| Vergleich | Modus | Vorher (ms) | Nachher (ms) | Zeitänderung | Nachher × Echtzeit |
| --- | --- | --- | --- | --- | --- |
| 3 Bit · V25 → V26 | 3Mono | 43,3 | 109,1 | 151,9 % | 1,70 |
| 3 Bit · V25 → V26 | 3LR | 85,2 | 200,1 | 134,8 % | 0,93 |
| 3 Bit · V25 → V26 | 3MS | 105,4 | 198,0 | 87,8 % | 0,94 |
| 3 Bit · V25 → V26 | Mittel | 78,0 | 169,1 | 116,8 % | 1,10 |
| 2 Bit · 2 → 4 bei Einsätzen | 2Mono | 81,0 | 89,2 | 10,1 % | 2,08 |
| 2 Bit · 2 → 4 bei Einsätzen | 2LR | 136,6 | 154,9 | 13,4 % | 1,20 |
| 2 Bit · 2 → 4 bei Einsätzen | 2MS | 140,4 | 148,2 | 5,5 % | 1,25 |
| 2 Bit · 2 → 4 bei Einsätzen | Mittel | 119,3 | 130,7 | 9,5 % | 1,42 |

[3 Bit V25](v26-time25.csv) · [3 Bit V26](v26-time26.csv) · [2 Bit Standard](v26-time2.csv) · [2 Bit verlängert](v26-time2long.csv)

## Zwischenstände und Kontrollen

Pro Titel und Modus werden drei Ausschnitte mit je 8.192 Frames geprüft. Die Werte unten mitteln 18 Fälle pro Variante. Jede Zeile verlinkt Zeit und Qualität. Die Zeit mittelt die Mediane aus drei Messungen nach dem Aufwärmen. Während der Entwicklungsversuche liefen weitere Tests parallel. Der getrennte Zeitvergleich oben ist für die Einschätzung der Laufzeit aussagekräftiger. „Vor Einsatz“ ist der mittlere RMS-Fehler der Frames 2.196 bis 2.259 der sechs Anfangsausschnitte in PCM-Stufen. Diese feste Stelle unterscheidet sich von der automatischen Erkennung über ganze Dateien in `pre_dbfs`.

### 3 Bit

| Versuch | Änderung | ms | Δ SNR (dB) | Δ gew. Fehler (dB) | Δ NMR (dB) | Δ Modell | Vor Einsatz |
| --- | --- | --- | --- | --- | --- | --- | --- |
| [base3](v26-base3.csv) | V25, bisherige 3-Bit-Suche | 66,8 | 0,000 | 0,000 | 0,000 | 0,000 | 89,3 |
| [adjacent](v26-adjacent.csv) | Zusatzkosten für gleichgerichtete Fehler | 75,6 | -0,574 | -0,893 | -1,004 | -0,421 | 76,7 |
| [forecast](v26-forecast.csv) | Quantisierte Folgeschritte und Reichweite bis 24 Samples | 180,8 | -0,611 | -0,823 | -0,980 | -0,422 | 80,7 |
| [forecast-snr](v26-forecast-snr.csv) | Prognose ohne Klanggewichtung | 133,6 | +0,282 | -0,227 | -0,107 | -0,053 | 106,5 |
| [press](v26-press.csv) | Schrittweite vor Pegelsprüngen früher erhöhen | 171,7 | +0,273 | -2,173 | -1,269 | -0,507 | 159,0 |
| [smart](v26-smart.csv) | Fehlergewicht bei steilen Anstiegen absenken | 175,7 | +0,349 | -2,002 | -1,018 | -0,423 | 163,7 |
| [gentle](v26-gentle.csv) | Geringere Voranhebung der Schrittweite | 176,6 | -0,131 | -1,559 | -1,201 | -0,462 | 124,6 |
| [band](v26-band.csv) | Vier Fehlerwerte, stärkere Gewichtung der älteren Fehler | 224,3 | +0,042 | -2,790 | -1,567 | -0,474 | 166,4 |
| [balanced](v26-balanced.csv) | Vier Fehlerwerte und moderatere Gewichtung | 208,6 | -0,128 | -2,267 | -1,476 | -0,491 | 131,3 |
| [speed](v26-speed.csv) | Ersten Folgecode auf drei benachbarte Werte eingrenzen | 188,5 | -0,106 | -2,334 | -1,490 | -0,501 | 131,7 |
| [final3](v26-final3.csv) | Klang mit Fehlerhistorie bei der lokalen Nachsuche | 185,5 | -0,106 | -2,334 | -1,490 | -0,501 | 131,7 |
| [neutral3](v26-neutral3.csv) | Neutral mit V26-Vorausschau | 232,9 | +0,676 | -0,881 | -0,241 | -0,092 | 163,7 |

Zusätzlich wurden [3/2 und 5/3 unter V25](v26-base-mixed.csv) mit [V26](v26-final-mixed.csv) verglichen. Auf je einer Sekunde aus „apollo-cut“ und „audsong“ sank der gewichtete Fehler bei 3 Bit im Mittel um 2,42 dB. [Kontrollmessung V25](v26-extra-base.csv) · [Kontrollmessung V26](v26-extra3.csv)

### 2 Bit

| Versuch | Änderung | ms | Δ SNR (dB) | Δ gew. Fehler (dB) | Δ NMR (dB) | Δ Modell | Vor Einsatz |
| --- | --- | --- | --- | --- | --- | --- | --- |
| [base2](v26-base2.csv) | V25, 256 Frames, 12 Pfade, 2 Schritte | 112,0 | 0,000 | 0,000 | 0,000 | 0,000 | 98,4 |
| [window1024](v26-window1024.csv) | Suchfenster mit 1.024 Frames | 110,9 | +0,014 | +0,036 | +0,021 | +0,002 | 98,5 |
| [window4096](v26-window4096.csv) | Suchfenster mit 4.096 Frames | 113,3 | +0,020 | +0,022 | +0,013 | -0,003 | 94,2 |
| [reach48](v26-reach48.csv) | Maximale Reichweite bis 48 Samples | 108,0 | 0,000 | 0,000 | 0,000 | 0,000 | 98,4 |
| [reach96](v26-reach96.csv) | Maximale Reichweite bis 96 Samples | 105,8 | 0,000 | 0,000 | 0,000 | 0,000 | 98,4 |
| [wide2](v26-wide2.csv) | 24 konkurrierende Pfade | 236,5 | +0,018 | -0,072 | -0,064 | -0,050 | 93,0 |
| [depth3](v26-depth3.csv) | 3 Folgeschritte durchgehend | 232,7 | +0,105 | -0,229 | -0,006 | -0,013 | 116,9 |
| [depth4](v26-depth4.csv) | 4 Folgeschritte durchgehend | 332,0 | +0,171 | -0,472 | -0,013 | -0,014 | 145,9 |
| [attack4](v26-attack4.csv) | 4 Folgeschritte nur bei Einsätzen | 120,7 | +0,181 | -0,442 | -0,025 | +0,003 | 144,1 |
| [gated](v26-gated.csv) | 4 Folgeschritte mit Ausnahme leiser Stellen | 133,8 | -0,004 | -0,008 | -0,032 | -0,019 | 97,6 |
| [history2](v26-history2.csv) | Vier Fehlerwerte im Klangfilter | 202,8 | -0,155 | -0,391 | -0,181 | +0,106 | 100,8 |
| [long2](v26-long2.csv) | V26 mit 4 Folgeschritten bei Einsätzen | 240,4 | +0,181 | -0,442 | -0,025 | +0,003 | 144,1 |

Die Versuche mit durchgehend drei oder vier Folgeschritten verwenden die bestehende Zweischrittprognose als zusätzlichen Rechenschritt vor der vertieften Suche. Die Messzeiten dieser Prototypen enthalten beide Berechnungen. Im fertigen Encoder ersetzt die längere Suche bei Bedarf den kurzen Durchlauf. Die längere Fehlerhistorie bei 2 Bit verschlechterte im Mittel den Modellwert und wurde verworfen.

## Tests wiederholen

Die JS-Tests laufen aus dem Projektordner mit Node.js, Playwright, Chrome und den lokalen Eingabedateien. Die Messungen betreffen den Host. Das ADPX-Format und der 68080-Decoder bleiben unverändert. Der [separate Decoder](verify-adpx.cjs) vergleicht jedes ausgegebene Sample mit der Vorschau und prüft Header, Länge und Padding. Die 357 synthetischen Dekodierungen decken unter anderem kurze Eingaben, Übersteuerung, Filter, den Übergang zwischen Blöcken und die Stereo-Automatik ab. Alle 13 Standardformate ohne 3-Bit-Kanal und die fünf V25-Vergleichsfälle stimmen beim synthetischen Test bytegenau mit V25 überein.

~~~powershell
node tests/v25-check.cjs 26
$env:ADPX_VERSION="26"
node tests/v24-ui.cjs
$env:V24_JOBS="4"
node tests/v24-full.cjs 26
node tests/v26-probe.cjs neutral3-full 26 three full snr
node tests/v26-probe.cjs time25 25 three
node tests/v26-probe.cjs time26 26 three
node tests/v26-probe.cjs time2 26 two
$env:ADPX_DEPTH="4"
node tests/v26-probe.cjs time2long 26 two
node tests/v26-probe.cjs long2-full 26 two full
$env:ADPX_DEPTH="2"
node tests/v26-results.cjs
~~~

[Auswertung der gespeicherten Messreihen](v26-results.cjs) · [Messprogramm](v26-probe.cjs) · [Browserprüfung](v24-ui.cjs) · [Regressionstest](v25-check.cjs)
