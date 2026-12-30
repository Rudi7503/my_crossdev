# ADPX Studio V25 · 2 Bit

[Encoder öffnen](../Encoder_V25.html) · [V24](../Encoder_V24.html) · [Vollständiger V25-Lauf](all-modes-v25-final.csv) · [V24-Referenz](all-modes-v24-final.csv) · [Neutral](2bit-v25-fullsnr.csv)

## Profil wählen

Für den Vergleich eine Datei laden, **2 Bit** auswählen, Noise Shaping ausschalten und den gleichen Stereomodus beibehalten. Erst „V24 · Vergleich“, dann „Klang · gewichtet“ kodieren. Der verdeckte A/B-Test vergleicht die letzten beiden Ergebnisse mit der Quelle. Besonders auf leise Stellen vor lauten Einsätzen, Stimmen und Höhen achten. ABX prüft die Unterscheidbarkeit, keine Klangpräferenz. Ein menschlicher Hörtest steht noch aus.

| 2-Bit-Profil | Verwendung |
| --- | --- |
| Klang · gewichtet | Voreinstellung für 2 Bit. Bewertet aufeinanderfolgende Fehler gemeinsam und begrenzt große Abweichungen stärker. |
| Neutral · SNR | Optimiert die Abweichung der einzelnen PCM-Werte mit der neuen Vorausschau. |
| V24 · Vergleich | Verwendet die bisherige Suche bei denselben übrigen Einstellungen. |

Die Auswahl gilt für Mono, L/R, M/S und für den Seitenkanal bei 3/2 und 4/2. Die 3-Bit-Stereo-Automatik kann auch 4/2 testen. Bei separatem Noise Shaping entfällt die zusätzliche Fehlergewichtung des Klangprofils. Bei der Shaping-Automatik gilt das für die drei Kandidaten mit Shaping. Verlauf und JSON zeigen das Profil des gewählten Ergebnisses. Die voreingestellte allgemeine Bit-Tiefe bleibt 4 Bit.

## Messung an den vollständigen Dateien

„Kakao bei Lotte“ und „Satt und stolz“ umfassen jeweils 1.357.056 Frames bei 44,1 kHz. Referenz ist das im Browser dekodierte und auf 16 Bit gerundete PCM der vorhandenen MP3s. Für Mono wurde der gerundete Mittelwert beider Kanäle verwendet. Die Messung erfasst ausschließlich den zusätzlichen Fehler der ADPX-Kodierung. Alle festen Modi nutzen zwölf Pfade, 256 Frames je Abschnitt, 3 % Nachsuche, gezielte Nachsuche, keine Automatik, kein Shaping und keinen Ausgangsfilter.

Alle Differenzen sind V25 minus V24. Beim SNR und Tiefpass-SNR sind positive Werte besser. Beim gewichteten Fehler, NMR und Modellwert sind negative Differenzen besser. Die Mittelwerte gewichten jeden Titel und Modus gleich. Der [separate FIR-Filter](weighted24.cjs) nähert die Frequenzgewichtung von BS.468 an und misst RMS in dBFS. Die Suche verwendet diesen Filter nicht. Das Ergebnis ist keine normgerechte Quasi-Spitzenmessung. NMR und Modellwert stammen aus der [32-Band-Analyse](Quality_V24.md). Der Modellwert ist keine Hörnote.

**Klang bei 2 Bit** senkt den gewichteten Fehler in allen sechs Fällen. Der Mittelwert sinkt um 1,36 dB, der Tiefpass-SNR steigt um 0,95 dB. Der klassische SNR sinkt um 0,40 dB und die mittlere Bandabweichung steigt um 0,73 dB. Der Fehlerpegel vor erkannten Einsätzen steigt um 0,38 dB, der relative Fehler während dieser Einsätze um 0,15 dB. Wer vor allem die PCM-Abweichung minimieren möchte, kann „Neutral“ wählen.

| Profil und Modi | Δ gew. Fehler (dB) | Δ SNR (dB) | Δ NMR (dB) | Δ schlechtestes 1 % (dB) | Δ Modell |
| --- | --- | --- | --- | --- | --- |
| Klang, 2 Bit | -1,364 | -0,400 | -0,718 | -1,150 | -0,501 |
| Neutral, 2 Bit | -0,045 | +0,027 | -0,074 | -0,053 | -0,049 |
| Klang, 3/2 und 4/2 | -0,453 | -0,140 | -0,252 | -0,317 | -0,095 |
| Neutral, 3/2 und 4/2 | -0,018 | +0,006 | -0,028 | +0,013 | -0,010 |

