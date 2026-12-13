# W4 auf dem A6000 mit Core 12900

## Wiederverwendung von RGB565-Texturen

Die zwei Schichten wiederholen sich horizontal alle 128 Pixel. Für zwei bis fünf vollständige, sichtbare Perioden mit u0 = 0 lädt W4 je acht Texel beider Schichten aus den gekachelten RGB565-Daten. Vier UNPACK1632 verteilen sie auf E0 bis E7. Der Hintergrund jedes Zielblocks bleibt individuell. Bei 16 Bit pro Ausgabepixel entsprechen 128 Pixel genau 256 Bytes Abstand. Die beiden Schichten dürfen verschiedene Startkoordinaten haben. Bei Alpha 112 bis 143 nutzt der Code PAVGB und PADDUSB mit je acht Bytes pro Befehl. Die übrigen Fälle laufen über die bisherige Routine. Kein TOUCH.

Im Idealfall mit fünf vollständigen Perioden liest die innere Schleife für 640 Pixel aus den beiden Texturen 512 statt 5120 Bytes bei W2. Zielzugriffe und tatsächlicher Busverkehr sind in dieser Rechnung nicht enthalten. W4 behält die W2-Puffer für Reststücke. REUSE verarbeitet die Hintergründe einzeln, PAIR verschachtelt jeweils zwei. Beide Tests ergaben gegen die C-Referenz je 2048 Fälle mit diff = 0 (PASS, Hash c87aff90). Geprüft wurden die Mischkerne mit Rand- und Schutzbereichen, kein vollständiger Bildvergleich des Spiels.

## Fischszene

Pro Lauf Reboot, 240 Bilder zum Aufwärmen, acht Blöcke mit je 60 Messbildern. Reihenfolge W2, W4, W4, W2 zweimal, im Kontrolllauf vertauscht. Je 240 Bilder pro Variante und Lauf. Kamera (6105, 1026), Hybrid ohne erzwungenen Strahl. Zeiten aus CCC bei angenommenen 99 MHz. Aufrufe zählen alle Wasserblits, darunter breite Blits, die mehrere bisherige Aufrufe zusammenfassen. Die Zähler beziehen sich auf DrawWater und sind Mittelwerte pro Bild.

| Lauf | Blits | ms | FPS | CCC | IEP1 | IEP2 | IEP3 | DCH | DCM | BPC | BPW | IPC | Anton % | Bruno % | Cesar % |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| A W2 | 195.85 | 8.4361 | 59.813 | 835178 | 502294 | 63230 | 0 | 0 | 0 | 0 | 0 | 0.677 | 88.82 | 11.18 | 0.00 |
| A REUSE | 108.56 | 8.5147 | 59.817 | 842955 | 510146 | 34538 | 0 | 0 | 0 | 0 | 0 | 0.646 | 93.66 | 6.34 | 0.00 |
| B W2 | 178.01 | 8.6085 | 59.812 | 852246 | 500024 | 62430 | 0 | 0 | 0 | 0 | 0 | 0.660 | 88.90 | 11.10 | 0.00 |
| B REUSE | 127.26 | 8.5899 | 59.818 | 850404 | 512585 | 35342 | 0 | 0 | 0 | 0 | 0 | 0.644 | 93.55 | 6.45 | 0.00 |
| C W2 | 195.85 | 8.2959 | 59.814 | 821294 | 502260 | 63143 | 0 | 0 | 0 | 0 | 0 | 0.688 | 88.83 | 11.17 | 0.00 |
| C PAIR | 108.56 | 8.5063 | 59.816 | 842119 | 510210 | 34473 | 0 | 0 | 0 | 0 | 0 | 0.647 | 93.67 | 6.33 | 0.00 |

A und B ergeben zusammen für W2 8.5223 ms und für REUSE 8.5523 ms. Lauf C ergab 23.18 breite Aufrufe pro Bild bei PAIR. Die Gegenmessung betrifft nur REUSE. B und C erfassen die Zahl breiter Aufrufe mit einem zusätzlichen Zähler.

## Harness v6

Warmup und drei Läufe pro Kern. Tabelle nach mittlerem PERF-CCC aus drei Läufen, je 100 mal zehn Sequenzen für 640 Pixel. BASE liest 640 Pixel pro expandierter Quelle linear aus dem Testpuffer. REUSE und PAIR lesen je 128 RGB565-Pixel und schreiben in fünf Zielbereiche. Dies ist ein isolierter Test ohne Clipping, indirekte Verteilung auf Blockzahlen oder echte Spielszenen.

| Kern | CCC | IEP1 | IEP2 | IEP3 | DCH | DCM | BPC | BPW | IPC | Anton % | Bruno % | Cesar % | Takte/640 |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| BASE | 2386201 | 1005500 | 41700 | 0 | 0 | 0 | 0 | 0 | 0.439 | 96.02 | 3.98 | 0.00 | 2386.201 |
| REUSE | 2215272 | 1059500 | 17700 | 0 | 0 | 0 | 0 | 0 | 0.486 | 98.36 | 1.64 | 0.00 | 2215.272 |
| PAIR | 2318104 | 1059500 | 17700 | 0 | 0 | 0 | 0 | 0 | 0.465 | 98.36 | 1.64 | 0.00 | 2318.104 |

Im Harness gewinnt REUSE. Im Spiel sinkt der Anteil der zweiten Pipeline von rund 11 auf 6 Prozent. Cache- und Sprungzähler sowie IEP3 melden null. Ein bestimmter Grund für die Wartezeiten lässt sich daraus nicht ableiten. Die Messsequenzen liegen in seq-v6/W4-*.i und die Rohprotokolle in log-v6/W4-*.run*.log.
