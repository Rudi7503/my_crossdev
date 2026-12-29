# ADPX Studio V23

[Encoder im Browser öffnen](../Encoder_V23.html) · [Vergleichsversion V22](../Encoder_V22.html) · [V22-Protokoll](Quality_V22.md)

## Einstellung für Musik

Für maximale gemessene Genauigkeit mit 6 Bit L/R, Qualität 12, Shaping aus und Bypass beginnen. Bei gleichem Bitbudget auch M/S vergleichen. Der zweite Durchlauf prüft standardmäßig 3 % der 256-Frame-Abschnitte je unabhängig kodiertem Kanal. Wer schneller exportieren möchte, kann ihn abschalten. Die Wahl der Schrittweiten ist auf der Encoderseite geändert. Der 21-Byte-Header, die 15-Byte-Packung und die Decodertabellen bleiben unverändert. Kein Hardwarelauf.

## Volltest

36 von 36 Fällen mit höherem SNR als V22, im Mittel 0,121 dB. Alle 36 Bitstreams sind gleich groß wie bei V22 und stimmen beim unabhängigen Rücklesen Sample für Sample mit der Vorschau überein. Das bedeutet keine verlustfreie Kodierung. M/S-Übersteuerungen insgesamt 8 → 7. In 3 Fällen steigt der Spitzenfehler, in 23 die spektrale Abweichung.

Gesamte gemessene Worker-Zeit 334,28 → 511,86 s (Faktor 1,53). Das ist der Aufwand aller Änderungen zusammen. Je Modus ein Lauf nach einer Sekunde Warmup, einschließlich Analyse, ohne Import und Prüfdecoder. Teilweise liefen parallel weitere Tests. V22-Zeiten stammen aus dem früheren Lauf, daher sind die Zeitverhältnisse Näherungswerte.

Referenz ist die in Chrome mit 44,1 kHz dekodierte und auf 16 Bit gerundete MP3. Mono vergleicht den gerundeten Downmix. Stereo-Automatik und Shaping aus, zwölf Basispfade, Filter aus, 100 % Pre. Diese Messung prüft die neutrale Suche. Nach Ergänzung der optionalen Profile und der Stereo-Automatik wurden die neutralen Ergebnisse auf allen 72 kurzen Proben abgeglichen. Die Messwerte vom SNR bis zum Clipzähler blieben gleich. Rohdaten [v22](all-modes-v22.csv) und [v23](all-modes-v23.csv).

### Kakao bei Lotte

| Modus | V22 dB | V23 dB | Δ dB | V22 s | V23 s | Spitze V23 | M/S-Clips V22 → V23 |
|---|---:|---:|---:|---:|---:|---:|---:|
| 2Mono | 21,536 | 21,569 | 0,033 | 3,58 | 5,85 | 9267 | 0 → 0 |
| 2LR | 21,652 | 21,689 | 0,037 | 7,10 | 11,37 | 10316 | 0 → 0 |
| 2MS | 21,662 | 21,695 | 0,033 | 7,66 | 11,58 | 9296 | 0 → 0 |
| 3Mono | 26,990 | 27,207 | 0,217 | 4,22 | 4,94 | 7657 | 0 → 0 |
| 3LR | 27,090 | 27,327 | 0,237 | 8,38 | 10,48 | 8471 | 0 → 0 |
| 3MS | 27,106 | 27,332 | 0,226 | 8,75 | 10,85 | 7698 | 0 → 0 |
| 4Mono | 32,300 | 32,331 | 0,031 | 4,64 | 8,34 | 3213 | 0 → 0 |
| 4LR | 32,434 | 32,456 | 0,022 | 13,25 | 18,46 | 3437 | 0 → 0 |
| 4MS | 32,434 | 32,461 | 0,027 | 9,45 | 17,20 | 3017 | 0 → 0 |
| 5Mono | 37,241 | 37,351 | 0,110 | 6,55 | 9,80 | 2358 | 0 → 0 |
| 5LR | 37,365 | 37,464 | 0,099 | 21,70 | 18,76 | 2209 | 0 → 0 |
| 5MS | 37,371 | 37,478 | 0,107 | 13,49 | 19,00 | 2378 | 0 → 0 |
| 6Mono | 41,433 | 41,666 | 0,233 | 6,83 | 12,05 | 1930 | 0 → 0 |
| 6LR | 41,572 | 41,776 | 0,204 | 14,14 | 23,08 | 1946 | 0 → 0 |
| 6MS | 41,568 | 41,795 | 0,227 | 14,86 | 23,48 | 1964 | 0 → 0 |
| 32MS | 26,616 | 26,807 | 0,191 | 8,32 | 12,35 | 7654 | 0 → 0 |
| 42MS | 30,581 | 30,612 | 0,031 | 9,32 | 16,19 | 3372 | 0 → 0 |
| 53MS | 35,647 | 35,847 | 0,200 | 12,58 | 18,17 | 2838 | 0 → 0 |