| Titel | Modus | SNR V25 (dB) | Δ SNR (dB) | Δ Tiefpass (dB) | Δ gew. Fehler (dB) | Δ NMR (dB) | Peak V24 → V25 | Clips V24 → V25 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| Kakao | 2Mono | 21,17 | -0,40 | +0,94 | -1,38 | -0,84 | 9267 → 9826 | 0 → 0 |
| Kakao | 2LR | 21,29 | -0,40 | +0,95 | -1,39 | -0,82 | 10316 → 10297 | 0 → 0 |
| Kakao | 2MS | 21,30 | -0,39 | +0,94 | -1,36 | -0,77 | 9296 → 9842 | 0 → 0 |
| Kakao | 32MS | 26,74 | -0,07 | +0,15 | -0,22 | -0,13 | 7654 → 7781 | 0 → 0 |
| Kakao | 42MS | 30,45 | -0,16 | +0,37 | -0,54 | -0,32 | 3372 → 3433 | 0 → 0 |
| Satt | 2Mono | 20,64 | -0,41 | +0,95 | -1,35 | -0,68 | 18090 → 16081 | 0 → 0 |
| Satt | 2LR | 20,67 | -0,40 | +0,96 | -1,36 | -0,61 | 18740 → 16496 | 0 → 0 |
| Satt | 2MS | 20,67 | -0,40 | +0,95 | -1,35 | -0,60 | 18128 → 16183 | 1 → 0 |
| Satt | 32MS | 25,74 | -0,11 | +0,23 | -0,34 | -0,19 | 17933 → 18070 | 1 → 0 |
| Satt | 42MS | 28,80 | -0,22 | +0,49 | -0,72 | -0,37 | 2982 → 3278 | 1 → 0 |

Die Pegelreserve vermindert in „Satt und stolz“ bei 2 Bit M/S die Zahl übersteuerter Kanalwerte von zwei im Zwischenstand auf null. Bei „Kakao bei Lotte“ liegen die Spitzenfehler für Mono und M/S noch über V24. Die 36 Streams behalten ihre jeweilige Dateigröße. Bei den 26 Ergebnissen ohne 2-Bit-Kanal stimmen alle protokollierten Qualitätswerte mit V24 überein.

Für zwei weitere Quellen wurden je eine Sekunde aus „apollo-cut“ und „audsong“ und dieselben fünf Modi geprüft. Im Mittel der sechs reinen 2-Bit-Fälle sinkt der gewichtete Fehler um 0,92 dB. Die zusätzlichen Stellen sind ein kleiner Kontrollsatz. [V24](2bit-v25-extra24.csv) · [V25](2bit-v25-extra25.csv)

## Geschwindigkeit

Für den Zeitvergleich liefen [V24](2bit-v25-time24.csv) und [V25](2bit-v25-time25.csv) nacheinander. Pro Modus stehen sechs Ausschnitte mit je 8.192 Frames und einem Aufwärmlauf sowie drei Messungen. Die Tabelle mittelt die sechs Mediane und berechnet die Geschwindigkeit aus der mittleren Dauer. Die Zeiten umfassen die JS-Kodierung und Analyse ohne MP3-Import, Wiedergabe oder anschließende Decoderprüfung. Die Gesamtläufe mit vier parallelen Prozessen dienen dem Qualitätsvergleich.

| Modus | V24 (ms) | V25 (ms) | Zusatzzeit | V25 × Echtzeit |
| --- | --- | --- | --- | --- |
| 2Mono | 44,4 | 65,5 | 47,6 % | 2,84 |
| 2LR | 85,8 | 123,8 | 44,4 % | 1,50 |
| 2MS | 89,0 | 126,3 | 42,0 % | 1,47 |
| 32MS | 86,0 | 106,5 | 23,9 % | 1,74 |
| 42MS | 104,6 | 127,9 | 22,3 % | 1,45 |
| 2 Bit gesamt | 73,0 | 105,2 | 44,1 % | 1,77 |

Die Spalten mit dem Präfix `base_` in der Gesamttabelle beziehen sich auf das Ergebnis derselben Version vor der gezielten Nachsuche. Für den Versionsvergleich werden die beiden vollständigen Protokolle verwendet.

## Was die Suche ändert

