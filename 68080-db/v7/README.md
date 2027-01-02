# Harness v7 · Vergleich auf der V4 Standalone

**Aktuell:** [V7 ×1 für einzeln geprüfte Sequenzen, V5 als historischer Vergleich](migration/README.md)

[Erweiterter Vergleich von 20 Kernen, Inventar und MPEG-Gegenprobe](extended/README.md)

Stand 01.01.2027, ApolloOS 9.5, 92 MHz, Core 11350, PCR 1088/1.
Historischer Versuchsstand vor der Teilfreigabe. Für neue
Diagnosen zuerst v7 mit einer Wiederholung parallel zur v5 betrachten.
Keine pauschale Migration alter Messwerte oder Übertragung auf die A6000.

## Was die Hardware zeigt

Rohtakte pro Fenster, Spanne der Laufmediane. 5C und 6C sind Varianten
mit korrigiertem A0 und angeglichenen PERF-Pfaden. Die ursprünglichen
[24 Kontrollläufe](../tests/harness-comparison/README.md) stammen vom selben
Ziel aus dem vorherigen Vergleich. Die neuen 68 Läufe umfassen je vier
Messungen pro Konfiguration und vier zusätzliche Nachmessungen bei DCT ×10.
Die Reihenfolge des Manifests wurde in jedem zweiten Durchgang umgekehrt.
Die alten Kontrollen wurden nicht neu randomisiert.

| Kern | v5 ×1 | 5C ×1 | v6 ×10 | 6C ×10 | v7 ×1 | v7 ×10 |
|---|---:|---:|---:|---:|---:|---:|
| FFT-901 | 3 | 3 | 36 | 36 | 3 | 21 |
| FFT-902 | 4 | 4 | 46 | 46 | 4 | 31 |
| DCT-011 | 127 | 127 | 1899,5–2950,5 | 2201,5–2934,5 | 127 | 1261 |
| LAT, vier abhängige PADDW | – | – | – | – | 5 | 41 |
| THR, vier unabhängige PADDW | – | – | – | – | 5 | 41 |

Bei v7 kostet eine zusätzliche entrollte Kopie nach der Schätzung
(Median ×10 minus Median ×1) / 9 jeweils 2, 3, 126, 4 und 4 Takte.
Das ergibt bei beiden PADDW-Proben im Mittel einen Takt pro zusätzlicher
Addition. Die Verteilung auf vier Register bringt hier keinen messbaren
Durchsatzgewinn. Das Ergebnis gilt für diese Befehlsfolge und diesen Core.
Der Einmal-Basiswert 5 übersteigt kurze Fenster und wird nicht abgezogen.
Die Zeitfenster können Interrupts enthalten. Nur der getrennte PERF-Pass
sperrt sie. Bei DCT ×10 liegen 790 von 800 Fenstern bei 1261 Takten,
zehn darüber, davon neun mehr als 5 Prozent. Maximum 21391. Alle acht
Laufmediane sind identisch. Die Ursache der Spitzen ist offen.

[Zähler mit IPC und Pipe-Anteilen](counters.md) · [Rohdaten](results/) ·
[Build und Prüfsummen](results/manifest.json) · [C-Ergebnisse](results/reference.json)

V7 und 5C zählen bei den geprüften geradlinigen Kernen die erwarteten
Nutzbefehle. Bei 6C bleiben Abweichungen, etwa 22 statt 20 bei FFT-901.
Der leere DBRA-Loop ist kein verlässliches Modell für das gefüllte Fenster.
Die DCT-Probe nutzt bei v7 auch Bruno in geringem Umfang. Aus DCH/DCM
und BPC/BPW von jeweils null folgen weder Trefferquoten noch ein Beleg
für Bus- oder Pipeline-Stalls. IPC verwendet rohe CCC und korrigierte IEP.

## Aufbau und Grenzen

