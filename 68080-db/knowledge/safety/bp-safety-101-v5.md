---
title: Harness v5, v6 und v7 getrennt auswerten
type: pitfall
owner: Rudi7503
status: reviewed
origin: ai-assisted
basis:
- other
components:
- cpu-68080
applies_to:
  core: any
  os:
  - any
  board:
  - any
tags:
- baseline
- calibration
sources:
- v7/migration/README.md
- v7/release.json
- V4-OPERATIONS.md
- v7/extended/README.md
- v7/extended/comparison.csv
- v7/README.md
- v7/counters.md
- v7/results/reference.json
- tests/harness-comparison/README.md
- 09-harness.md
- 34-complete-harness-v6-reference.md
- ../AGENTS.md
- HANDOFF.md
apollo68080db:
  schema: 1
  id: BP-SAFETY-101
  version: 5
  in_force: false
  disputed: true
  safety: warning
  verification: documented
  harness: null
  superseded_by: null
---

# Harness v5, v6 und v7 getrennt auswerten

**Offener Widerspruch** · Methodik

V5 ist historisch. Für die begrenzte Freigabe von v7 mit einer Kopie gilt BP-SAFETY-100. Historische v6-Werte mit zehn inneren Wiederholungen und eigener Baseline kennzeichnen. Rohzyklen, Nettozyklen und Kosten je Operation immer getrennt vergleichen.

Auf Core 11350 ergaben 24 Vergleichsläufe für FFT-902 gegenüber FFT-901 in beiden Versionen einen Takt mehr pro Kern. DCT-011 blieb in v5 bei 127 Rohtakten, in v6 schwankte der Fenstermedian je Kern zwischen 189,95 und 295,05 Rohtakten. Beide PERF-Pfade überschreiben den Scratch-Zeiger A0 vor dem Messpass. v6 initialisiert Register innerhalb der IEP-Baseline asymmetrisch. IPC und Pipe-Anteile sind keine isolierten Nutzcodewerte.

Der v7-Versuch auf Core 11350 bestätigt die v5-Rohmediane bei einfacher Ausführung. 5C und v7 zählen für die geprüften geradlinigen Kerne die erwarteten Nutzbefehle. Bei 6C bleiben Abweichungen. Bei zehn entrollten Kopien DCT-011 in v7 überschreiten neun von 800 Fenstern den Median um mehr als fünf Prozent. Die 10.240 separaten C-Vergleiche bestehen. Keine allgemeine Freigabe für andere Sequenzen oder Cores. Die Zehnfachvariante bleibt experimentell.

Auf der V4 Standalone mit Core 11350 stimmen bei 20 weiteren Kernen die Rohmediane von v5 und v7 mit einer Kopie überein. V7 trifft die IEP-Summe in 80 von 80 Läufen, die unveränderte v5 in keinem. Bei der DCT-Gegenprobe mit zehn Kopien sinkt die Zahl der Fenster über 5000 Takte von sechs auf null bei je 1600 Fenstern mit offenen bzw. kurz gesperrten Interrupts. Kleinere Abweichungen nehmen zu. Keine pauschale Interruptsperre oder automatische Migration der 288 noch ungeprüften Sequenzen.

V4 nur für aktive Hardwarearbeit einschalten. Nach dem Nutzungsblock auch bei Abbruch RAM bereinigen, Schreibzugriffe abschließen und über das bestätigte COM4-Relais ausschalten. Bei anderweitiger Nutzung oder unklarer Zuordnung zuerst klären.

## Quellen und Grenzen

- [Freigabeverfahren](../../v7/migration/README.md)
- [Quellstände und Binärprüfsummen](../../v7/release.json)
- [Abschalten](../../V4-OPERATIONS.md#abschalten)

- [Erweiterter Vergleich und Inventar](../../v7/extended/README.md)
- [Auswertung](../../v7/extended/comparison.csv)

- [V7-Versuchsaufbau](../../v7/README.md)
- [Performance-Zähler](../../v7/counters.md)
- [C-Vergleiche](../../v7/results/reference.json)

- [Vergleich und Rohprotokolle](../../tests/harness-comparison/README.md)

- [09-harness.md](../../09-harness.md)
- [34-complete-harness-v6-reference.md](../../34-complete-harness-v6-reference.md)
- [../AGENTS.md](../../../AGENTS.md)
- [HANDOFF.md](../../HANDOFF.md)