- Bei 2 Bit steht kein Nullschritt zur Verfügung. Für jeden der vier nächsten Codes berechnet die Suche den günstigsten zweiten Schritt für das lokale Fehlermodell. Nahe der PCM-Grenze prüft sie wegen möglicher Sättigung alle vier zweiten Codes.
- Aus der Schritttabelle berechnet sie die maximal erreichbare Distanz nach 3, 5, 8, 12, 16 und 24 Samples. Die zulässigen Bereiche werden pro Sample und Schrittindex zwischengespeichert. Die Prognose sortiert Pfade und wird nicht als bereits entstandener Fehler aufaddiert.
- Das Klangprofil addiert zum quadratischen Fehler `0,90 · (e[i] + e[i−1])²`. Das verteuert lang anhaltende gleichgerichtete Fehler. Vor leisen Einsätzen reduziert es das Gewicht der Reichweitenprognose. Bei einem Neustart der lokalen Suche bleibt der vorherige Fehler erhalten.
- Ab 4.096 PCM-Stufen erhält der überschüssige Absolutfehler im Klangprofil eine zusätzliche quadratische Strafe. Bei M/S berücksichtigt die 2-Bit-Suche 512 Stufen Reserve für Fehler des Partnerkanals. Beide Maßnahmen beeinflussen die Codewahl. Die Eingangslautstärke und die ADPX-Schritttabelle bleiben gleich. Eine allgemeine Garantie gegen Übersteuerung gibt es nicht.
- Der Abbruch beim Durchsuchen benachbarter Codes verwendet nur die monotone Untergrenze des Zielfehlers. Frühe Versuche mit Fehlergewichtung vor der Korrektur dieser Reihenfolge sind als Zwischenstände protokolliert.

## Entwicklungsprotokoll

Jede Zeile verlinkt Zeit und Qualität aller 30 Messungen. Je Titel gibt es drei Stellen zu 8.192 Frames und fünf Modi. Die Tabelle mittelt die 18 Messungen für reines 2 Bit. Die Spalte „vor Einsatz“ mittelt den PCM-Effektivwert des Fehlers in den Frames 2.196 bis 2.259 der sechs Anfangsausschnitte. Sie beschreibt nur diese feste Stelle. Die automatische Erkennung über die ganze Datei steht in `pre_dbfs`. Die Zeit ist der Mittelwert der Mediane aus je drei Läufen nach einem Aufwärmlauf. Die Systemlast schwankte zwischen den Entwicklungsschritten.

| Schritt | Änderung | ms | Δ SNR (dB) | Δ gew. Fehler (dB) | Δ NMR (dB) | Δ Modell | Vor Einsatz |
| --- | --- | --- | --- | --- | --- | --- | --- |
| [base](2bit-v25-base.csv) | V24 als Referenz | 71,3 | 0,00 | 0,00 | 0,00 | 0,00 | 79,5 |
| [exact](2bit-v25-exact.csv) | Zweiten Folgewert quantisieren | 74,2 | 0,00 | -0,01 | -0,04 | -0,01 | 79,2 |
| [reach](2bit-v25-reach.csv) | Reichweite bis 24 Samples | 81,0 | +0,36 | -0,56 | -0,11 | -0,04 | 161,4 |
| [smooth](2bit-v25-smooth.csv) | Fehler des Vorgängers einbeziehen | 78,6 | +0,16 | -1,47 | -0,52 | -0,43 | 159,4 |
| [band](2bit-v25-band.csv) | Zwei vorangehende Fehler | 80,3 | +0,22 | -1,14 | -0,49 | -0,17 | 171,7 |
| [strong](2bit-v25-strong.csv) | Stärkere Gewichtung | 80,4 | -0,14 | -1,72 | -0,78 | -0,53 | 161,7 |
| [forward](2bit-v25-forward.csv) | Leise Passagen schützen, Suchabbruch korrigiert | 100,7 | -0,23 | -0,96 | -0,66 | -0,48 | 102,3 |
| [spread](2bit-v25-spread.csv) | Größere Abstände zwischen Pfaden | 104,3 | +0,05 | -1,56 | -0,70 | -0,43 | 182,6 |
| [tuned](2bit-v25-tuned.csv) | Fehlergewicht 0,90 und geringere Abstände | 99,3 | -0,24 | -1,39 | -0,82 | -0,54 | 142,1 |
| [precision](2bit-v25-precision.csv) | SNR-Variante ohne Fehlergewicht | 88,3 | +0,18 | -0,21 | -0,12 | -0,02 | 144,2 |
| [calm](2bit-v25-calm.csv) | Vorausschau nach lokalem Pegel gewichten | 99,9 | -0,34 | -1,18 | -0,85 | -0,57 | 96,5 |
| [lift](2bit-v25-lift.csv) | Fehlergewicht auf 1,65 erhöht | 102,9 | -0,57 | -1,38 | -0,94 | -0,60 | 134,5 |
| [drift](2bit-v25-drift.csv) | Große Schrittweiten zusätzlich bestrafen | 106,1 | -0,33 | -1,21 | -0,83 | -0,55 | 120,6 |
| [music](2bit-v25-music.csv) | Reichweiten zwischenspeichern, Fehler beim Neustart übernehmen | 98,6 | -0,34 | -1,18 | -0,85 | -0,57 | 96,5 |
| [before-finalmusic](2bit-v25-before-finalmusic.csv) | Sättigung im zweiten Schritt prüfen | 143,5 | -0,34 | -1,18 | -0,85 | -0,57 | 96,5 |
| [before-finalsnr](2bit-v25-before-finalsnr.csv) | Dasselbe für Neutral | 122,8 | +0,18 | -0,21 | -0,12 | -0,02 | 144,2 |
| [guardprobe](2bit-v25-guardprobe.csv) | Reserve und Begrenzung der Spitzenfehler | 125,8 | -0,33 | -1,15 | -0,82 | -0,56 | 98,4 |
| [finalmusic](2bit-v25-finalmusic.csv) | Klang im fertigen Encoder | 137,9 | -0,33 | -1,15 | -0,82 | -0,56 | 98,4 |
| [finalsnr](2bit-v25-finalsnr.csv) | Neutral im fertigen Encoder | 131,7 | +0,18 | -0,21 | -0,12 | -0,02 | 144,2 |
| [finalclassic](2bit-v25-finalclassic.csv) | V24-Vergleich | 108,9 | 0,00 | 0,00 | 0,00 | 0,00 | 79,5 |

