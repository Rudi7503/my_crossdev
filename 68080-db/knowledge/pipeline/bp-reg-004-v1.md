---
title: Adressarithmetik in der EA-Einheit mit LEA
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
- lea
- addressing
- REG-004
sources:
- 04-register.md
- seq/REG-004.i
- cores/core-11350/logs/REG-004.run01.log
apollo68080db:
  schema: 1
  id: BP-REG-004
  version: 1
  in_force: true
  disputed: false
  safety: normal
  verification: documented
  harness: null
  superseded_by: null
---

# Adressarithmetik in der EA-Einheit mit LEA

**Quellenbefund** · Core 11350

LEA kann einen neuen Zeiger bilden, ohne die Integer-ALU oder die Bedingungscodes zu beanspruchen. Das ist nur austauschbar, wenn keine Rechenflags benötigt werden.

## Quellen und Grenzen

- [04-register.md](../../04-register.md)
- [seq/REG-004.i](../../seq/REG-004.i)
- [cores/core-11350/logs/REG-004.run01.log](../../cores/core-11350/logs/REG-004.run01.log)

Die verlinkten Protokolle betreffen die jeweiligen Teiltests. Gesamtzeiten stammen aus dem Kapitel.
