---
title: v5 und v6 getrennt auswerten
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
  version: 3
  in_force: false
  disputed: true
  safety: warning
  verification: documented
  harness: null
  superseded_by: null
---

# v5 und v6 getrennt auswerten

**Offener Widerspruch** · Methodik

Für neue Messungen gilt weiterhin Harness v5 nach AGENTS.md. HANDOFF.md nennt v6 als Nachfolger. Historische v6-Werte mit zehn inneren Wiederholungen und eigener Baseline kennzeichnen. Rohzyklen, Nettozyklen und Kosten je Operation immer getrennt vergleichen.

Auf Core 11350 ergaben 24 Vergleichsläufe für FFT-902 gegenüber FFT-901 in beiden Versionen einen Takt mehr pro Kern. DCT-011 blieb in v5 bei 127 Rohtakten, in v6 schwankte der Fenstermedian je Kern zwischen 189,95 und 295,05 Rohtakten. Beide PERF-Pfade überschreiben den Scratch-Zeiger A0 vor dem Messpass. v6 initialisiert Register innerhalb der IEP-Baseline asymmetrisch. IPC und Pipe-Anteile sind keine isolierten Nutzcodewerte.

Der v7-Versuch auf Core 11350 bestätigt die v5-Rohmediane bei einfacher Ausführung. 5C und v7 zählen für die geprüften geradlinigen Kerne die erwarteten Nutzbefehle. Bei 6C bleiben Abweichungen. Bei zehn entrollten Kopien DCT-011 in v7 überschreiten neun von 800 Fenstern den Median um mehr als fünf Prozent. Die 10.240 separaten C-Vergleiche bestehen. Keine allgemeine Freigabe für andere Sequenzen oder Cores. V5 bleibt die Pflichtmessung.

## Quellen und Grenzen

- [V7-Versuchsaufbau](../../v7/README.md)
- [Performance-Zähler](../../v7/counters.md)
- [C-Vergleiche](../../v7/results/reference.json)

- [Vergleich und Rohprotokolle](../../tests/harness-comparison/README.md)

- [09-harness.md](../../09-harness.md)
- [34-complete-harness-v6-reference.md](../../34-complete-harness-v6-reference.md)
- [../AGENTS.md](../../../AGENTS.md)
- [HANDOFF.md](../../HANDOFF.md)