Die weite Vorausschau allein erhöhte den Fehler vor dem Einsatz von 79,5 auf 161,4 PCM-Stufen. Für die Endfassung wurde sie daher in leisen Stellen abgeschwächt. Die stärkere Gewichtung „lift“ senkte den gewichteten Fehler weiter, kostete mehr SNR und erhöhte im Mittel den Spitzenfehler der Ausschnitte.

Weitere Zwischenstände sind der [Gesamtlauf vor der Pegelreserve](all-modes-v25-before-guard.csv), [Neutral vor der Reserve](2bit-v25-before-fullsnr.csv), [weitere Quellen vor der Reserve](2bit-v25-before-extra25.csv) und der [gezielte Versuch mit Pegelreserve](2bit-v25-guard.csv).

## Verifikation und Wiederholung

Der [unabhängige Decoder](verify-adpx.cjs) liest die Tabellen des C-Players und prüft Header, Länge, Padding und jedes rekonstruierte Sample gegen die JS-Vorschau. Der [Regressionstest](v25-check.cjs) prüft 126 Streams einschließlich Sättigung, identischer und gegenphasiger Kanäle, kurzer Puffer, Blockgrenzen, Filter und Automatiken. Bei einem synthetischen Testsignal stimmen die 13 unveränderten Formate und die fünf V24-Vergleiche bytegenau mit V24 überein. Die [Browserprüfung](v24-ui.cjs) kontrolliert Profilwechsel, A/B- und ABX-Logik sowie JSON-Ausgabe. Format und 68080-Decoder bleiben unverändert. Alle Zeiten sind JS-Laufzeiten auf dem Host.

Im Projektverzeichnis mit Node.js, Playwright, Chrome und den lokalen Eingabedateien ausführen. Die historischen Versuchsnamen stehen für die jeweiligen Zwischenstände. Für eigene Messungen einen neuen Namen wählen.

~~~powershell
node tests/v25-check.cjs
$env:ADPX_VERSION="25"
node tests/v24-ui.cjs
node tests/encoder.cjs "" 25 0 12
node tests/encoder.cjs "" 25 4096 4 1
$env:V24_JOBS="4"
node tests/v24-full.cjs 25
node tests/v25-two.cjs fullsnr 25 full snr
node tests/v25-two.cjs extra24 24 extra
node tests/v25-two.cjs extra25 25 extra
node tests/v25-two.cjs time24 24 probe
node tests/v25-two.cjs time25 25 probe
node tests/v25-results.cjs
~~~
