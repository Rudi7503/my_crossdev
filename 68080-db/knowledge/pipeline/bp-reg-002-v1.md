---
title: B-Register nur mit den erlaubten Legacy-Formen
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
- address
- register
- REG-002
sources:
- 04-register.md
- seq/REG-002.i
- cores/core-11350/logs/REG-002.run01.log
apollo68080db:
  schema: 1
  id: BP-REG-002
  version: 1
  in_force: true
  disputed: false
  safety: normal
  verification: documented
  harness: null
  superseded_by: null
---

# B-Register nur mit den erlaubten Legacy-Formen

**Quellenbefund** · Core 11350

Bei B-Registern jede Adressierungsform einzeln mit der Referenz abgleichen. Eine gültige MOVE- oder EXG-Form belegt keine allgemeine Austauschbarkeit mit An.

## Quellen und Grenzen

- [04-register.md](../../04-register.md)
- [seq/REG-002.i](../../seq/REG-002.i)
- [cores/core-11350/logs/REG-002.run01.log](../../cores/core-11350/logs/REG-002.run01.log)

Die verlinkten Protokolle betreffen die jeweiligen Teiltests. Gesamtzeiten stammen aus dem Kapitel.
