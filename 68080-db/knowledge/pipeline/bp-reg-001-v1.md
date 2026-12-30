---
title: E-Register als 64-Bit-Speicher – aber nicht als Allzweck-ALU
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
- register
- vector
- REG-001
sources:
- 04-register.md
- seq/REG-001.i
- cores/core-11350/logs/REG-001.run01.log
apollo68080db:
  schema: 1
  id: BP-REG-001
  version: 1
  in_force: true
  disputed: false
  safety: normal
  verification: documented
  harness: null
  superseded_by: null
---

# E-Register als 64-Bit-Speicher – aber nicht als Allzweck-ALU

**Quellenbefund** · Core 11350

E-Register halten 64-Bit-Daten. Für jede skalare Weiterverarbeitung die tatsächlich verfügbare Instruktionsform und die Kosten eines Transfers prüfen.

## Quellen und Grenzen

- [04-register.md](../../04-register.md)
- [seq/REG-001.i](../../seq/REG-001.i)
- [cores/core-11350/logs/REG-001.run01.log](../../cores/core-11350/logs/REG-001.run01.log)

Die verlinkten Protokolle betreffen die jeweiligen Teiltests. Gesamtzeiten stammen aus dem Kapitel.
