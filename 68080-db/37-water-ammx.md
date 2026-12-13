# Hurrican 1.26 auf Core 12900 mit W2

## Fischszene mit Hybrid-Renderer

Zwei Läufe nach je einem Reboot, je 240 Aufwärmbilder und 480 Messbilder. Acht 60er-Blöcke in der Reihenfolge W1, W2, W2, W1, W1, W2, W2, W1. Im zweiten Lauf war die Reihenfolge umgekehrt. Bei allen 480 Bildpaaren stimmen Kamera (6105, 1026) und Anzahl der Wasseraufrufe überein. Kein erzwungener Dauerstrahl. Messung bei angenommenen 99 MHz. FPS aus dem mittleren Bildintervall. Die Zeit für DrawWater umfasst die Messung der einzelnen Blits. DrawFalls wird separat erfasst. Der einmalige Texturaufbau liegt außerhalb des Messfensters.

| Version | Frames | Aufrufe/Bild | Blit ms | DrawWater ms | DrawFalls ms | DrawFrame ms | FPS |
|---|---:|---:|---:|---:|---:|---:|---:|
| W1 | 480 | 186.977 | 9.1583 | 9.6381 | 0.0794 | 14.5985 | 59.815 |
| W2 | 480 | 186.977 | 7.8696 | 8.3553 | 0.0810 | 13.3282 | 59.815 |

| Bereich je Bild | CCC | IEP1 | IEP2 | IEP3 | DCH | DCM | BPC | BPW | IPC | Anton % | Bruno % | Cesar % |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| W1 DrawWater | 954176 | 647275 | 95884 | 0 | 0 | 0 | 0 | 0 | 0.779 | 87.10 | 12.90 | 0.00 |
| W1 DrawFalls | 7858 | 4850 | 892 | 0 | 0 | 0 | 0 | 0 | 0.731 | 84.47 | 15.53 | 0.00 |
| W2 DrawWater | 827172 | 500444 | 62630 | 0 | 0 | 0 | 0 | 0 | 0.681 | 88.88 | 11.12 | 0.00 |
| W2 DrawFalls | 8019 | 4859 | 888 | 0 | 0 | 0 | 0 | 0 | 0.717 | 84.54 | 15.46 | 0.00 |

W2 spart im Mittel 1,28 ms (13,3 %) bei DrawWater. Das Ziel von 6 ms bleibt offen. Der geringere IPC im Spiel geht mit weniger ausgeführten Befehlen einher. Bei fast gleichem Bildintervall bleibt mehr Zeit für andere Arbeit.

## Implementierung und Test

W2 entpackt bei jeder Aktualisierung der beiden Wassertexturen 2 x 256 x 256 RGB565-Pixel in zwei 32-Bit-Puffer. Speicherbedarf zusätzlich 524416 Bytes inklusive Reserve. Bei Alpha 112 bis 143 nutzt der AMMX-Pfad G16, danach 8, 4 und maskierte Restpixel. Andere Mischstufen bleiben bei W1. Der Hybrid-Strahl bleibt unverändert. Auf dem A6000 wurden alle 1024 Kombinationen aus Breite, Position und Testmuster gegen eine C-Referenz geprüft, einschließlich Schutzbereichen, Clipping und Zeilenversatz. PASS, diff = 0, Hash ed2ce4c9.

## AMMX und RGB565 auf dem A6000

Core 12900, PCR 1088/1. Harness v6 mit Warmup und drei Durchläufen je Variante. Die Tabelle zeigt den Lauf mit dem mittleren PERF-CCC. Pro Durchlauf wurden 100 mal zehn Sequenzen mit je 128 Pixeln gemessen. CCC ist die Summe, die letzte Spalte zeigt Takte je Sequenz. W1 entpackt beide Quellen direkt in der Schleife. G gruppiert die Operationen, P verschachtelt sie. Die Zahl gibt die Pixel pro Schleife an. G und P lesen vorab entpackte Quellen.

| Variante | CCC | IEP1 | IEP2 | IEP3 | DCH | DCM | BPC | BPW | IPC | Anton % | Bruno % | Cesar % | Takte/128 |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| W1 | 1696442 | 259377 | 33700 | 0 | 0 | 0 | 0 | 0 | 0.173 | 88.50 | 11.50 | 0.00 | 1696.442 |
| G4 | 812723 | 197300 | 65700 | 0 | 0 | 0 | 0 | 0 | 0.324 | 75.02 | 24.98 | 0.00 | 812.723 |
| G8 | 733448 | 197300 | 33700 | 0 | 0 | 0 | 0 | 0 | 0.315 | 85.41 | 14.59 | 0.00 | 733.448 |
| G16 | 526394 | 197300 | 17700 | 0 | 0 | 0 | 0 | 0 | 0.408 | 91.77 | 8.23 | 0.00 | 526.394 |
| P8 | 723518 | 197300 | 33700 | 0 | 0 | 0 | 0 | 0 | 0.319 | 85.41 | 14.59 | 0.00 | 723.518 |
| P16 | 547300 | 197300 | 17700 | 0 | 0 | 0 | 0 | 0 | 0.393 | 91.77 | 8.23 | 0.00 | 547.300 |

G16 gewinnt im kleinen, wiederholten Test. Der zweite Decoder arbeitet mit, die dritte Pipeline und die vier Cache- und Sprungzähler melden durchgehend null. Daraus lassen sich weder Cache-Trefferraten noch die Ursache einzelner Wartezyklen ableiten. Im Spiel steigen die Quelldaten pro Pixel von vier auf acht Bytes. Die Messung im kleinen Puffer überschätzt den Gewinn in der Szene.

Die sechs Sequenzen liegen in `seq-v6/W2-*.i`, die 18 Messprotokolle in `log-v6/W2-*.run*.log`.
