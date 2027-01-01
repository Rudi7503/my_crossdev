# Butterfly-Vergleich für die V4 Standalone

Zielprofil Core 11350, ApolloOS 9.5, User-Modus. Die vier unten geprüften BFLYW-Formen sind bei gesetztem Apollo-Bit und ABI-konformer Übergabe gemäß [BP-AMX-011 v4](../../knowledge/ammx/bp-amx-011-v4.md) freigegeben.
Die Regeln BP-AMX-011, BP-FPU-105 und BP-SAFETY-100 bleiben gültig.
Für die A6000 mit Core 12900 folgt daraus keine Freigabe.

## Grenzwerttest der vier Registerformen

Am 01.01.2027 bestanden alle vier Registerformen auf der V4 Standalone mit Core 11350 und ApolloOS 9.5 den separat genehmigten Funktionstest nach Setzen des Apollo-Bits. Bei 4.259.840 Wortpaarprüfungen stimmten Summe und Differenz bitgenau mit C und PADDW/PSUBW überein. Die frühere Privilege Violation bleibt ungeklärt. Die Ausnahme ist beendet.

| BFLYW | Opcode | Wortpaare | Abweichungen |
|---|---|---:|---:|
| e1,e0,e2:e3 | FE098A1D | 1.064.960 | 0 |
| e3,e2,e12:e13 | FE4BA41D | 1.064.960 | 0 |
| e5,e0,e12:e13 | FE4D841D | 1.064.960 | 0 |
| e5,e6,e12:e13 | FE4DE41D | 1.064.960 | 0 |

Jede Form durchlief dieselben 262.144 Vierwortvektoren und 4.096 weitere
Vektoren aus xorshift32 mit Startwert 0x68080113. Der systematische Teil
paarte jeden 16-Bit-Wert in beiden Reihenfolgen mit 0, 1, 2, 32766, 32767,
−32768, −32767 und −1. Die vier Wortpositionen hatten unterschiedliche
Anker und um 21845 versetzte Laufwerte. C verglich jeweils die unteren
16 Bit, etwa 32767 + 1 = 0x8000 und −32768 − 1 = 0x7FFF.
Die Zielregister enthielten vorher das Komplement des erwarteten Werts.

Die Gesamtzahl enthält Wiederholungen. Der Test deckt
weder alle 2³² Eingangspaare noch überlappende Register oder Speicheroperanden
ab. Er liefert keine neuen Taktwerte. Keine automatische Ausführung.

[C-Referenz](exception/range.c) · [Registerbelegung](exception/range.s) ·
[Ausgabe und UART](exception/range-result.txt)

## Einmalige Ausnahme am 1. Januar 2027 · FFT-903

Auf der V4 Standalone mit Core 11350, PCR 1088/1, ApolloOS 9.5 und 92 MHz
ließ sich die frühere Privilege Violation für `bflyw e1,e0,e2:e3`
(`FE098A1D`) im isolierten Versuch nicht reproduzieren. Die einmalige
Genehmigung umfasste den Funktionstest und bei Erfolg den v5-Lauf.
Die Ausnahme ist beendet. Die Quellen in `exception/` bleiben außerhalb
des automatischen Builds.

Der [C-Test](exception/probe.c) übergibt einen einzigen Puffer über A0
an den [Assembler](exception/probe.s). Die Kontrollfunktion setzt das
Apollo-Bit $0800 wie Harness v5. Die Register A2/A3 bleiben erhalten.
GCC 6.5 mit den Projektflags für 68020 und vasm 2.0f mit -m68080
wurden getrennt verwendet. Im ersten Programm stand genau ein FE098A1D.

| Wort | Links | Rechts | Summe | Differenz |
|---|---:|---:|---:|---:|
| 0 | 100 | 10 | 110 | 90 |
| 1 | 200 | 20 | 220 | 180 |
| 2 | 300 | 30 | 330 | 270 |
| 3 | 400 | 40 | 440 | 360 |

