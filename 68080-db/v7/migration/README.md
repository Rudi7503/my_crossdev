# V7-Freigabe und Migration

[Core 11350 · BFLYW und 154 Vektortests](VECTORS.md)

[Core 11350 · weitere 18 C-Prüfungen und 72 Messläufe](scalar18.md)

[Core 11350 · 46 C-Gegenproben und 188 v7-Messläufe](11350-20270102.md)

[Core-Wechsel, v7-Katalog und getrennte Hardwarefreigaben](CORE-CHANGE.md)

**Geltungsbereich** · V4 Standalone, Core 11350, ApolloOS 9.5, 92 MHz,
eine Kopie je Fenster. V5 bleibt der historische Vergleich. V6, zehnfach
entrollte Fenster, andere Cores und neue oder geänderte Kerne erhalten
keine automatische Freigabe. Die [freigegebenen Stände](../release.json)
sind über Quell- und Binärprüfsummen gebunden. Die Liste enthält zusätzlich [202 einzeln geprüfte Fälle](reviewed.json). Die ursprüngliche Gruppe umfasst 20 Fälle
aus dem [erweiterten Vergleich](../extended/README.md) und FFT-901,
FFT-902 sowie DCT-011 aus dem [ersten Versuch](../README.md).
Freigegeben ist die Messmethode für diese Mikrotests. Eine Optimierung
in einem Programm braucht weiterhin eine eigene C-Gegenprobe.

## Prüfung und Build

Vom Repository-Stamm aus, für die Builds in WSL:

```sh
python3 -B -X utf8 68080-db/v7/release.py --id DCT-011
python3 -B -X utf8 68080-db/v7/migration/build_released.py /tmp/v7-release Compilers/vasm-2.0f/bin/vasmm68k_mot
python3 -B -X utf8 68080-db/v7/migration/screen.py Compilers/vasm-2.0f/bin/vasmm68k_mot
python3 -B -X utf8 68080-db/v7/migration/compile_cases.py /tmp/v7-candidates Compilers
```

Der Freigabecheck vergleicht Quellstände, generierten ASM, C-Ergebnisse,
Ziel, Rohmediane und Zählerprüfung. Abweichende Profile mit `--board`,
`--core`, `--os`, `--copies` werden abgewiesen. Das ist keine automatische
Identifikation eines angeschlossenen Rechners. build_released.py gibt
erst nach erfolgreichem Binärvergleich das jeweilige Programm samt Listing
aus. Mit vasm 2.0f waren alle 225 Builds bytegleich zu den gemessenen
Programmen. Vor dem Einsatz tatsächliches Gerät und Listing prüfen.
Für neue Läufe die Tags aus der Liste beibehalten, Logs getrennt in
`measurements/v7-files` sichern und auf freie Laufnummern achten.
Für die KB stehen `kb_sequence` und `kb_measurements` mit `harness="v7"`
bereit. Beispiele und Einschränkungen stehen in [MCP.md](../../MCP.md).

## Ergebnisse der ursprünglichen Offline-Prüfung (vor Einzelprüfung)

[screen.csv](screen.csv) enthält den Pfad, die bisherige Gruppe, die neue
Einordnung, den Assemblerstatus, die Anzahl nichtleerer Codezeilen,
Adressregister, mögliche Schreibziele, Postinkremente **in Vorkommen**
und die SHA-256 des Quelltexts mit LF. Alle 311 Dateien wurden einzeln
im v7-Fenster mit einer Kopie assembliert. Makroeinrückung bleibt erhalten.
Keine dieser Wegwerfdateien wird hochgeladen. Die Textanalyse kann
Makroexpansion, Schleifenzahl, bedingte Pfade oder den tatsächlichen
Speicherbedarf nicht beweisen.

| Stand | Dateien | Konsequenz |
|---|---:|---|
| v7-x1 | 23 | Quellgebundene Freigabe |
| reference | 109 | C-Referenz und begrenzte Eingaben prüfen |
| review | 179 | Erst ISA, Register, Kontrollfluss oder Ziel prüfen |

Elf der bisherigen 120 Referenzkandidaten benötigen zusätzliche Kontrolle.
HUR-001/015/020/040/063 enthalten Divisionen, HUR-075/076/081/082 Makros,
MAT-001 FPU-Operationen und REG-002 ein Bankregister. Bei den 168 zuvor
manuell eingestuften Fällen bleibt die Einzelprüfung erforderlich.
Bei HUR-034/083/084/090/092/098/100 und MAT-FPU0/MAT-GCC betrifft der
Registerhinweis Stackzugriffe. Bei HUR-106 bis HUR-111 werden auch
reservierte Register im Kern verwendet. Für jeden Pfad müssen Sicherung,
Wiederherstellung, Schleifengrenzen und Adressen im Listing geprüft werden.
Alle 32 Dateien aus seq-v6 bleiben bis zur gesonderten Core-Prüfung isoliert.

## Nächster Referenzblock

[36 gebundene Quellen](batch.json) aus beiden Altgruppen (32 + 4)
sind im [C-Prüfer](cases.c) mit [ASM-Rahmen](candidate.s) vorbereitet.
Pro Fall sind 1024 deterministische Eingaben vorgesehen. Der Vergleich
umfasst D0–D4, Endzeiger A0–A2, drei 128-Byte-Bereiche und die Tabelle
mit 1024 Bytes. Flags und temporäre E-Register sind nicht Teil des Vergleichs.
FFT-005 begrenzt beide Indizes auf 0–31. MEM-907 und MEM-908 dürfen
maximal die Wörter an Offset 126 und 1022 lesen. Bei HUR-006 springen
beide bedingten Sprünge über genau ein MOVEQ. HUR-040 und HUR-063
verwenden feste positive Divisoren. Das Programm führt keine Zeitmessung
durch. Der Build allein ist kein PASS. Keine Erweiterung der Freigabeliste
ohne bitgenaues Ergebnis, Hardwaremessung und Prüfung.

Die Werkzeuge schalten kein Gerät ein. Die V4 nur für aktive Hardware-
blöcke nutzen, danach unmittelbar [abschalten](../../V4-OPERATIONS.md#abschalten).
