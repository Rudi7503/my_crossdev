# ADPX V22 im Vergleich mit V21

36 von 36 Volltests mit höherem SNR bei identischer Dateigröße. Alle 36 Bitstreams bestanden die unabhängige JS-Prüfung. Der mittlere Gewinn über alle Fälle beträgt 0.89 dB. Die gesamte Worker-Zeit stieg von 125.30 auf 334.28 Sekunden (Faktor 2.67).

V22 sucht standardmäßig mit zwölf statt acht Basispfaden. Ohne Filter und Rauschformung fasst der Encoder ähnliche Prädiktoren mit gleichem Schrittindex zusammen. Die Toleranz hängt von der Bittiefe ab. Die Suche beginnt nahe am Zielwert. Bei 5 und 6 Bit prüft sie bis zu vier Folgeschritte und schätzt das zusätzliche Rauschen bei steigender Schrittweite. Die Schätzung beeinflusst nur die Rangfolge. ADPX-Layout und Decoder bleiben unverändert.

## Vollständige Dateien

Chrome dekodierte beide MP3s mit 44,1 kHz. Referenz ist das auf 16 Bit gerundete PCM, bei Mono der gerundete Mittelwert beider Kanäle. Mono-SNR erfasst keinen Verlust der Stereobreite. Jeder Modus lief einzeln ohne Automatik, Filter oder Shaping, mit 100 % Pre. Nach einer Sekunde Warmup folgt eine Messung inklusive Analyse, ohne MP3-Import und Prüfdecoder. Laufzeiten können durch parallele Tests schwanken. Keine Hardwaremessung.

Über alle Läufe meldete V21 11 M/S-Clips, V22 meldete 8. Die Spalten für Spitzenfehler (PCM-Einheiten) und M/S-Clips gelten für V22. Die Rohdaten für [V21](all-modes-v21.csv) und [V22](all-modes-v22.csv) enthalten auch segmentales SNR, Tiefpass-SNR und Bandabweichung.

### Kakao bei Lotte

| Modus | V21 dB | V22 dB | Gewinn dB | V21 s | V22 s | Spitze | Clips |
|---|---:|---:|---:|---:|---:|---:|---:|
| 2Mono | 21.358 | 21.536 | 0.178 | 1.41 | 3.58 | 11569 | 0 |
| 2LR | 21.478 | 21.652 | 0.174 | 2.74 | 7.10 | 11572 | 0 |
| 2MS | 21.480 | 21.662 | 0.182 | 2.94 | 7.66 | 9649 | 0 |
| 3Mono | 26.346 | 26.990 | 0.644 | 1.82 | 4.22 | 9533 | 0 |
| 3LR | 26.444 | 27.090 | 0.646 | 3.76 | 8.38 | 10690 | 0 |
| 3MS | 26.445 | 27.106 | 0.661 | 3.91 | 8.75 | 9615 | 0 |
| 4Mono | 32.043 | 32.300 | 0.257 | 2.07 | 4.64 | 3647 | 0 |
| 4LR | 32.172 | 32.434 | 0.262 | 5.82 | 13.25 | 3615 | 0 |
| 4MS | 32.185 | 32.434 | 0.249 | 4.20 | 9.45 | 3227 | 0 |
| 5Mono | 36.535 | 37.241 | 0.706 | 2.16 | 6.55 | 3163 | 0 |
| 5LR | 36.643 | 37.365 | 0.722 | 4.35 | 21.70 | 2641 | 0 |
| 5MS | 36.664 | 37.371 | 0.707 | 4.77 | 13.49 | 3165 | 0 |
| 6Mono | 38.443 | 41.433 | 2.990 | 2.51 | 6.83 | 2230 | 0 |
| 6LR | 38.559 | 41.572 | 3.013 | 4.95 | 14.14 | 2036 | 0 |
| 6MS | 38.553 | 41.568 | 3.015 | 5.41 | 14.86 | 2470 | 0 |
| 32MS | 26.031 | 26.616 | 0.585 | 3.46 | 8.32 | 9655 | 0 |
| 42MS | 30.349 | 30.581 | 0.232 | 3.64 | 9.32 | 3223 | 0 |
| 53MS | 34.886 | 35.647 | 0.761 | 4.26 | 12.58 | 3190 | 0 |

### Satt und stolz

