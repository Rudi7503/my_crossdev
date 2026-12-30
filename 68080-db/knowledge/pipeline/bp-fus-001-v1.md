---
title: MOVE.L + ADD.L zur 3-Operanden-Fusion
type: reference
owner: Rudi7503
status: reviewed
origin: ai-assisted
basis:
- other
components:
- cpu-68080
applies_to:
  core: Core 11350
  os:
  - any
  board:
  - v4-standalone
tags:
- fusion
- adjacency
- FUS-001
sources:
- 01-fusing.md
- seq/FUS-001.i
- cores/core-11350/logs/FUS-001.run01.log
apollo68080db:
  schema: 1
  id: BP-FUS-001
  version: 1
  in_force: true
  disputed: false
  safety: normal
  verification: documented
  harness: null
  superseded_by: null
---

# MOVE.L + ADD.L zur 3-Operanden-Fusion

**Quellenbefund** · Core 11350

Das Ziel von MOVE.L wird im direkt folgenden ADD.L als Operand und Ziel gebraucht. Beide Befehle zusammenlassen und eine Variante mit Zwischenbefehl als Gegenprobe messen.

## Quellen und Grenzen

- [01-fusing.md](../../01-fusing.md)
- [seq/FUS-001.i](../../seq/FUS-001.i)
- [cores/core-11350/logs/FUS-001.run01.log](../../cores/core-11350/logs/FUS-001.run01.log)

Die verlinkten Protokolle betreffen die jeweiligen Teiltests. Gesamtzeiten stammen aus dem Kapitel.
