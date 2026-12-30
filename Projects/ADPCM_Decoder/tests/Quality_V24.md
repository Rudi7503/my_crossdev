# ADPX V24 – Messung und Hörvergleich

[V24 öffnen](../Encoder_V24.html) · [Plan und Abnahme](Plan_V24.md) · [Volltest](all-modes-v24-final.csv) · [Kontrollskript](v24-check.cjs)

## Bedienung

Für einen Vergleich dieselbe Datei und dasselbe Format verwenden. Die neutrale Einstellung ohne gezielte Nachsuche entspricht der V23-Suche bei festem Format. Zuerst mit deaktivierter, dann mit aktivierter gezielter Nachsuche kodieren. Für den Klangvergleich zwischen Profilen einmal Shaping aus und einmal Automatik wählen. Die neue Bewertungsfunktion vergleicht auch die Automatik-Kandidaten. Das Profil „16 Bänder“ bleibt eine der vier verfügbaren Rauschformungen. Die davon unabhängige 32-Band-Analyse läuft für alle Kandidaten und Modi.

„ABX um … s starten“ führt zum auffälligsten Fenster des letzten Durchlaufs. Für spätere Stellen zuerst die gesamte Datei kodieren. „ABX Quelle“ prüft in zwölf Runden, ob sich die ungefilterte Rekonstruktion von der Quelle unterscheiden lässt. Beim verdeckten A/B-Vergleich kann man anhand derselben Quelle zwischen den letzten beiden pegelabgeglichenen Fassungen wählen oder keinen Unterschied angeben. Die Zuordnung wird nach der Antwort aufgelöst. Die JSON-Datei dokumentiert Einstellungen, Kandidaten, Einzelwerte und abgegebene Antworten. Die Funktionsprüfung erfolgte automatisiert. Ein menschlicher Hörtest steht aus.

## Vollständige Musikdateien

Zwei MP3s mit jeweils 1.357.056 Frames, 44,1 kHz, je 18 feste Modi ohne Stereo-Automatik, zwölf Pfade, 3 % Nachsuche, Shaping aus, Filter aus, Pre 100 %. Referenz ist das dekodierte und auf 16 Bit gerundete PCM, bei Mono der gerundete Downmix. Alle 36 Bitstreams bestanden die Überprüfung mit dem unabhängigen JS-Decoder und behielten die Bytezahl des [V23-Laufs](all-modes-v23.csv). Der Test prüft die PCM-Übereinstimmung mit der Vorschau, keine Verlustfreiheit oder Hardwareleistung.

Die zusätzliche Nachsuche wurde in 25 von 36 Dateien mit 371 geänderten Kanalabschnitten übernommen. Vergleichsbasis ist der erste vollständige Durchlauf einschließlich der bisherigen V23-Nachsuche. Sein SNR und die Anzahl der M/S-Clips wurden mit dem früheren V23-Protokoll abgeglichen. In keinem Fall verschlechtern sich SNR oder Clipanzahl durch die zusätzliche Suche.

| Kennzahl | Vorher Ø | Nachher Ø | Kleiner / gleich / größer |
|---|---:|---:|---:|
| Fehlerwert | 3,31765 | 3,31720 | 25 / 11 / 0 |
| NMR in dB | -2,71517 | -2,71663 | 24 / 11 / 1 |
| Schlechtestes 1 % in dB | 6,55480 | 6,54728 | 17 / 15 / 4 |
| Fenster über Schwelle in % | 65,50987 | 65,50463 | 2 / 34 / 0 |
| Separat gewichteter Fehler in dBFS | -39,16502 | -39,16533 | 24 / 11 / 1 |

Kleinere Werte sind günstiger. In der Spalte „gleich“ gilt die CSV-Präzision. Das sind arithmetische Mittel pro Fall. Sehr kleine Änderungen sind kein Nachweis eines wahrnehmbaren Gewinns. Die unabhängige Gewichtung fließt nicht in die Auswahl ein.

### Kakao bei Lotte

