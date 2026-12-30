---
title: Long/Quad-Updates statt Byte/Word-Merges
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
- partial
- register
- REG-003
sources:
- 04-register.md
- seq/REG-003.i
- cores/core-11350/logs/REG-003.run01.log
apollo68080db:
  schema: 1
  id: BP-REG-003
  version: 1
  in_force: true
  disputed: false
  safety: normal
  verification: documented
  harness: null
  superseded_by: null
---

# Long/Quad-Updates statt Byte/Word-Merges

**Quellenbefund** · Core 11350

Teilbreitenschreibzugriffe müssen alte obere Bits erhalten. Wo diese Bits tot sind, eine vollständige Zuweisung messen. Andernfalls die ursprüngliche Semantik bewahren.

## Quellen und Grenzen

- [04-register.md](../../04-register.md)
- [seq/REG-003.i](../../seq/REG-003.i)
- [cores/core-11350/logs/REG-003.run01.log](../../cores/core-11350/logs/REG-003.run01.log)

Die verlinkten Protokolle betreffen die jeweiligen Teiltests. Gesamtzeiten stammen aus dem Kapitel.
