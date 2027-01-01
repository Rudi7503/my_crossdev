# Harness v5 und v6 auf Core 11350

**Entscheidungsvorlage vom 01.01.2027** · v5 bleibt der Projektstandard.
Die unveränderte v6 ist kein gleichwertiger Ersatz. Bei kurzen Kernen ist
der Unterschied zwischen zwei ansonsten gleichen Läufen aussagekräftiger
als der Abzug einer leeren Schleife. Beide PERF-Pfade benötigen Korrekturen.

## Versuchsaufbau

V4 Standalone, ApolloOS 9.5, Core 11350, PCR 1088/1, 92 MHz, vasm 2.0f
mit -Fhunkexe -m68080. Quellstand 86160ca0e. Für beide Versionen identisch:

- [FFT-901](../butterfly/seq/FFT-901.i) mit PADDW und PSUBW
- [FFT-902](../butterfly/seq/FFT-902.i) mit zusätzlichem LOAD
- [DCT-011](../../seq/DCT-011.i) mit Transposition und MPEG-Residualaddition

Isolierter Build mit tools/build_all.sh und den unveränderten Templates
[v5](../../harness-v5.asm) und [v6](../../harness-v6.asm). Je Sequenz war
die Reihenfolge 5–6–6–5–6–5–5–6. Jede Ausführung umfasst unter Forbid()
100 Aufwärmfenster und 100 Messfenster, danach einen separaten PERF-Pass
mit gesperrten Interrupts. Vier Läufe pro Kombination, insgesamt 2.400
Messfenster. RAM-Datei und UART stimmten nach Zeilenendennormalisierung
überein. Alle Logs liegen getrennt unter [v5](v5/) und [v6](v6/), damit
gleichnamige frühere Messungen erhalten bleiben. Die Logdatei selbst
kodiert die Harness-Version nicht. Dieser Vergleich prüft die Messmethode,
keine funktionale Freigabe und keine komplette MPEG-Pipeline.

## Ergebnisse

Min–Max umfasst alle 400 Rohwerte. Median und Basis zeigen die Spannweite
der vier Einzelprotokolle. Roh/Kern ist der jeweilige Fenstermedian geteilt
durch die Wiederholungszahl, inklusive Messaufwand. PERF-Summen stammen
aus dem getrennten Durchlauf. IPC = Summe IEP / CCC. A/B/C sind die
prozentualen IEP-Anteile von Anton, Bruno und Cesar.

| Test | Version | Min–Max | Median | Basis | Roh/Kern | CCC | IEP1/2/3 | IPC | A/B/C % | DCH/DCM/BPC/BPW |
|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| FFT-901 | v5 | 3–3 | 3–3 | 5–5 | 3–3 | 1200 | 1600/0/0 | 1.333 | 100.00/0.00/0.00 | 0/0/0/0 |
| FFT-901 | v6 | 36–36 | 36–36 | 30–30 | 3.6–3.6 | 14580 | 2400/2400/0 | 0.329 | 50.00/50.00/0.00 | 0/0/0/0 |
| FFT-902 | v5 | 4–4 | 4–4 | 5–5 | 4–4 | 1600 | 2000/0/0 | 1.250 | 100.00/0.00/0.00 | 0/0/0/0 |
| FFT-902 | v6 | 46–46 | 46–46 | 30–30 | 4.6–4.6 | 18607 | 6400/2000/0 | 0.451 | 76.19/23.81/0.00 | 0/0/0/0 |
| DCT-011 | v5 | 127–127 | 127–127 | 5–5 | 127–127 | 51167 | 50000/400/0 | 0.985 | 99.21/0.79/0.00 | 0/0/0/0 |
| DCT-011 | v6 | 1848–21044 | 1899.5–2950.5 | 30–34 | 189.95–295.05 | 513451 | 486400/6400/0 | 0.960 | 98.70/1.30/0.00 | 0/0/0/0 |

Mit `python -B -X utf8 compare.py` in diesem Verzeichnis reproduzieren.
Das Skript nutzt den Parser aus tools/check_log.py und prüft ID, Core,
Anzahl und PERF-Zeile jedes Logs.

## Befunde und Grenzen

1. **Kurze Kerne.** v5 misst 3 und 4 Takte bei Basis 5. Der Abzug ergibt
   −2 und −1, also keine physikalische Latenz. v6 misst 36 und 46 bei
   Basis 30 für zehn Wiederholungen. Die rechnerischen 0,6 und 1,6 Takte
   je Kern nach Abzug setzen additive Schleifenkosten voraus. Nur das
   gemessene Delta von +1 Takt je zusätzlichem LOAD stimmt in beiden
   Aufbauten überein. Es ist keine allgemeine LOAD-Latenz.
2. **MPEG.** v5 misst 400-mal 127 Takte, rechnerisch 122 nach Abzug.
   v6 ergibt nach paarweisem Abzug der jeweiligen Basis und Division
   durch zehn die Laufmediane 237,4 / 186,55 / 240,2 / 292,05.
   Im separaten PERF-Pass liegt v6 dagegen bei 127,761 bis 128,724
   CCC pro Kern. Die Abweichung ist nicht als Verlangsamung des MPEG-Codes
   interpretierbar. Interrupts, Speicherlayout und Wiederholungen wurden
   nicht einzeln variiert. Die Nullzähler erlauben weder Trefferquoten
   noch eine Diagnose von Bus- oder Pipeline-Stalls.
3. **Zustand.** v5 führt eine Kopie pro Fenster aus. v6 setzt D0–D4 und
   A0–A4 vor jedem Fenster und wiederholt den Kern darin zehnmal mit
   DBRA D7. D7 bleibt reserviert. init_scratch löscht weder E-Register
   noch Puffer. Fortschreitende Zeiger und Datenabhängigkeiten müssen
   für jede Sequenz separat geprüft werden. Der Platz je Scratch-Puffer
   steigt von 4 auf 64 KiB, insgesamt von 20 auf 320 KiB.
4. **PERF-Eingabe.** Beide Versionen setzen in perf_measure A0 zunächst
   auf scratch_a, dann auf perf_sum. Nach acht CLR.L (A0)+ zeigt A0 auf
   perf_base_sum. perf_one_run übernimmt diesen Zeiger. FFT-902 und
   DCT-011 lesen somit im PERF-Pass andere Daten als im Zeitfenster.
   Die drei Testkerne schreiben nie über A0. Kerne mit A0-Schreibzugriff
   können Messdaten überschreiben und sind vor weiteren Läufen zu prüfen.
5. **Zähler.** In v6 ruft perf_baseline nach Beginn der IEP-Erfassung
   init_scratch auf, perf_one_run dagegen nicht. calc_perf zieht die
   Baseline nur für die sieben übrigen Zähler ab, CCC bleibt roh.
   Auch v5 zählt bei FFT-901 vier statt zwei Nutzbefehle je Fenster.
   IPC und Pipe-Anteile beschreiben daher nur den erfassten Messrahmen.
   Die IEP2-Anteile belegen keine entsprechende Parallelität im Nutzcode.

## Nächster kontrollierter Vergleich

A0 nach dem Löschen der Summen erneut initialisieren, die beiden PERF-Pfade
symmetrisch gestalten und die Leerprobe wiederholen. Danach bei gleichem
Speicherlayout und gleicher Interruptbehandlung nur die Wiederholungszahl
variieren. Originalwerte und korrigierte Messungen getrennt versionieren.