[build.py](build.py) erzeugt die Varianten aus den unveränderten
v5/v6-Quellen. 5C, 6C und v7 initialisieren A0 vor beiden PERF-Pässen,
vor dem ersten Zählerzugriff. Auch das leere Fenster subtrahiert und
akkumuliert die CCC-Differenz. Damit enthalten beide IEP-Pfade denselben
Messcode. 6C behält die zehn DBRA-Wiederholungen. V7 verwendet das
[gemeinsame Fenster](window.asm) mit 1–10 entrollten Kopien ohne
Schleifensprung zwischen den Kopien. 100 Warmup- und 100 Messfenster
unter Forbid(), danach ein separater PERF-Pass. Die alten Kommentare
im generierten v5-Rahmen beschreiben teilweise die Vorgängerversion.
Maßgeblich sind der Tag in BEGIN/END und das Manifest.

V7 bereitet zwei BSS-Eingaben einmal mit festem Inhalt vor. Es setzt
die benötigten Register vor jedem Fenster zurück. Die fünf zugelassenen
Kerne verändern diese Eingaben nicht und lesen keine alten Ausgabedaten.
DCT überschreibt alle benutzten temporären Register selbst. V7 ist kein
beliebiger Wrapper für fortschreitende Zeiger oder selbstmodifizierende
Daten. 5C und 6C behalten die bisherige Eingabebelegung im Zeitlauf.
Weitere Cores benötigen ein eigenes geprüftes Register- und ISA-Profil.

[reference.c](reference.c) und [reference.s](reference.s) prüfen die
gleichen Kernquellen separat auf der V4, einschließlich der Wiederholungen.
Je Kern und Wiederholungszahl 1024 deterministische Fälle, insgesamt
10240, alle diff = 0. Die DCT-Probe prüft Transposition, Verdopplung,
Addition und Sättigung mit Residuen −256 bis 256 und Vorhersagebytes.
Sie ist kein Nachweis für eine vollständige MPEG-IDCT. Die C-Probe
prüft die Kernsemantik, nicht die Zähler oder den gesamten Timing-Rahmen.

## Reproduktion

Vom Repository-Stamm in WSL mit installiertem vasm 2.0f und GCC 6.5:

```sh
python3 -B 68080-db/v7/build.py /tmp/v7-build \
  --asm Compilers/vasm-2.0f/bin/vasmm68k_mot \
  --cc Compilers/GCC-6.50-Latest/bin/m68k-amigaos-gcc --repeats 1 10
python3 -B 68080-db/v7/validation.py
python3 -B 68080-db/v7/audit.py --inventory
python3 -B 68080-db/v7/audit.py
```

Der Build erzeugt lokale Binärdateien und Listings. Kein automatischer
Upload. Vor Läufen das [V4-Handbuch](../V4-OPERATIONS.md) beachten,
Core und Listings prüfen, Referenzprogramme zuerst ausführen und nur
bei diff=0 PASS messen. Die Binärdatei nach dem Upload gegen den Build
vergleichen. Pro Tag mindestens vier Logs TAG.run01.log bis TAG.run04.log
mit fortlaufender Nummerierung ablegen. Die UART-Daten wurden über COM3
mit den RAM-Dateien nach Zeilenendennormalisierung verglichen. Temporäre
Programme und Logs wurden wieder entfernt.

audit.py prüft Manifest, Quellstände, generiertes ASM, Ziel, Tags, C-Befunde,
Logaufbau und IEP-Summe. Exit 2 bedeutet Nachprüfung, hier erwartet für
alle drei 6C-Reihen und DCT ×10 in v7. Exit 1 kennzeichnet ungültige Daten.
Die gewählte 5-Prozent-Schwelle für Einzelwerte und Laufmediane ist eine
Diagnoseheuristik. Auch wechselnde Basiswerte werden markiert. Fehlende
oder falsche Zielinformationen verhindern eine Freigabe. Die Suche nach
A0 im Altbestand ist konservativ. Von 311 Quelldateien in seq, seq-v6 und
tests/butterfly/seq erwähnen 245 A0 im Code. Das ist eine Prüfliste,
kein Nachweis von 245 Messfehlern. Wegen des alten IEP-Messrahmens bleiben
auch die übrigen historischen Zähler bei einer Wiederverwendung zu prüfen.
