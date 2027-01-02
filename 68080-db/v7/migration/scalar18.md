# Weitere 18 C-Vergleiche auf der V4 Standalone

Core 11350 · ApolloOS 9.5 · 92 MHz · PCR 0x04400101 · 02.01.2027

[Quellen](scalar18.json) · [C-Referenzen](scalar18.c) · [ASM-Rahmen](scalar18.s) · [Rohdaten](../../measurements/v7-files/11350-20270102-scalar18/) · [Profil](../../measurements/v7-files/11350-20270102-scalar18/target.json)

Alle 18 Fälle bestanden 1024 Eingaben mit diff = 0. Der Prüfer vergleicht D0–D4,
A0–A2 und alle 1408 Pufferbytes einschließlich der beiden FFT-Ausgaben.
A5 hält den Rahmen, A4 zeigt auf den zweiten Ausgabebereich. Die Endwerte
von A3 und A4 sowie Flags werden nicht verglichen. HUR-023 und HUR-035
begrenzen Zeigerversätze auf 0–127. HUR-004 und HUR-035 nutzen auch
Adresswerte als Daten. Die Ergebnisse sind Mikrotests mit spezifischen
Eingaben. HUR-030 und HUR-065 restaurieren 16 Bytes vor jedem Fenster.

Harness v7 ×1 unter Forbid(), vier Läufe mit jeweils 100 Warmups und
100 Messungen. Alle 72 Logs stimmen nach Zeilenendenabgleich mit COM3
überein. Alle vier Rohmediane je ID sind identisch. BASELINE 5 wird nicht
abgezogen. Die Summen der separaten PERF-Pässe liefern IPC = IEP / CCC
und Pipe-Anteile je IEP-Summe. Jeder Lauf zählt genau 100-mal die
Befehlszahl des geradlinigen Kerns. HUR-065 erreicht 1,710 IPC mit
38,9 % Bruno. DCH, DCM, BPC und BPW bleiben null. Eine Ursache für die
Streuung einzelner Fenster oder Bus- und Pipeline-Stalls ist damit nicht
nachgewiesen. Die Standardmessung initialisiert AMMX auch bei skalarem
Kern. Für neue Cores zuerst die separaten I7-Kontrollen prüfen.

| Tag | Median | Laufmediane | Einzelwerte | CCC | IEP1 / 2 / 3 | IPC | Anton / Bruno / Cesar (%) |
|---|---:|---:|---:|---:|---:|---:|---:|
| M7DCT-002 | 36 | 36–36 | 36–36 | 14400 | 10800 / 3600 / 0 | 1.000 | 75.0 / 25.0 / 0.0 |
| M7FFT-002 | 31 | 31–31 | 31–31 | 12421 | 10400 / 4800 / 0 | 1.224 | 68.4 / 31.6 / 0.0 |
| M7HUR-002 | 31 | 31–31 | 31–31 | 12400 | 9600 / 2400 / 0 | 0.968 | 80.0 / 20.0 / 0.0 |
| M7HUR-004 | 28 | 28–28 | 28–28 | 11200 | 8400 / 2000 / 0 | 0.929 | 80.8 / 19.2 / 0.0 |
| M7HUR-016 | 21 | 21–21 | 21–21 | 8400 | 4800 / 2400 / 0 | 0.857 | 66.7 / 33.3 / 0.0 |
| M7HUR-021 | 12 | 12–12 | 12–12 | 4800 | 3200 / 1200 / 0 | 0.917 | 72.7 / 27.3 / 0.0 |
| M7HUR-023 | 3 | 3–3 | 3–3 | 1200 | 800 / 400 / 0 | 1.000 | 66.7 / 33.3 / 0.0 |
| M7HUR-030 | 17 | 17–17 | 17–25 | 6971 | 7200 / 4000 / 0 | 1.607 | 64.3 / 35.7 / 0.0 |
| M7HUR-035 | 9 | 9–9 | 9–10 | 3947 | 3200 / 1600 / 0 | 1.216 | 66.7 / 33.3 / 0.0 |
| M7HUR-036 | 11 | 11–11 | 11–11 | 4400 | 4000 / 1600 / 0 | 1.273 | 71.4 / 28.6 / 0.0 |
| M7HUR-041 | 9 | 9–9 | 9–9 | 3600 | 2400 / 400 / 0 | 0.778 | 85.7 / 14.3 / 0.0 |
| M7HUR-064 | 9 | 9–9 | 9–9 | 3600 | 2400 / 1600 / 0 | 1.111 | 60.0 / 40.0 / 0.0 |
| M7HUR-065 | 21 | 21–21 | 21–52 | 8419 | 8800 / 5600 / 0 | 1.710 | 61.1 / 38.9 / 0.0 |
| M7MEM-916 | 35 | 35–35 | 35–35 | 14127 | 11200 / 2800 / 0 | 0.991 | 80.0 / 20.0 / 0.0 |
| M7MEM-917 | 28 | 28–28 | 28–28 | 11348 | 8400 / 1600 / 0 | 0.881 | 84.0 / 16.0 / 0.0 |
| M7MEM-939 | 12 | 12–12 | 12–12 | 4800 | 4400 / 2800 / 0 | 1.500 | 61.1 / 38.9 / 0.0 |
| M7MEM-946 | 46 | 46–46 | 46–46 | 18440 | 18000 / 6000 / 0 | 1.302 | 75.0 / 25.0 / 0.0 |
| M7MEM-947 | 20 | 20–20 | 20–34 | 8562 | 8000 / 6000 / 0 | 1.635 | 57.1 / 42.9 / 0.0 |