| Modus | SNR dB | NMR dB | Schlechtestes 1 % dB | Über Schwelle % | Auffällig bei s | Nachsuche Δ Fehlerwert | Zeit s |
|---|---:|---:|---:|---:|---:|---:|---:|
| 2Mono | 21,570 | 9,15 | 18,64 | 99,8 | 18,332 | -0,000309 | 11,68 |
| 2LR | 21,689 | 9,01 | 18,01 | 99,9 | 18,344 | 0,000000 | 21,56 |
| 2MS | 21,695 | 9,01 | 18,03 | 99,9 | 18,321 | -0,000041 | 24,07 |
| 3Mono | 27,207 | 3,14 | 13,01 | 99,7 | 18,332 | 0,000000 | 10,50 |
| 3LR | 27,327 | 2,99 | 12,30 | 99,8 | 18,332 | -0,000138 | 23,02 |
| 3MS | 27,332 | 3,01 | 12,45 | 99,8 | 14,791 | -0,000568 | 32,18 |
| 4Mono | 32,331 | -2,70 | 7,88 | 74,0 | 18,344 | -0,000011 | 22,39 |
| 4LR | 32,456 | -2,91 | 6,70 | 79,9 | 18,344 | 0,000000 | 40,22 |
| 4MS | 32,461 | -2,87 | 6,94 | 79,4 | 18,344 | -0,000029 | 53,12 |
| 5Mono | 37,351 | -8,35 | 1,82 | 27,0 | 18,344 | 0,000000 | 48,85 |
| 5LR | 37,464 | -8,53 | 0,72 | 33,8 | 18,344 | -0,000266 | 50,11 |
| 5MS | 37,478 | -8,51 | 0,83 | 31,1 | 18,344 | -0,000040 | 47,75 |
| 6Mono | 41,666 | -13,23 | -3,37 | 4,5 | 18,344 | 0,000000 | 21,77 |
| 6LR | 41,776 | -13,41 | -4,42 | 5,6 | 18,332 | -0,000039 | 43,56 |
| 6MS | 41,796 | -13,39 | -4,15 | 4,6 | 18,355 | -0,000123 | 44,66 |
| 32MS | 26,807 | 3,82 | 12,63 | 99,8 | 14,791 | -0,000609 | 25,37 |
| 42MS | 30,612 | 0,14 | 8,12 | 94,8 | 18,344 | -0,000016 | 30,75 |
| 53MS | 35,848 | -5,70 | 1,87 | 58,1 | 18,344 | -0,000888 | 24,13 |

### Satt und stolz

| Modus | SNR dB | NMR dB | Schlechtestes 1 % dB | Über Schwelle % | Auffällig bei s | Nachsuche Δ Fehlerwert | Zeit s |
|---|---:|---:|---:|---:|---:|---:|---:|
| 2Mono | 21,051 | 7,83 | 17,40 | 99,9 | 3,123 | -0,000080 | 10,69 |
| 2LR | 21,077 | 7,68 | 17,14 | 99,9 | 3,146 | -0,000161 | 21,27 |
| 2MS | 21,072 | 7,69 | 16,92 | 99,9 | 3,123 | 0,000000 | 22,20 |
| 3Mono | 26,716 | 1,78 | 11,00 | 99,3 | 3,123 | -0,002724 | 9,45 |
| 3LR | 26,711 | 1,68 | 10,42 | 99,8 | 2,067 | -0,000268 | 19,33 |
| 3MS | 26,737 | 1,67 | 10,59 | 99,8 | 3,123 | -0,003072 | 21,33 |
| 4Mono | 31,872 | -3,97 | 5,89 | 70,8 | 9,091 | 0,000000 | 14,21 |
| 4LR | 31,882 | -4,14 | 5,17 | 77,4 | 9,102 | -0,000016 | 30,18 |
| 4MS | 31,897 | -4,13 | 5,11 | 77,0 | 9,102 | 0,000000 | 34,27 |
| 5Mono | 36,879 | -9,51 | -0,07 | 22,3 | 9,079 | 0,000000 | 19,70 |
| 5LR | 36,891 | -9,69 | -0,84 | 28,2 | 9,590 | -0,000039 | 37,54 |
| 5MS | 36,896 | -9,66 | -0,60 | 25,8 | 9,590 | 0,000000 | 37,37 |
| 6Mono | 41,206 | -14,34 | -5,29 | 2,6 | 9,590 | -0,000786 | 19,48 |
| 6LR | 41,213 | -14,47 | -6,05 | 3,3 | 9,590 | -0,000051 | 36,87 |
| 6MS | 41,210 | -14,48 | -6,11 | 2,6 | 9,102 | -0,000739 | 35,77 |
| 32MS | 25,852 | 3,01 | 12,35 | 99,8 | 3,123 | -0,001712 | 19,32 |
| 42MS | 29,027 | 0,22 | 10,58 | 97,3 | 3,146 | 0,000000 | 23,98 |
| 53MS | 34,354 | -5,66 | 4,09 | 61,0 | 3,123 | -0,003426 | 21,63 |

Für den Volltest liefen vier Node-Worker parallel. Ein Durchlauf je Modus nach einer Sekunde Warmup. Summe der Worker-Zeiten 1010,27 s einschließlich Analyse, ohne MP3-Import, unabhängigen Bitreader und Kontrollfilter. Parallel laufende Tests beeinflussen die Zeiten. Sie sind keine seriellen Laufzeitvergleiche mit V23.