### Satt und stolz

| Modus | V22 dB | V23 dB | Δ dB | V22 s | V23 s | Spitze V23 | M/S-Clips V22 → V23 |
|---|---:|---:|---:|---:|---:|---:|---:|
| 2Mono | 21,011 | 21,051 | 0,040 | 3,68 | 7,20 | 18090 | 0 → 0 |
| 2LR | 21,034 | 21,077 | 0,043 | 7,87 | 14,34 | 18740 | 0 → 0 |
| 2MS | 21,036 | 21,072 | 0,036 | 7,95 | 14,72 | 18128 | 1 → 1 |
| 3Mono | 26,491 | 26,714 | 0,223 | 4,20 | 5,59 | 17890 | 0 → 0 |
| 3LR | 26,474 | 26,711 | 0,237 | 8,24 | 11,69 | 18851 | 0 → 0 |
| 3MS | 26,513 | 26,736 | 0,223 | 8,64 | 12,07 | 18094 | 1 → 0 |
| 4Mono | 31,844 | 31,872 | 0,028 | 4,60 | 9,23 | 2235 | 0 → 0 |
| 4LR | 31,861 | 31,882 | 0,021 | 8,78 | 17,78 | 2510 | 0 → 0 |
| 4MS | 31,871 | 31,897 | 0,026 | 9,68 | 19,48 | 2514 | 0 → 0 |
| 5Mono | 36,783 | 36,879 | 0,096 | 6,73 | 10,64 | 1899 | 0 → 0 |
| 5LR | 36,790 | 36,891 | 0,101 | 13,02 | 20,98 | 2176 | 0 → 0 |
| 5MS | 36,806 | 36,896 | 0,090 | 13,30 | 19,81 | 1989 | 2 → 2 |
| 6Mono | 40,993 | 41,206 | 0,213 | 6,85 | 10,69 | 1609 | 0 → 0 |
| 6LR | 41,013 | 41,213 | 0,200 | 13,72 | 21,76 | 2008 | 0 → 0 |
| 6MS | 41,015 | 41,209 | 0,194 | 14,30 | 22,90 | 1634 | 0 → 0 |
| 32MS | 25,683 | 25,852 | 0,169 | 8,21 | 11,30 | 17933 | 1 → 1 |
| 42MS | 29,014 | 29,027 | 0,013 | 8,60 | 14,63 | 2982 | 1 → 1 |
| 53MS | 34,204 | 34,353 | 0,149 | 11,09 | 15,13 | 2795 | 2 → 2 |

## Was sich im Encoder ändert