[UART und Programmausgabe](exception/function.txt) zeigen PASS und diff=0
gegen C und PADDW/PSUBW. Die Eingaben entsprechen dem alten Debugtest.
Dieser Versuch trennt die Folgen der ABI-Korrektur und der Initialisierung
des Apollo-Bits nicht. Negative Werte, Überläufe, andere Registerformen,
Speicheroperanden und vollständige FFTs wurden nicht getestet.

Die [isolierte Sequenz](exception/FFT-903.i) lief danach mit Harness v5
unter Forbid, 100 Warmups und 100 Messungen. Das [Dateilog](../../measurements/v5-files/FFT-903.run01.log)
bestand check_log.py und stimmt nach Normalisierung der Zeilenenden mit
COM3 überein. 99 Läufe dauerten zwei Rohtakte, Lauf 72 drei. Der Mittelwert
aus den Einzelwerten beträgt 2,01, der Median 2. Die Baseline von 5 ist
nicht abziehbar. FFT-901 benötigte 3 Rohtakte mit anderer Registerbelegung.

| PERF-Läufe | CCC | IEP1 | IEP2 | IEP3 | DCH | DCM | BPC | BPW |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 100 | 200 | 300 | 0 | 0 | 0 | 0 | 0 | 0 |

Rechnerische IPC 1,50, Anton 100 %, Bruno 0 %, Cesar 0 %. Drei gezählte
Instruktionen pro einzelnem Nutzbefehl zeigen die Grenze des kurzen
Messfensters. Daraus lassen sich weder superskalare Ausführung noch
Pipeline- oder Bus-Stalls zuverlässig bestimmen. DCH und DCM erlauben
keine Trefferquote. Es liegt kein Nachweis einer FFT-Beschleunigung vor.

## Messung am 1. Januar 2027

V4 Standalone, ApolloOS 9.5, 92 MHz, Core 11350 laut ApolloControl
und VCoreRev, PCR 1088/1. Beide vasm-2.0f-Builds wurden aus den
eingecheckten Sequenzen reproduziert. Harness v5 lief unter Forbid mit
100 Warmups und 100 Messungen pro Variante. In beiden Läufen stimmten
alle 107 Zeilen über COM3 (115200, 8N1) und im Dateilog nach Umwandlung
von CR CR LF in CR LF überein. Beide Logs bestanden tools/check_log.py.

| Sequenz und Rohlog | Min / Mittel / Max in Takten | Baseline | PERF-IPC | Anton / Bruno / Cesar |
|---|---:|---:|---:|---:|
| [FFT-901](../../measurements/v5-files/FFT-901.run01.log) | 3 / 3 / 3 | 5 | 1,33 | 100 % / 0 % / 0 % |
| [FFT-902](../../measurements/v5-files/FFT-902.run01.log) | 4 / 4 / 4 | 5 | 1,25 | 100 % / 0 % / 0 % |

Die folgenden Summen stammen aus dem gesonderten PERF-Lauf mit je 100 Wiederholungen.

| ID | CCC | IEP1 | IEP2 | IEP3 | DCH | DCM | BPC | BPW |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| FFT-901 | 300 | 400 | 0 | 0 | 0 | 0 | 0 | 0 |
| FFT-902 | 400 | 500 | 0 | 0 | 0 | 0 | 0 | 0 |

Das zusätzliche LOAD erhöht den Rohwert in diesem Aufbau um einen Takt.
Die Einmal-Baseline übersteigt beide Messwerte und darf nicht abgezogen
werden. IPC ist die IEP-Summe geteilt durch CCC. Die Zähler erfassen
rechnerisch vier bzw. fünf Instruktionen für zwei bzw. drei Nutzbefehle.
Das kurze Messfenster lässt somit keine verlässliche Aussage über die
Superskalarität des Kerns zu. Bruno und Cesar zeigen keinen Beitrag.
Aus DCH = DCM = 0 folgt keine Cache-Trefferquote. Bus- oder Pipeline-Stalls
lassen sich damit weder belegen noch ausschließen.

