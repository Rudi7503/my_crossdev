# Hurrican 1.26 · Wasser mit AMMX64 auf Core 12900

## Messung am Fisch

Der A6000 lief mit Core 12900, PCR 1088/1. Zeiten aus dem CCC bei angenommenen 99 MHz. Vier Läufe mit jeweils einem Neustart, je 240 Aufwärmbilder und acht Blöcke von je 60 Messbildern. Reihenfolge W2, W5, W5, W2 zweimal und im Gegenlauf umgekehrt. Je Paar 480 Bilder pro Variante. Kamera (6105, 1026), Temple mit Alpha 136, Hybrid ohne erzwungenen Dauerstrahl. Alle Messbilder wurden auf den aktiven Pfad geprüft. Die Gegner bewegen sich. Die Aufrufzahlen können leicht variieren.

| Vergleich | Pfad | Wasser ms | Blits ms | DrawFrame ms | FPS | Blits/Bild | Wasser p95 ms |
|---|---|---:|---:|---:|---:|---:|---:|
| a | W2 | 8.3598 | 7.8779 | 13.3352 | 59.816 | 187.01 | 8.7842 |
| a | W5a | 6.4059 | 5.8590 | 11.3229 | 59.815 | 186.94 | 6.7960 |
| b | W2 | 8.3587 | 7.8706 | 13.1629 | 59.814 | 186.89 | 8.7673 |
| b | W5b | 6.3924 | 5.9128 | 11.1562 | 59.817 | 186.93 | 6.5230 |

W5a spart 1.954 ms (23.37 %) bei DrawWater. W5b spart 1.966 ms (23.52 %) bei DrawWater.
Die Messung erfasst DrawWater samt Blit-Messung, Phasenauswahl und laufender Vormischung. DrawFalls läuft separat. Der Aufbau beim ersten WTile-Aufruf liegt in der Aufwärmphase. Die Blitzeit allein unterschreitet 6 ms. Die gesamte Wasserzeit bleibt darüber.

## Verfahren und Grenzen

Die relative Verschiebung der beiden 128×128-Texturen ist (-4t,+t) modulo 128. W5 berechnet je Kanal T = Q0 + 2·Q1 und mischt T mit dem aktuellen Hintergrund über PAVGB. Der aufgerundete Mittelwert ist exakt, da ganzzahliges Q1 vor dem Teilen verdoppelt wird. Die Vormischung bleibt in 32-Bit-Pixeln. Erst das Endergebnis wird mit PACK3216 auf RGB565 reduziert. Die innere Schleife für 16 Pixel reduziert den nominalen Datenverkehr von 192 auf 128 Byte ohne Berücksichtigung der Vorbereitung.

Die Prüfung bei der Texturinitialisierung begrenzt die Komponenten in RGB565 für Q0 auf (15,31,15) und Q1 auf (7,15,7). So ist ein Überlauf ausgeschlossen. Die Bedingung ist bewusst konservativ. Höhere Werte führen zum bisherigen Pfad. Nur Alpha 112 bis 143 nutzt die Vormischung. WaterRun trennt die Streifen bereits an den Kachelgrenzen der ersten Schicht. Der neue Blitter setzt diese Aufteilung voraus.

W5a hält eine 64-KiB-Kachel und aktualisiert sie beim Wechsel der ganzzahligen Phase. W5b berechnet alle 128 Kacheln beim Aufbau und reserviert 8 MiB. Beide reservieren zusätzlich 64 Bytes als Lesereserve am Ende und behalten die bisherigen W2-Puffer. Der erste Aufbau einschließlich W2-Expansion dauerte im isolierten Temple-Test etwa 2,48 ms bzw. 55,18 ms. Das sind Einzelmessungen des Initialisierers, keine Ladezeiten des gesamten Spiels.

### Hardwarezähler je DrawWater

| Pfad | CCC | IEP1 | IEP2 | IEP3 | DCH | DCM | BPC | BPW | IPC | Anton % | Bruno % | Cesar % |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| a W2 | 827625 | 500612 | 62576 | 0 | 0 | 0 | 0 | 0 | 0.680 | 88.89 | 11.11 | 0.00 |
| a W5a | 634180 | 371315 | 55575 | 0 | 0 | 0 | 0 | 0 | 0.673 | 86.98 | 13.02 | 0.00 |
| b W2 | 827508 | 500642 | 62621 | 0 | 0 | 0 | 0 | 0 | 0.681 | 88.88 | 11.12 | 0.00 |
| b W5b | 632851 | 365338 | 55255 | 0 | 0 | 0 | 0 | 0 | 0.665 | 86.86 | 13.14 | 0.00 |

## C-Referenz und Harness v6

Beide Varianten bestanden je 7168 Fälle gegen die skalare RGB565-Referenz, diff = 0, PASS, Hash 0a98ae97. Darin enthalten sind alle 128 Phasen der beiden Temple-Texturen mit insgesamt 2097152 Pixeln auf wechselnden Testhintergründen, außerdem Clipping, Restpixel, Schutzbereiche und helle Testmuster mit Rückfall. Zusätzlich wurde der Rückgabewert sowie das Bild für alle 256 Alphawerte mit dem bisherigen Pfad verglichen. Kein pixelweiser Vergleich vollständiger Spielbilder.

Je Kern drei Läufe mit Warmup. Tabelle für die Messung mit mittlerem PERF-CCC, Summen für 100 mal zehn Sequenzen, Takte pro 128 Pixel. BASE ist die W2-Zeile, DRAW zeichnet die vorberechnete W5-Zeile, MIX erstellt eine Zeile der Phasenkachel. MIX fällt pro vorberechneter Kachel 128-mal an.

| Kern | CCC | IEP1 | IEP2 | IEP3 | DCH | DCM | BPC | BPW | IPC | Anton % | Bruno % | Cesar % | Takte/128 |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| BASE | 538735 | 197300 | 17700 | 0 | 0 | 0 | 0 | 0 | 0.399 | 91.77 | 8.23 | 0.00 | 538.735 |
| DRAW | 142600 | 133300 | 16600 | 0 | 0 | 0 | 0 | 0 | 1.051 | 88.93 | 11.07 | 0.00 | 142.600 |
| MIX | 270607 | 261300 | 17700 | 0 | 0 | 0 | 0 | 0 | 1.031 | 93.66 | 6.34 | 0.00 | 270.607 |

Im Harness verarbeitet DRAW 128 Pixel in 142,6 Takten und nutzt die zweite Pipeline anteilig stärker als BASE. Im Spiel fallen zusätzliche Arbeit für Adressierung, Ränder und wechselnde Speicherbereiche an. Der isolierte Test überschätzt deshalb den Gewinn. Die Nullwerte von IEP3 und den Cache- und Sprungzählern erlauben keine Aussage über Cachetreffer oder einzelne Wartezeiten.

Die drei Sequenzen liegen in seq-v6/W5-*.i und die neun Rohprotokolle in log-v6/W5-*.run*.log.
