---
title: Clear-Schleife mit 8 Byte pro Iteration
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
- clear
- loop
- PAT-002
sources:
- 07-patterns.md
- seq/PAT-002.i
- cores/core-11350/logs/PAT-002.run01.log
apollo68080db:
  schema: 1
  id: BP-PAT-002
  version: 1
  in_force: true
  disputed: false
  safety: normal
  verification: documented
  harness: null
  superseded_by: null
---

# Clear-Schleife mit 8 Byte pro Iteration

**Quellenbefund** · Core 11350

Die Löschschleife schreibt acht Bytes je Schritt. Ein Schutzmuster nach der Zielfläche deckt überzählige Stores am Schleifenende auf.

## Quellen und Grenzen

- [07-patterns.md](../../07-patterns.md)
- [seq/PAT-002.i](../../seq/PAT-002.i)
- [cores/core-11350/logs/PAT-002.run01.log](../../cores/core-11350/logs/PAT-002.run01.log)

Die verlinkten Protokolle betreffen die jeweiligen Teiltests. Gesamtzeiten stammen aus dem Kapitel.