## Shaping-Automatik und Zwischenstände

Je Format und Datei zwei Ausschnitte mit 8.192 Frames ab 0 und 8,10 bzw. 7,63 Sekunden. Die CSV-Zeit ist der Median von drei Durchläufen je Probe nach einem Warmup. Die folgenden Stufen dokumentieren auch verworfene Modellvarianten. Vor und nach Einführung der Hörschwelle sind die Modellwerte nicht direkt vergleichbar.

| Log | Schritt | Fälle | Zeit Σ s | SNR Ø dB | NMR Ø dB | Fenster über Schwelle Ø % |
|---|---|---:|---:|---:|---:|---:|
| [v24measure](all-modes-v24measure.csv) | Analyse, konstante Schwelle | 72 | 7,02 | 26,73 | 12,62 | 89,62 |
| [v24target](all-modes-v24target.csv) | Gezielte Nachsuche und Auswahl | 72 | 7,68 | 26,73 | 12,62 | 89,62 |
| [v24auto](all-modes-v24auto.csv) | Automatik, konstante Schwelle | 72 | 28,86 | 26,45 | 11,69 | 89,71 |
| [v24floor0](all-modes-v24floor0.csv) | Endstand neutral | 72 | 14,68 | 26,73 | -3,74 | 59,07 |
| [v24floor4096](all-modes-v24floor4096.csv) | Endstand Automatik | 72 | 31,34 | 26,51 | -4,40 | 59,31 |

Beim [ersten Volltest](all-modes-v24-flat.csv) mit konstanter Untergrenze meldete 6 Bit L/R im Mittel 99,85 % der Fenster über der Schwelle, vor allem wegen der höchsten Frequenzbänder. Das finale Modell berücksichtigt die frequenzabhängige Hörschwelle. Die auffälligen Fenster sind keine Schätzung der tatsächlich hörbar gestörten Spieldauer.

Die Automatik wählte bei den 72 Proben in der Reihenfolge neutral / dynamisch / FFT / 16-Band-Profil 44 / 1 / 2 / 25 Mal. Gegenüber neutral änderte sich der mittlere Fehlerwert um -0,2528 und der SNR um -0,217 dB. Der unabhängige gewichtete Fehler war in 12 / 44 / 16 Fällen kleiner / gleich / größer.

## Rechenverfahren und Grenzen

