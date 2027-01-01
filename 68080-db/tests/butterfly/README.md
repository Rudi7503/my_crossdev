# Butterfly-Vergleich für die V4 Standalone

Zielprofil Core 11350, ApolloOS 9.5, User-Modus. Kein BFLYW ausführen.
Die Regeln BP-AMX-011, BP-FPU-105 und BP-SAFETY-100 bleiben gültig.
Für die A6000 mit Core 12900 folgt daraus keine Freigabe.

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
Es wurden weder BFLYW ausgeführt noch FFT-Ergebnisse gegen C verifiziert.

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
