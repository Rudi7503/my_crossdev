---
title: 32-Byte-Kopierburst pro Iteration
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
- copy
- burst
- PAT-005
sources:
- 07-patterns.md
- seq/PAT-005.i
- cores/core-11350/logs/PAT-005.run01.log
apollo68080db:
  schema: 1
  id: BP-PAT-005
  version: 1
  in_force: true
  disputed: false
  safety: normal
  verification: documented
  harness: null
  superseded_by: null
---

# 32-Byte-Kopierburst pro Iteration

**Quellenbefund** · Core 11350

Bei 32-Byte-Gruppen den Gewinn der größeren Schleife einschließlich Registerrettung und Restpfad für kurze sowie lange Kopien messen.

## Quellen und Grenzen

- [07-patterns.md](../../07-patterns.md)
- [seq/PAT-005.i](../../seq/PAT-005.i)
- [cores/core-11350/logs/PAT-005.run01.log](../../cores/core-11350/logs/PAT-005.run01.log)

Die verlinkten Protokolle betreffen die jeweiligen Teiltests. Gesamtzeiten stammen aus dem Kapitel.