- **2 und 3 Bit**. Aus kommenden Pegelsprüngen wird rückwärts die nötige Schrittweite geschätzt. Pro Sample kann der Index höchstens um zwei wachsen. Die Prognose ist am lokalen Pegel begrenzt. Leise Stellen vor einem Anstieg erhalten höheres Gewicht. Bei 2 Bit prüft die Suche außerdem alle vier unmittelbaren Nachfolger.
- **4 bis 6 Bit**. Unter den bis zu vier Nachbarcodes für das nächste Sample wählt die Prognose den günstigsten, simuliert den begrenzten PCM-Wert und bewertet einen weiteren Folgeschritt. Das ist eine Heuristik und keine vollständige Baumsuche.
- **M/S**. Die Suche schätzt den verfügbaren Spielraum anhand des anderen Eingangskanals. Nahe der Vollaussteuerung werden bis zu acht Endpfade je Kanal kombiniert. Die Bewertung berücksichtigt die tatsächliche Überschreitung der 16-Bit-Grenzen. −32768 ist gültig. Die Stereo-Automatik berücksichtigt zusätzlich Pegelbalance und Korrelation in 20-ms-Fenstern. Sie wechselt nur bei gleicher Nutzdatenrate und nur für die ganze Datei.
- **Nachsuche**. Abschnitte mit Übersteuerungsrisiko, hohen Spitzen und hohem absolutem oder relativem Fehler haben Vorrang. Die Suche wird dort mit mindestens 24 und höchstens 64 Pfaden wiederholt. Ein neuer Abschnittsanfang muss den quadratischen Fehler der dekodierten Kanäle senken und darf die Clipzahl nicht erhöhen. Für den Anschluss an alte Codes müssen Prädiktor und Index exakt übereinstimmen. Am Dateiende entfällt diese Bedingung. Die Nachsuche ist bei aktivem Shaping, Post-Gewichtung mit Filter oder 64 Basispfaden deaktiviert.
- **Maskierung**. Das experimentelle Profil schätzt für 16 Bänder aus Energie, spektraler Flachheit und Nachbarbändern die Verdeckung. Daraus entstehen zwei variable Rückkopplungskoeffizienten. An steilen Einsätzen wird die Rückkopplung zurückgenommen. Die Bewertung arbeitet über die gesamte Aufnahme mit überlappenden 1.024er Fenstern und zusätzlichen 256er Fenstern an Einsätzen. Die bisherigen Fehlerbalken und die Bandabweichung beruhen weiterhin auf maximal 64 Stichproben. Der Maskierungswert ist eine eigene Näherung, kein PEAQ oder Hörurteil.

## Protokoll der Zwischenschritte

Je zwei Ausschnitte pro Datei und 18 Formate, insgesamt 72 Fälle pro Stufe. Je 8.192 Frames ab Frame 0 und ab 8,10 s (Kakao) bzw. 7,63 s (Satt). Die Ausschnitte starten jeweils mit eigenem ADPX-Header. Die letzte Spalte summiert den Median aus drei Durchläufen je Fall nach Warmup. Der SNR-Gewinn ist relativ zu V22 auf denselben Stellen.

| Log | Versuch | Δ SNR dB | Zeit s |
|---|---|---:|---:|
| [v23base](all-modes-v23base.csv) | V22, zwölf Pfade | 0,000 | 4,41 |
| [v23rise](all-modes-v23rise.csv) | Vorbereitung auf steile Einsätze, 2 und 3 Bit | 0,600 | 4,33 |
| [v23soft](all-modes-v23soft.csv) | Vorausschau abhängig vom lokalen Pegel | 0,290 | 4,50 |
| [v23deep](all-modes-v23deep.csv) | Zweiter simulierter Folgeschritt, 5 und 6 Bit | 0,346 | 5,21 |
| [v23guard](all-modes-v23guard.csv) | Engere Pegelgrenze | 0,107 | 5,12 |
| [v23quiet](all-modes-v23quiet.csv) | Starker Schutz leiser Stellen | 0,057 | 5,03 |
| [v23adapt](all-modes-v23adapt.csv) | Moderater Schutz und Vorschau auch bei 4 Bit | 0,228 | 5,55 |
| [v23stereo](all-modes-v23stereo.csv) | M/S-Grenzen, höhere Kosten für Überschreitung und mehr Endpfade | 0,228 | 5,38 |
| [v23retry](all-modes-v23retry.csv) | Zweiter Durchlauf mit exaktem Wiederanschluss | 0,230 | 5,74 |
| [v23four](all-modes-v23four.csv) | Alle vier Nachfolger bei 2 Bit prüfen | 0,234 | 6,53 |
| [v23mix](all-modes-v23mix.csv) | Übersteuerung auch im Suchpfad bewerten und Ruhegrenze anpassen | 0,257 | 6,47 |
| [v23bands](all-modes-v23bands.csv) | Experimentelles 16-Band-Profil | -0,725 | 5,60 |
| [v23auto](all-modes-v23auto.csv) | Automatische Profilwahl | 0,029 | 21,57 |
| [v23pass0](all-modes-v23pass0.csv) | Finale neutrale Suche ohne zweiten Durchlauf | 0,255 | 6,46 |
| [v23pass1](all-modes-v23pass1.csv) | Nachsuche 1 % | 0,257 | 7,39 |
| [v23pass3](all-modes-v23pass3.csv) | Nachsuche 3 % (Standard) | 0,257 | 7,91 |
| [v23pass5](all-modes-v23pass5.csv) | Nachsuche 5 % | 0,258 | 7,87 |