- **Fenster und Maskierung**. Ungefiltertes, zeitgleiches L/R mit 1.024 Samples, Hann-Fenster und 512 Samples Vorschub. Am Rand wird mit Nullen ergänzt. Die 32 Bänder sind auf einer asinh-Skala bis zur Nyquist-Frequenz gleich breit. Bandenergie, spektrale Flachheit und Nachbarbänder liefern einen einfachen Maskierungsansatz. Die untere Grenze folgt einer [Hörschwellennäherung](https://repository.tudelft.nl/file/File_18c91373-c12e-49ef-b94b-98146acf7490#page=77). Angenommen werden 90 dB SPL für einen Vollaussteuerungssinus, mindestens 0,25 Leistungseinheiten je Band und eine obere Begrenzung der Schwellenkurve bei 100 dB SPL. Das Modell kennt weder Wiedergabepegel noch Hörvermögen der Person. Die Anzeige dient zum relativen Vergleich bei derselben Abtastrate und Quelle.
- **NMR**. Fehlerleistung geteilt durch geschätzte Maskierungsleistung. Zuerst über Bänder und Kanäle, dann über Fenster linear mitteln und mit 10 log10 in dB umrechnen. Die Untergrenze der Anzeige ist −120 dB. Das schlechteste Prozent mittelt die größten aufgerundet 1 % der Fensterwerte. Der Anteil über Schwelle zählt Fenster, in denen wenigstens ein Kanal in einem Band mindestens +1,5 dB erreicht. Das sind an [BS.1387, Abschnitte 4.5 und 4.6](https://www.itu.int/rec/R-REC-BS.1387-2-202305-I/en) angelehnte Diagnosen. Sie können bei niedrigeren Bittiefen sättigen. Dann sind NMR und schlechtestes Prozent aussagekräftiger. Der Maskierungsfehler ist das Mittel von 10 log10(1 + Verhältnis) über alle Bänder, Kanäle und Fenster.
- **Harmonische Struktur**. Die EHS-Näherung misst den größten relativen Cepstralpeak der zentrierten, gefensterten Log-Spektraldifferenz für periodische Abstände von ungefähr 80 bis 2.000 Hz. Die Fenster werden nach Fehlerauffälligkeit gewichtet. Die Berechnung verwendet die linearen Frequenzbins. Sie implementiert nicht den normativen EHS-Algorithmus.
- **Einsätze**. Für jedes Kanalereignis mit mehr als achtfachem Energieanstieg über einer Mindestgrenze wird der Startpunkt innerhalb eines 2-ms-Abschnitts bestimmt. Fehler in den unmittelbar vorhergehenden 2 ms werden in dBFS erfasst. In den folgenden 4 ms wird die Fehlerenergie zur Quellenergie in Beziehung gesetzt. Bei fehlendem Einsatz bleiben diese Felder leer.
- **Stereo**. Die Abweichung der Pegeldifferenz (ICLD) wird als gewichteter RMS-Wert in dB gemessen. Phasenfehler (ICPD) verwenden den kürzesten Winkel zwischen den komplexen Kreuzspektren, gewichtet mit der kleineren Kohärenz. ICC ist die RMS-Differenz der Beträge der bandweisen normierten Kreuzspektren. Phasen- und Kohärenzbeiträge setzen Signal auf beiden Quellkanälen voraus. Mono erhält keine Stereowerte.
- **Auswahl**. Die Funktion perceptualScore kombiniert die Fehlermaße mit fest gewählten, nicht durch Hörstudien kalibrierten Gewichten. Für die Profilwahl wird ein kleiner SNR-Zuschlag pro dB Verlust addiert. Die bisherigen V23-Grenzen für SNR, Spitzen, Clipping und Filter bleiben erhalten. Zusätzlich dürfen schlechtestes Prozent und Vorgeräusch höchstens um je 1 dB steigen. Die Stereo-Automatik kombiniert den Modellwert mit dem logarithmisch gewichteten bisherigen PCM- und Stereofehler. Es gibt keinen Wechsel innerhalb einer Datei.
- **Nachsuche**. Nur für neutrale Kandidaten ohne gewichteten Filter und bei weniger als 64 Basispfaden. Auf die bisherige Suche folgt optional ein weiterer Durchlauf mit dem gewählten Prozentbudget. Die Priorität je 256 Frames folgt dem zeitlich überlappenden Maskierungsfehler und den höchsten Bandüberschreitungen. Die alternative Suche prüft auch einen einzelnen Rückkehrcode. Unveränderte Folgedaten werden nur bei identischem PCM-Prädiktor und Schrittindex wiederverwendet. Der lokale Fehler muss sinken. Vor der Übernahme wird die gesamte Alternative neu dekodiert und ausgewertet. Bei schlechterem SNR, mehr M/S-Clips, fehlendem Gewinn im Modellwert, einem Anstieg des schlechtesten Prozents über 0,05 dB oder des Vorgeräuschs über 0,1 dB bleibt die erste Fassung erhalten.
- **Unabhängige Kontrolle**. [weighted24.cjs](weighted24.cjs) verwendet getrennt vom Auswahlmodell ein symmetrisches FIR mit 129 Koeffizienten aus der [Frequenzkurve nach BS.468-4, Tabelle 1](https://www.itu.int/dms_pubrec/itu-r/rec/bs/R-REC-BS.468-4-198607-I%21%21PDF-E.pdf#page=2) und misst die RMS-Abweichung in dBFS. Keine Quasi-Spitzenmessung und kein standardisierter Hörqualitätswert. Amplituden- und Spektralfehler können sich anders entwickeln als diese Kennzahl. Keine PEAQ-, Zimtohrli- oder ViSQOL-Ergebnisse.

## Nachprüfen

Im Ordner Projects/ADPCM_Decoder mit Node.js und für Browser- und MP3-Tests zusätzlich Playwright und Chrome. Die MP3s bleiben lokal. Messskripte überschreiben die gleichnamigen CSV-Dateien. Ohne V24_JOBS arbeitet der Volltest seriell.

~~~powershell
node tests/v24-metrics.cjs
node tests/v24-safety.cjs
node tests/v24-ui.cjs
node tests/encoder.cjs "" 24 0 12
node tests/encoder.cjs "" 24 4096 4 1
$env:V24_JOBS="4"
node tests/v24-full.cjs
$env:ADPX_PROBE="1"
foreach ($shape in 0,4096) {
    $env:ADPX_SHAPE=$shape
    $env:ADPX_STAGE="v24floor$shape"
    node tests/all-modes.cjs 24
}
node tests/v24-check.cjs
~~~

[Synthetische Messwerte](v24-metrics.txt) · [Sicherheitstests](v24-safety.txt) · [Browserprüfung](v24-ui.txt) · [Neutral](v24-raw.txt) · [Automatiken](v24-automatic.txt). Die letzten beiden Dateien verwenden das Spaltenformat von [encoder-quality.csv](encoder-quality.csv).
