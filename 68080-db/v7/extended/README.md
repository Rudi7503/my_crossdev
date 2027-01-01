# V7 auf der V4 Standalone · erweiterter Vergleich

Core 11350, ApolloOS 9.5, 92 MHz, 01.01.2027. Basis 6b9ad345f.
Für alle 20 neuen Kerne wurde dieselbe Quelldatei in die ursprüngliche v5
und v7 mit einer Wiederholung eingebettet. Die Auswahl umfasst nicht nur
Rechenkerne, sondern auch Speicherzugriffe, Fortschaltung, Scheduling und
Abhängigkeiten. V5 bleibt die historische Kontrolle. Ihre bekannte A0-
und IEP-Problematik betrifft auch diese Messung. Die 20 Kerne schreiben
nicht über A0. Die längste v5-Schreibstrecke ist 3200 Byte in scratch_b
bei MEM-906, unterhalb der 4096 Byte. V5 schaltet Zeiger zwischen Fenstern
weiter, v7 setzt sie zurück. Damit unterscheiden sich Cache- und Registerzustand.

## Ergebnis und Empfehlung

Alle 20 neuen Paare liefern jeweils denselben gepoolten Rohmedian.
V7 trifft die erwartete IEP-Summe in 80 von 80 Läufen, v5 in 0 von 80.
Einzelwerte mit mehr als 5 Prozent Abstand vom jeweiligen Median treten
bei v5 in 72 von 8000 Fenstern auf, bei v7 in keinem. Alle 20.480
Fixture-Vergleiche mit C bestanden. Die Nullwerte für DCH, DCM, BPC
und BPW erlauben keine Bestimmung von Trefferquoten oder Bus-Stalls.
Die Fälle mit IEP2 zeigen Parallelität im Messrahmen. Eine Aussage
über ganze Programme ist daraus nicht ableitbar.

Für diese kurzen Fälle v7 mit einer Kopie als zusätzlichen Messpfad
nutzen. V5 als Pflichtmessung beibehalten, bis die Migration genehmigt
und die restlichen Sequenzen geprüft sind. Von 311 Dateien sind 20 neu
und drei früher abgedeckt. 168 erfordern eine manuelle Prüfung und
120 weitere geeignete Testdaten und Referenzen. Bei zeitkritischen
Langläufern bleiben wiederholte Serien mit ausgewiesener Streuung nötig.

## Nachweise

- [Alle 311 Quelldateien](inventory.csv) mit SHA-256 über LF-Text und statischen Merkmalen
- [Alle Messpaare und Zähler](comparison.csv) mit Minima, Medianen, Maxima, IPC und Pipe-Anteilen
- [20 C-Vergleiche](results/reference.json) mit je 1024 Fällen
- [Buildmanifest](results/manifest.json) und [192 Rohprotokolle](results/)
- [Ursprünglicher v7-Versuch](../README.md)

Die C-Referenz prüft D0–D4, Endzeiger A0–A2 und drei vollständige
64-Byte-Bereiche einschließlich unberührter Bytes für je eine Kernkopie.
Sie prüft weder Flags noch alle Zwischenregister oder eine Gesamtanwendung.
Die separate MPEG-Referenz stammt aus dem [vorigen Lauf](../results/reference.json)
mit demselben DCT-011 und zehn Wiederholungen. GCC 6.5 mit 68020-Projektflags,
vasm 2.0f mit -m68080. Vor den Messungen wurden Binärdateien nach dem Upload
zurückgelesen. UART COM3 und RAM-Logs stimmten nach Zeilenendenabgleich überein.

X5 und X7 liefen je viermal pro Kern mit wechselnder Reihenfolge.
Ein Lauf enthält 100 Warmups und 100 Messfenster unter Forbid() sowie einen
separaten PERF-Pass. Rohmediane ohne Abzug der Einzelbaseline verwenden.
IPC ist die IEP-Summe geteilt durch rohe CCC, die Pipe-Anteile sind Prozent
dieser IEP-Summe. iep_mismatch_runs prüft bei geradlinigen Kernen die
gezählte gegen die erwartete Befehlszahl. outside5 markiert Abstände über
5 Prozent vom gepoolten Median. Beides sind Diagnosekriterien.

## MPEG-Gegenprobe

XO-DCT und XM-DCT messen DCT-011 mit zehn entrollten Kopien, je 16 Läufe
in abwechselnder Reihenfolge. In beiden Listings liegt am Offset 0xDC
und 0x1DF2 jeweils ein vier Byte langer Abschnitt. XO enthält dort je zwei
NOPs, XM ruft Exec Disable und Enable außerhalb der CCC-Zeitstempel auf.
Damit bleiben Adressen und Kopien gleich. XM sperrt Interrupts nur je
Fenster, auch beim Aufwärmen. Der separate PERF-Pass ist unverändert.

| Variante | Fenster | Exakt 1261 | Über 5000 | Maximum | Laufmediane |
|---|---:|---:|---:|---:|---:|
| XO offen | 1600 | 1584 | 6 | 19490 | 1261 |
| XM gesperrt | 1600 | 1283 | 0 | 3757 | 1261–1349,5 |

Die Schwelle von 5000 Takten beschreibt die großen Spitzen im beobachteten
Datensatz. Interrupts kommen als Mitursache in Betracht. In den letzten
drei XM-Läufen stieg auch der Median. Die Exec-Aufrufe und die veränderte
zeitliche Verteilung ausstehender Interrupts können den Systemzustand
beeinflussen. Eine dauerhafte Sperre lässt sich damit nicht begründen.
Keine Ausreißer wurden entfernt. Für eine Trennung von Cache-, Speicher-
und Interrupt-Effekten fehlen unabhängige Messdaten.

## Einordnung des Bestands

Die Statuswerte sind disjunkt und beziehen sich auf Dateien, nicht auf
unterschiedliche Algorithmen. paired bezeichnet die 20 neuen Testfälle,
prior drei früher geprüfte Dateien. Bei manual erfordern Zielprofil,
reservierte Register, ISA, Sprünge, Indexzugriffe oder FPU eine Einzelprüfung.
fixture bezeichnet die übrigen ungetesteten Kandidaten. Für sie fehlen
mindestens geprüfte Eingangsdaten, Speichergrenzen und C-Referenzen.
Die Flags stammen aus einer Textanalyse ohne Kommentare. Sie ersetzen
weder eine Datenflussanalyse noch die Listingprüfung. A0 allein belegt
keinen Defekt. Vor Verwendung alter PERF-Daten die betroffenen Pfade
neu messen. Keine automatische Hardwarefreigabe durch den Scanner.

## Reproduktion

Vom Repository-Stamm mit Python 3, für den Build in WSL:

```sh
python3 -X utf8 -B 68080-db/v7/extended/matrix.py /tmp/v7-ext Compilers/vasm-2.0f/bin/vasmm68k_mot Compilers/GCC-6.50-Latest/bin/m68k-amigaos-gcc
python3 -X utf8 -B 68080-db/v7/extended/review.py
python3 -X utf8 -B -m unittest discover -s 68080-db/tests -p test_harness_extended.py
```

Der Build erzeugt Programme und Listings ohne Upload. review.py prüft
die aufgezeichneten Ergebnisse und erzeugt die CSV-Dateien erneut.
Bei geänderten Kernen stoppt der Build, bis die Quellen geprüft wurden.
