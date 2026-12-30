---
title: Keine 3-Operanden-Syntax erzwingen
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
- operand
- encoding
- REG-005
sources:
- 04-register.md
- seq/REG-005.i
- cores/core-11350/logs/REG-005.run01.log
apollo68080db:
  schema: 1
  id: BP-REG-005
  version: 1
  in_force: true
  disputed: false
  safety: normal
  verification: documented
  harness: null
  superseded_by: null
---

# Keine 3-Operanden-Syntax erzwingen

**Quellenbefund** · Core 11350

Zwei reguläre Instruktionen können intern zusammengefasst werden. Vor dem Einsatz einer speziellen Dreioperandenform im Listing prüfen, welche Codierung tatsächlich erzeugt wurde.

## Quellen und Grenzen

- [04-register.md](../../04-register.md)
- [seq/REG-005.i](../../seq/REG-005.i)
- [cores/core-11350/logs/REG-005.run01.log](../../cores/core-11350/logs/REG-005.run01.log)

Die verlinkten Protokolle betreffen die jeweiligen Teiltests. Gesamtzeiten stammen aus dem Kapitel.