| Modus | V21 dB | V22 dB | Gewinn dB | V21 s | V22 s | Spitze | Clips |
|---|---:|---:|---:|---:|---:|---:|---:|
| 2Mono | 20.829 | 21.011 | 0.182 | 1.32 | 3.68 | 18194 | 0 |
| 2LR | 20.862 | 21.034 | 0.172 | 2.66 | 7.87 | 20320 | 0 |
| 2MS | 20.850 | 21.036 | 0.186 | 2.94 | 7.95 | 18311 | 1 |
| 3Mono | 25.843 | 26.491 | 0.648 | 1.78 | 4.20 | 19132 | 0 |
| 3LR | 25.843 | 26.474 | 0.631 | 3.51 | 8.24 | 20086 | 0 |
| 3MS | 25.859 | 26.513 | 0.654 | 3.84 | 8.64 | 19331 | 1 |
| 4Mono | 31.592 | 31.844 | 0.252 | 1.90 | 4.60 | 2496 | 0 |
| 4LR | 31.601 | 31.861 | 0.260 | 3.88 | 8.78 | 2551 | 0 |
| 4MS | 31.616 | 31.871 | 0.255 | 4.33 | 9.68 | 2598 | 0 |
| 5Mono | 36.089 | 36.783 | 0.694 | 2.16 | 6.73 | 2146 | 0 |
| 5LR | 36.083 | 36.790 | 0.707 | 4.30 | 13.02 | 1984 | 0 |
| 5MS | 36.117 | 36.806 | 0.689 | 4.61 | 13.30 | 2135 | 2 |
| 6Mono | 37.987 | 40.993 | 3.006 | 2.44 | 6.85 | 2007 | 0 |
| 6LR | 37.959 | 41.013 | 3.054 | 4.86 | 13.72 | 1880 | 0 |
| 6MS | 37.952 | 41.015 | 3.063 | 5.29 | 14.30 | 2105 | 0 |
| 32MS | 25.139 | 25.683 | 0.544 | 3.37 | 8.21 | 19200 | 1 |
| 42MS | 28.797 | 29.014 | 0.217 | 3.68 | 8.60 | 3019 | 1 |
| 53MS | 33.534 | 34.204 | 0.670 | 4.24 | 11.09 | 3661 | 2 |

## Entwicklung auf kurzen Ausschnitten

Je eine Sekunde ab einem Drittel der möglichen Startpositionen, 8192 Frames Warmup. Mittelwert der SNR-Differenzen gegenüber base21 und Summe der Worker-Zeiten für 36 Fälle. Die Zwischenstände sind Versuche, keine eigenständigen Releases. Die Ausschnitte sind Teil der Volltests.

| Protokoll | Versuch | Gewinn dB | Zeit s |
|---|---|---:|---:|
| [base21](all-modes-base21.csv) | V21 mit acht Pfaden | 0.00 | 4.59 |
| [noise22](all-modes-noise22.csv) | Rauschprognose für alle Bittiefen | 0.18 | 5.00 |
| [diverse22](all-modes-diverse22.csv) | Ähnliche Zustände zusammenfassen | 0.54 | 5.67 |
| [tuned22](all-modes-tuned22.csv) | Zwölf Pfade und getrennte Gewichte | 0.63 | 10.38 |
| [ordered22](all-modes-ordered22.csv) | Zielnahe Codes zuerst prüfen | 0.75 | 10.02 |
| [spread22](all-modes-spread22.csv) | Toleranz je Bittiefe | 0.80 | 9.79 |
| [balance22](all-modes-balance22.csv) | Gewichte angepasst | 0.82 | 9.87 |
| [round22](all-modes-round22.csv) | Rundungsfehler des Folgeschritts | 0.84 | 10.61 |
| [debt22](all-modes-debt22.csv) | Schrittweitenanstieg bei 5 und 6 Bit berücksichtigen | 0.83 | 10.82 |
| [equal22](all-modes-equal22.csv) | V22 mit acht Pfaden | 0.68 | 6.40 |

## Nachprüfung

Im Projektordner mit Node.js, Playwright, Chrome und beiden lokalen MP3s startet `node tests/all-modes.cjs 22` den Volltest. Für den kurzen Vergleich die Umgebungsvariablen `ADPX_STAGE=equal22` und `ADPX_BEAM=8` setzen. Läufe überschreiben das gleichnamige Protokoll.

Der optionale FFT-Modus bricht die Suche nur anhand der monotonen Fehlergrenze ab. Der spektrale Zuschlag kann für weiter entfernte Kandidaten wieder sinken. Dieser Fix betrifft die Volltests ohne FFT nicht. Synthetische Messungen mit `node tests/encoder.cjs "" 22 1024 4 1` [vorher](fft-v22-before.txt) und [nachher](fft-v22-after.txt) sowie [ohne Shaping](raw-v22.txt) mit `node tests/encoder.cjs "" 22 0 12`. Spalten wie in [encoder-quality.csv](encoder-quality.csv).

## Hörvergleich

In [V22](../Encoder_V22.html) die MP3 laden, L/R kodieren und „ABX Quelle“ wählen. A und B sind zufällig zugewiesene, im Effektivpegel abgeglichene Ausschnitte der Quelle und der ungefilterten ADPX-Vorschau. Pro Runde X anhören und A oder B zuordnen. Nach zwölf Runden erscheint die Auflösung. Der Ablauf wurde in Chrome mit 5 und 6 Bit automatisiert geprüft. Das ist kein menschlicher Hörtest. Das SNR misst die zusätzliche Abweichung zur dekodierten MP3. Es belegt keine akustische Transparenz.
