# W6 · Geteilte Wasseroberfläche auf dem A6000

## Ergebnis am Fisch

Der kombinierte Pfad mit Modus 5 spart 0,304 ms (4,70 %) pro DrawWater. Im ersten Durchlauf sank der Mittelwert von 6,459 auf 6,203 ms, im zweiten von 6,506 auf 6,153 ms. Das Ziel von weniger als 6 ms bleibt offen. Die Bildrate liegt weiter bei rund 59,8 FPS.

| Modus | Verfahren | Wasser ms | p95 ms | DrawFrame ms | FPS |
|---|---|---:|---:|---:|---:|
| 0 | W5a | 6.4827 | 6.8621 | 11.5013 | 59.845 |
| 1 | Direkte Adressierung | 6.2882 | 6.6883 | 11.4057 | 59.816 |
| 3 | Direkt, zeilenweise | 6.9122 | 7.3451 | 11.9928 | 59.815 |
| 4 | Geteilte Oberfläche | 6.3254 | 6.7288 | 11.3279 | 59.818 |
| 5 | Direkt und geteilt | 6.1783 | 6.5902 | 11.2878 | 59.814 |
| 7 | Direkt, zeilenweise und geteilt | 6.6306 | 7.0730 | 11.7307 | 59.818 |

## Umsetzung und Prüfung

Die AMMX64-Schleife liest die vorgemischte W5a-Phase direkt. Der Speicherbedarf für die Textur bleibt bei 64 KiB plus 64 Byte Reserve. Die Routine beschneidet den sichtbaren Bereich einmal je vertikalem Teilstück und überspringt die Berechnung der zweiten Texturadresse. Sie benötigt ein aktives W5a, AmmxAvg, Alpha 112 bis 143 und 640 × 480 Pixel mit 1280 Byte Zeilenabstand. Sonst bleibt der bisherige Pfad aktiv. Kein TOUCH und kein AMMX128 im neuen Wassercode.

Bei einem zusammenhängenden Oberflächenabschnitt liegen die Wellen zwischen −2 und +2 Pixeln. Jede Kachel zeichnet nur die Zeilen vom eigenen Wellenwert bis einschließlich +1. Die Zeilen +2 bis +19 werden gemeinsam gezeichnet. Die Textur bricht weiterhin bei 128 um. Die zeilenweise Variante wiederholt die Einrichtung der Teilstücke häufiger. Sie führt deutlich mehr Befehle aus und bleibt deaktiviert.

A6000, Core 12900, angenommene 99 MHz. Zwei Neustarts für zwei Läufe mit je 240 Aufwärmbildern und 24 Blöcken zu 60 Messbildern mit versetzter Reihenfolge. Die Kamera blieb bei (6105, 1026) in Temple mit Alpha 136. Gegner bewegen sich. DrawWater umfasst die laufende Vormischung. DrawFalls wurde separat erfasst. Die frühere W5a-Messung hatte zusätzliche Messpunkte in jedem Blit. Hier dient der im selben Programm gemessene Modus 0 als Vergleich.

Der C-Test vergleicht 3072 Rechtecke mit 128 Phasen in zwei Reihenfolgen samt Randbereichen. Vergleich der gesamten Puffer nach je 16 Phasen, diff = 0. Zusätzlich wurden 128 vollständige Bildpuffer direkt nach DrawWater verglichen, jeweils mit demselben Ausgangsbild und zurückgesetzter Wasserzeit. 60 Bilder in Modus 4, vier in Modus 7, 60 in Modus 5 und vier in Modus 1. Keine Abweichung. Andere Level wurden nicht durchgespielt.

## Hardwarezähler je DrawWater

| Messung | CCC | IEP1 | IEP2 | IEP3 | DCH | DCM | BPC | BPW | IPC | Anton % | Bruno % | Cesar % |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 0 | 641784 | 369251 | 55390 | 0 | 0 | 0 | 0 | 0 | 0.662 | 86.96 | 13.04 | 0.00 |
| 1 | 622536 | 364061 | 52026 | 0 | 0 | 0 | 0 | 0 | 0.668 | 87.50 | 12.50 | 0.00 |
| 3 | 684312 | 418605 | 66852 | 0 | 0 | 0 | 0 | 0 | 0.709 | 86.23 | 13.77 | 0.00 |
| 4 | 626213 | 359901 | 53393 | 0 | 0 | 0 | 0 | 0 | 0.660 | 87.08 | 12.92 | 0.00 |
| 5 | 611651 | 353715 | 50146 | 0 | 0 | 0 | 0 | 0 | 0.660 | 87.58 | 12.42 | 0.00 |
| 7 | 656434 | 395558 | 61785 | 0 | 0 | 0 | 0 | 0 | 0.697 | 86.49 | 13.51 | 0.00 |

IEP2 trägt bei Modus 5 rund 12,4 % der gezählten Befehle bei. Die niedrigere Gesamtzahl der Befehle geht mit weniger Takten einher. IEP3, DCH, DCM, BPC und BPW lieferten hier null. Daraus lassen sich weder Cachetrefferquoten noch die Ursache einzelner Wartezeiten ableiten.

## Harness v6

Zwei isolierte AMMX64-Schleifen bearbeiten jeweils 120 × 20 Pixel. TILE verarbeitet sechs einzelne Kacheln. SPLIT verarbeitet sechs obere Bereiche von 20 × 2 und einen Streifen von 120 × 18. Vereinfachtes Modell mit flacher Welle ohne Clipping und Phasenaufbau. Je drei Läufe nach Warmup, mittlerer Lauf nach CCC, PERF-Summen für 100 Wiederholungen.

| Messung | CCC | IEP1 | IEP2 | IEP3 | DCH | DCM | BPC | BPW | IPC | Anton % | Bruno % | Cesar % |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| TILE | 3904600 | 3033300 | 740700 | 0 | 0 | 0 | 0 | 0 | 0.967 | 80.37 | 19.63 | 0.00 |
| SPLIT | 2876600 | 2628300 | 422700 | 0 | 0 | 0 | 0 | 0 | 1.061 | 86.15 | 13.85 | 0.00 |

SPLIT spart im Modell 26,3 % der Takte. Das betrifft nur den Oberflächenabschnitt. Die Sequenzen stehen in seq-v6/W6-*.i, die Messungen in log-v6/W6-*.run*.log.