Auf den kurzen Proben bedeuten 1 % und 3 % nach Aufrundung beide ein Fenster von 32. Die Nachsuche mit 3 % verbesserte 9 Kanalabschnitte. Sie gewann durchschnittlich 0,002 dB gegenüber ausgeschalteter Nachsuche. Die Summe der Medianzeiten veränderte sich um 22,4 %. Bei gleicher Last ist neu zu messen.

Die Shaping-Automatik vergleicht neutral, dynamisch, FFT und das neue 16-Band-Profil. Sie verwirft innerhalb desselben Formats Kandidaten mit über 1 dB SNR-Verlust, über 1,5 dB Verlust beim segmentalen SNR, mehr M/S-Clips oder mehr als 25 % höherer Spitze. Bei wirksamer Post-Gewichtung darf der laufzeitkorrigierte gerundete Filterfehler nicht steigen. Die Auswahl erfolgt nach dem geschätzten Maskierungsfehler mit einem kleinen Zuschlag für SNR-Verlust. Danach entscheidet bei aktiver Stereo-Automatik die Stereobewertung. Häufigkeiten auf den 72 Proben in der genannten Reihenfolge 42 / 3 / 0 / 27.

### Kontrollmaterial und Grenzen

Vorversuche auf den früheren Ein-Sekunden-Stellen beider MP3s mit jeweils einem Messlauf liegen unter [v23normal](all-modes-v23normal.csv) und [v23check](all-modes-v23check.csv). Sie dokumentieren die Suche vor bzw. nach dem Vergleich aller vier 2-Bit-Nachfolger.

Zusätzliche Kontrolle mit je einer Sekunde aus audsong und apollo-cut, Median von drei Läufen. In 32 von 36 Fällen steigt der SNR. Mittelwert 0,349 dB, ungünstigster Fall -0,026 dB. [v23other22](all-modes-v23other22.csv) und [v23other23](all-modes-v23other23.csv). Beide Aufnahmen kamen erst nach der Abstimmung der V23-Varianten zum Einsatz.

Vor dem ersten lauten Einsatz kann die Voranpassung mehr Fehler erzeugen. Das Feld pre_rms misst den RMS-Fehler der Frames 2196 bis 2259 im ersten Ausschnitt. Bei Kakao mit 3 Bit L/R steigt er von 37,9 auf 97,9 PCM-Einheiten, obwohl die Fehlerspitze im Ausschnitt von 10690 auf 6570 sinkt. Diese Stelle ab 0 s, anschließend ab 7,5 s und bei Satt ab 19,5 s anhören. Für späte Stellen die ganze Datei kodieren. „ABX Quelle“ prüft die Unterscheidbarkeit in zwölf Runden, keine Präferenz. Es gab keinen menschlichen Hörtest.

## Reproduzieren

Aus Projects/ADPCM_Decoder mit Node.js, für MP3 und Browser zusätzlich Playwright und Chrome. Die MP3s sind lokal. Die Messskripte überschreiben gleichnamige Protokolle. Für kurze Reihen jeweils einen neuen Namen als ADPX_STAGE verwenden.

~~~powershell
node tests/all-modes.cjs 23
node tests/encoder.cjs "" 23 0 12
node tests/encoder.cjs "" 23 4096 4 1
node tests/v23-safety.cjs
node tests/v23-ui.cjs
$env:ADPX_STAGE="probe_neu"
$env:ADPX_PROBE="1"
$env:ADPX_REFINE="3"
$env:ADPX_SHAPE="4096"
node tests/all-modes.cjs 23
~~~

Ohne ADPX_PROBE wählt ein benannter Test je eine Sekunde ab einem Drittel der möglichen Startpositionen. Für den Volltest ADPX_STAGE, ADPX_PROBE, ADPX_SHAPE und ADPX_REFINE entfernen. Shaping-Werte sind 0 (neutral), 512 (dynamisch), 1024 (FFT), 2048 (16 Bänder) und 4096 (Automatik).

[Synthetisch neutral](v23-raw.txt) und [beide Automatiken](v23-automatic.txt) verwenden die Spalten aus [encoder-quality.csv](encoder-quality.csv). [Sicherheitstest](v23-safety.cjs) mit 18 Formaten, Impulsen, Gegenphase, Grenzpegeln und kurzen Puffern bestanden. [Browserprotokoll](v23-ui.txt) prüft Worker, Bitstreams, ABX-Ablauf und JSON-Download.
