# MOVE8, MOVE16 und MOVE32 auf dem A6000

Core 12900, PCR 1088/1, VASM 2.0f. Grundlage sind die INT-Zeilen 101 bis 103 aus decoder_cpu.ods. Die Bezeichnung MOVE32 bezeichnet hier die dortige Codierung. Die gemessene Breite ist davon getrennt.

## Transferbreite

Je Form 1024 Kombinationen von Quell- und Zieladresse modulo 32. Die Tabelle zeigt die Anzahl der übertragenen Bytes und beide gemessenen Adressänderungen. Die Registerform benutzt den Selektor 8. Alle Werte blieben über sämtliche Kombinationen gleich.

| ODS | Kopie (A0)+ nach (A1)+ | Laden / Schreiben über Selektor 8 | Bytes | A0 / A1 |
|---|---|---|---:|---|
| MOVE8 | 0ED8 4419 | 0ED8 4440 / 0EC0 4519 | 8 | +8 / +8 |
| MOVE16 | 0ED8 5419 | 0ED8 5440 / 0EC0 5519 | 16 | +16 / +16 |
| MOVE32 | 0ED8 6419 | 0ED8 6440 / 0EC0 6519 | 16 | +16 / +16 |

Die 32-Byte-Erwartung scheiterte bei MOVE32 in beiden Formen in sämtlichen Fällen. Der nachfolgende Blocktest verwendet deshalb die beobachtete Breite von 16 Bytes. Eine Schleife mit 32 Bytes pro Schritt würde bei diesen Befehlen nur die halbe Datenmenge übertragen.

## Selektoren und AMMX

Index = 8 mal Erweiterungsfeld plus dreibittige Registernummer. Kreuztest mit 128 Zugriffsformen in vier Gruppen von je 32 Einträgen (MOVE8, MOVE16, MOVE32, klassische LOAD/STORE mit D0 bis D7 und E0 bis E23). Erst Muster A über i laden, dann B über j, anschließend über i lesen. Vier Muster je geordnetem Paar, 65536 Tests. Keine instabilen Ergebnisse oder verletzten Schutzbereiche.

- Jede MOVE-Gruppe hat 32 voneinander unabhängige Nummern. MOVE16 und MOVE32 überschreiben sich bei gleicher Nummer vollständig. In beiden Richtungen blieben die klassischen AMMX-Zugriffe von den MOVE-Zugriffen getrennt. Das beschreibt sichtbares Verhalten. Es beweist weder eine bestimmte physische Registerorganisation noch den Erhalt bei Taskwechseln.
- MOVE16 laden und MOVE8 derselben Nummer schreiben liefert die letzten acht Bytes. In der Gegenrichtung folgt aus MOVE8 kein garantierter Erhalt der übrigen acht Bytes. Bei der ausgerichteten Folge 40 bis 4F hex erschien nach MOVE8-Laden und MOVE16-Schreiben die Folge 48 bis 4F, gefolgt von 40 bis 47. Die ungenutzten Bytes hängen von der Ausrichtung ab.
- Die Protokolle enthalten die komplette Matrix. Punkt bedeutet A erhalten, X vollständiges B und h die ersten acht Ausgabebytes entsprechen B[8..15]. Die getrennten Einzeltests heben die früher beobachteten Probleme bei gemischten Schreibfolgen nicht auf.

## Harness v6

M kopiert 4096 fortlaufende Bytes, R wiederholt ein Muster aus einem Selektor bis 4096 Zielbytes. Achtergruppen mit DBRA, Warmup, je drei Läufe mit je 100 mal zehn Sequenzen. Tabelle für die mittlere PERF-CCC-Messung, MB/s bei angenommenen 99 MHz im wiederverwendeten Testpuffer. Die Zahlen sind keine Messung der externen RAM-Bandbreite.

| Kern | CCC | IEP1 | IEP2 | IEP3 | DCH | DCM | BPC | BPW | IPC | Anton % | Bruno % | Cesar % | Takte/4 KiB | MB/s |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| M8 | 1102604 | 579300 | 600 | 0 | 0 | 0 | 0 | 0 | 0.526 | 99.90 | 0.10 | 0.00 | 1102.604 | 367.8 |
| M16 | 560920 | 291300 | 600 | 0 | 0 | 0 | 0 | 0 | 0.520 | 99.79 | 0.21 | 0.00 | 560.920 | 722.9 |
| M32 | 560887 | 291300 | 600 | 0 | 0 | 0 | 0 | 0 | 0.520 | 99.79 | 0.21 | 0.00 | 560.887 | 723.0 |
| R8 | 531186 | 518300 | 64600 | 0 | 0 | 0 | 0 | 0 | 1.097 | 88.92 | 11.08 | 0.00 | 531.186 | 763.4 |
| R16 | 344781 | 262184 | 32600 | 0 | 0 | 0 | 0 | 0 | 0.855 | 88.94 | 11.06 | 0.00 | 344.781 | 1176.1 |
| R32 | 327631 | 262272 | 32600 | 0 | 0 | 0 | 0 | 0 | 0.900 | 88.94 | 11.06 | 0.00 | 327.631 | 1237.7 |

Alle sechs Schleifen bestanden jeweils 1024 Vergleiche mit der C-Referenz für die beobachteten Breiten (diff = 0, PASS). Der Zusatztest lud alle 32 Selektoren vor dem ersten Schreiben und las 256 Bytes mit MOVE8 sowie je 512 Bytes mit MOVE16 und MOVE32 korrekt zurück. Je 1024 Durchläufe, alle Schutzbereiche intakt.

M16 und M32 sind praktisch gleichauf. R32 hatte in drei Läufen einen kleineren Median als R16, ohne mehr Bytes je Befehl zu übertragen. Die Registerfüllungen nutzen die zweite Pipeline anteilig stärker als die direkten Kopien. IEP3 und die Cache- und Sprungzähler lieferten null. Aussagen über die Ursache einzelner Wartezeiten sind damit nicht möglich.

Die Sequenzen stehen unter seq-v6/MF-*.i und die Messprotokolle unter log-v6/MF-*.run*.log.