Die historischen v6-Rohwerte für die getrennte Addition und Subtraktion
betragen 36 bzw. 46 Takte für zehn Durchläufe samt Schleife. Die Richtung
des LOAD-Unterschieds stimmt überein. Die unterschiedlichen Messfenster
erlauben keinen belastbaren Geschwindigkeitsvergleich mit BFLYW.
FFT-901 und FFT-902 enthalten kein BFLYW und prüfen keine FFT-Ergebnisse gegen C.

## Fundstellen im Projekt

Mit vasm 2.0f, Backend 2.8c, `-Fhunk -m68080 -L` ermittelte Codierungen.
Die Listings wurden lokal erstellt. Keines der beiden Programme ist ein Testkandidat.

| Datei | Zeilen | Operanden | Bytes in Hex |
|---|---|---|---|
| Projects/DebugTest/test_bfly_sub.s | 14 | e1,e0,e2:e3 | FE098A1D |
| Projects/FFT/fft_asm.s | 580, 810 | e3,e2,e12:e13 | FE4BA41D |
| Projects/FFT/fft_asm.s | 609, 841 | e5,e0,e12:e13 | FE4D841D |
| Projects/FFT/fft_asm.s | 677, 743, 894, 953 | e5,e6,e12:e13 | FE4DE41D |

Der Debugtest überschreibt A2 und A3 ohne Wiederherstellung.
In `_fft_breakdown_ammx` werden D2–D4 in Zeilen 765–767 vor dem
Register-Save überschrieben. Das verletzt die C-ABI unabhängig vom Opcode.
Die Ursache der historischen Privilege Violation bleibt offen.

## Registerplan der isolierten Testsequenzen

| ID | Eingänge | Ausgabe | Historischer Vergleich |
|---|---|---|---|
| FFT-901 | E8 und E2 | E0 Summe, E1 Differenz | BFLY-002 gegenüber BFLY-001 |
| FFT-902 | E8 und 8 Bytes ab A0, LOAD nach E2 | E0 Summe, E1 Differenz | BFLY-004 gegenüber BFLY-003 |

Keine Stackzugriffe oder Sprünge im Testkern. D5–D7 und A5–A7 bleiben
dem Harness vorbehalten. Der Benchmark prüft Durchsatz, keine Ergebniswerte.
Die E-Register sind im Standard-Harness keine festgelegten Testvektoren.
Eine FFT-Optimierung erfordert zusätzlich den bitgenauen Vergleich gegen C.

## Historische Daten

Die [v6-Logs](../../cores/core-11350/suites_v6/bfly_v6_logs/) liefern
für BFLY-001 bis BFLY-004 je 100 Werte mit Minima 26, 36, 26 und 46
Rohtakten einschließlich Schleife. Bei 001 und 003 übersteigt die Baseline
von 30 den Rohwert. Beide PERF-Zeilen enthalten IEP1 = −500. Daraus lassen
sich weder IPC noch Pipeline-Anteile oder eine Nettolatenz ableiten.
Die Logzeile CORE;1088;1;0 allein identifiziert keinen Build.
Die Registerbelegung in [Kapitel 32](../../32-harness-v6-and-bfly.md)
weicht von den neun Stellen ab. Ein v5-Lauf ist kein direkter v6-Speedup.

## Nur lokal bauen

Aus 68080-db mit Bash starten. VASM bei Bedarf auf den lokalen Assembler setzen.

```bash
set -eu
work=$(mktemp -d)
mkdir -p "$work/tools" "$work/seq"
cp tools/{build_all.sh,check_sequences.py} "$work/tools/"
cp harness-v5.asm "$work/"
cp tests/butterfly/seq/FFT-90{1,2}.i "$work/seq/"
BUILD_DIR=build-v5 BIN_DIR=bin-v5 bash "$work/tools/build_all.sh"
printf '%s\n' "$work/bin-v5"
```

Vor der Messung Zielprofil und UART prüfen. V5 unter Forbid mit 100 Warmups
und 100 Messungen, getrenntem PERF-Lauf und allen acht Zählern verwenden.
Rohlogs mit tools/check_log.py prüfen. Negative Zähler oder Nullnenner
schließen daraus abgeleitete Kennzahlen aus.
