---
title: 64-Bit-LOAD/STORE statt zwei 32-Bit-Moves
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
- vector
- load
- store
- AMX-001
sources:
- 03-ammx.md
- seq/AMX-001.i
- cores/core-11350/logs/AMX-001.run01.log
apollo68080db:
  schema: 1
  id: BP-AMX-001
  version: 1
  in_force: true
  disputed: false
  safety: normal
  verification: documented
  harness: null
  superseded_by: null
---

# 64-Bit-LOAD/STORE statt zwei 32-Bit-Moves

**Quellenbefund** · Core 11350

Ein LOAD/STORE-Paar bewegt acht Bytes. Zwei verschiedene 32-Bit-Muster pro Block und Schutzbytes hinter dem Rest prüfen.

## Quellen und Grenzen

- [03-ammx.md](../../03-ammx.md)
- [seq/AMX-001.i](../../seq/AMX-001.i)
- [cores/core-11350/logs/AMX-001.run01.log](../../cores/core-11350/logs/AMX-001.run01.log)

Die verlinkten Protokolle betreffen die jeweiligen Teiltests. Gesamtzeiten stammen aus dem Kapitel.
