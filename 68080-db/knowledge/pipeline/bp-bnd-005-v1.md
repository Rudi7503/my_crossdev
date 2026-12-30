---
title: Drei unabhängige ALU-Instruktionen auf Drei-Pipe-Cores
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
- triple-issue
- counters
- BND-005
sources:
- 02-bonding.md
- seq/BND-005.i
- cores/core-11350/logs/BND-005.run01.log
apollo68080db:
  schema: 1
  id: BP-BND-005
  version: 1
  in_force: true
  disputed: false
  safety: normal
  verification: documented
  harness: null
  superseded_by: null
---

# Drei unabhängige ALU-Instruktionen auf Drei-Pipe-Cores

**Quellenbefund** · Core 11350

Drei unabhängige ALU-Operationen liefern einen Test für eine dritte Pipe. Die tatsächliche Beteiligung von Cesar über IEP3 ausweisen, nicht aus der Anzahl der Befehle ableiten.

## Quellen und Grenzen

- [02-bonding.md](../../02-bonding.md)
- [seq/BND-005.i](../../seq/BND-005.i)
- [cores/core-11350/logs/BND-005.run01.log](../../cores/core-11350/logs/BND-005.run01.log)

Die verlinkten Protokolle betreffen die jeweiligen Teiltests. Gesamtzeiten stammen aus dem Kapitel.
