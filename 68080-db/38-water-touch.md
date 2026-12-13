# Wasser auf Core 12900 mit TOUCH und versetzten Zeilen

A6000, PCR 1088/1, angenommene 99 MHz. W2 bleibt aktiv. W3a fordert je 16 Pixel mit TOUCH je Quelle Daten bei Offset 64 und 96 an. W3b verwendet ohne TOUCH Zeilenabstände von 1056 und 1088 statt jeweils 1024 Bytes. Beide Varianten bestanden auf Hardware je 1024 C-Referenztests mit diff = 0 und Hash ed2ce4c9.

## Fischszene

Je Test ein Reboot, 240 Bilder zum Aufwärmen und vier Blöcke je 60 Bilder pro Variante im Wechsel W2, Test, Test, W2, zweimal wiederholt. Kamera (6105, 1026), Hybrid ohne erzwungenen Dauerstrahl. Unterschiedliche Aufrufzahlen begrenzen die Aussagekraft, insbesondere beim kleinen Abstand von W3b. Keine der Varianten zeigte einen Vorteil. Die Rohwerte sind Mittel pro Bild für DrawWater.

| Variante | Aufrufe | ms | FPS | CCC | IEP1 | IEP2 | IEP3 | DCH | DCM | BPC | BPW | IPC | Anton % | Bruno % | Cesar % |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| W2a | 195.65 | 8.3041 | 59.815 | 822108 | 501802 | 63154 | 0 | 0 | 0 | 0 | 0 | 0.687 | 88.82 | 11.18 | 0.00 |
| W3a | 178.01 | 8.8971 | 59.816 | 880812 | 570005 | 60855 | 0 | 0 | 0 | 0 | 0 | 0.716 | 90.35 | 9.65 | 0.00 |
| W2b | 195.84 | 8.2534 | 59.815 | 817090 | 501854 | 63055 | 0 | 0 | 0 | 0 | 0 | 0.691 | 88.84 | 11.16 | 0.00 |
| W3b | 178.06 | 8.4453 | 59.815 | 836089 | 500915 | 62582 | 0 | 0 | 0 | 0 | 0 | 0.674 | 88.89 | 11.11 | 0.00 |

## Harness v6

Warmup und drei Messungen je Schleife. Gezeigt ist der mittlere Lauf nach PERF-CCC für 100 mal zehn Sequenzen. W3b verwendet denselben G16-Kern wie W2. Die Änderung der Zeilenschritte ist nur in der Szene erfasst. Die Tabelle enthält nur den gültigen G16-Lauf.

| Kern | CCC | IEP1 | IEP2 | IEP3 | DCH | DCM | BPC | BPW | IPC | Anton % | Bruno % | Cesar % | Takte/128 |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| G16 | 516747 | 197300 | 17700 | 0 | 0 | 0 | 0 | 0 | 0.416 | 91.77 | 8.23 | 0.00 | 516.747 |

### Korrektur des T16-Mikrotests

Beim ersten Versuch wurde D5 als Zeitregister überschrieben. Nach der Umstellung auf D1 und D2 griffen zwei TOUCH-Befehle weiterhin auf A6 (ExecBase) zu. Die zweite Quelle des Harness liegt in A4. Deshalb ist der frühere Vergleich mit G16 ungültig. Der separate Spieltest verwendet A6 als zweite Texturquelle und bleibt davon unberührt.

Die [ursprüngliche Sequenz](tests/archive/W3-T16/W3-T16.i) und ihre drei Logs liegen zur Nachvollziehbarkeit in `tests/archive/W3-T16/`. Die [korrigierte Sequenz](seq-v6/W3-T16.i) wartet auf eine neue Hardwaremessung. Die G16-Protokolle liegen in `log-v6/W3-G16.run*.log`.
