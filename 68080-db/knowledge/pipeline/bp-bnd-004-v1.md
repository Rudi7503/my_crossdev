---
title: MOVEM belegt Pipe 1 – unabhängige ALU daneben legen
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
- movem
- scheduling
- BND-004
sources:
- 02-bonding.md
- seq/BND-004.i
- cores/core-11350/logs/BND-004.run01.log
apollo68080db:
  schema: 1
  id: BP-BND-004
  version: 1
  in_force: true
  disputed: false
  safety: normal
  verification: documented
  harness: null
  superseded_by: null
---

# MOVEM belegt Pipe 1 – unabhängige ALU daneben legen

**Quellenbefund** · Core 11350

Neben MOVEM nur Arbeit einplanen, die weder die übertragenen Register noch den fortgeschriebenen Zeiger benötigt. Den vollständigen Registersatz im Versuch beibehalten.

## Quellen und Grenzen

- [02-bonding.md](../../02-bonding.md)
- [seq/BND-004.i](../../seq/BND-004.i)
- [cores/core-11350/logs/BND-004.run01.log](../../cores/core-11350/logs/BND-004.run01.log)

Die verlinkten Protokolle betreffen die jeweiligen Teiltests. Gesamtzeiten stammen aus dem Kapitel.
