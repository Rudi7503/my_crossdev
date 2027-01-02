# BFLYW und Vektorvergleich auf der V4 Standalone

02.01.2027 · ApolloOS 9.5 · Core 11350 · PCR 0x04400101 · 92 MHz · User-Modus

[107 Messreihen](vec7-results.md) · [47 weitere Messreihen](more-results.md) · [Freigaben](../release.json)

## BFLYW

Die [vier Registerformen](../../knowledge/ammx/bp-amx-011-v5.md) sind bei
gesetztem Apollo-Bit und ABI-konformer Übergabe auf diesem Profil zugelassen.
Der [Grenzwerttest](../../tests/butterfly/exception/range-result.txt) verglich
4.259.840 Wortpaare mit C und PADDW/PSUBW. Die frühere Privilege Violation
0x80000008 ist nicht abschließend erklärt. Vor jedem Einsatz Opcode und
Initialisierung im Listing prüfen. Kein Übertrag auf andere Registerformen,
Speicheroperanden oder die A6000.

| Kern | Register | Opcode | C-Eingaben | Rohzyklen je Fenster | IPC |
|---|---|---|---:|---:|---:|
| FFT-003 | e5,e6,e12:e13 | FE4DE41D | 1024 | 17 | 0,941 |
| FFT-004 | e3,e2,e12:e13 | FE4BA41D | 1024 | 15 | 1,000 |
| FFT-006 | e5,e0,e12:e13 | FE4D841D | 1024 | 14 | 0,929 |

Die Werte gelten für die vollständigen Sequenzen. Sämtliche 400 Rohwerte
pro FFT-Sequenz waren identisch. Nur FFT-004 nutzte Bruno (6,25 %).
Die vierte Form e1,e0,e2:e3 (FE098A1D) ist separat funktional geprüft.
FFT-903 bleibt ein historischer Einzeltest außerhalb der automatischen Serie.
Der C-Vergleich umfasst Zustand und Ausgabe einer Kernkopie. Eine komplette
FFT oder eine isolierte BFLYW-Latenz ist damit nicht vermessen.

## Methode und Grenzen

Die Prüfer [vector.py](vector.py) und [more.py](more.py) erzeugen aus den
Sequenzen skalare C-Modelle der Instruktionen. Mit [vector.c](vector.c)
und [more.c](more.c) vergleichen sie 1024 Eingabeframes pro ID einschließlich
D0–D4, A0–A4, E0–E23 und fünf 256-Byte-Bereichen. A5 hält den Rahmen.
D2–D7 und A2–A6 werden symmetrisch gesichert. Flags sind nicht abgedeckt.
Die Modelle prüfen die Befehlssemantik. Sie teilen die Reihenfolge mit dem
ASM und erkennen daher keinen algorithmischen Fehler dieser Reihenfolge.

Drei Fälle der ersten Serie mit frei belegten Maskenbytes sind im
[ersten C-Protokoll](../../measurements/v7-files/11350-20270102-vec7/RefVector7.txt)
als FAIL erhalten. Im zweiten Block scheiterten zunächst 24 Modelle.
Bei unverändertem ASM-Objekt bestanden schließlich [alle 47](../../measurements/v7-files/11350-20270102-more/RefVector7.txt).
STOREILM schreibt bei gelöschtem Bit 0 im jeweiligen Maskenbyte.
BLT-006 prüft alle 256 Werte mit Quelle FF und Ziel 00. PMUL88 rechnet
mit Vorzeichen. UNPACK1632 repliziert obere Farbbits in die niedrigen Bits.
Für 23 bereits bestandene Fälle stammen die Zeitmessungen aus der ersten
Prüfung des zweiten Blocks. Die 24 weiteren wurden nach der Korrektur gemessen.

[vector_time.py](vector_time.py) initialisiert alle Puffer und E-Register
vor dem Fenster. 100 Warmups und 100 Messungen unter Forbid(), vier Läufe
je ID und separater PERF-Pass. COM3 und Dateilog stimmten nach Normalisierung
der Zeilenenden überein. Für BLT-019 ist wegen BASELINE 1 statt 5 eine
[frühere Serie](../../measurements/v7-files/11350-20270102-more/initial/)
separat erhalten. Die Tabellen zeigen Rohtakte ohne Baseline-Abzug, aggregierte
CCC und IEP, IPC als IEP-Summe / CCC und Pipe-Anteile an der IEP-Summe.
DCH, DCM, BPC und BPW blieben null. Daraus lassen sich weder Trefferquoten
noch Ursachen für Bus- oder Pipeline-Stalls ableiten. Die Initialisierung
beeinflusst den Cachezustand. Die Messung belegt keine Anwendungsleistung.
