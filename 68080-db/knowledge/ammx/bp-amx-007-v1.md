---
title: Vier 16-Bit-Lane-Additionen mit PADDW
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
- word
- overflow
- AMX-007
sources:
- 03-ammx.md
- seq/AMX-007.i
- cores/core-11350/logs/AMX-007.run01.log
apollo68080db:
  schema: 1
  id: BP-AMX-007
  version: 1
  in_force: true
  disputed: false
  safety: normal
  verification: documented
  harness: null
  superseded_by: null
---

# Vier 16-Bit-Lane-Additionen mit PADDW

**Quellenbefund** · Core 11350

PADDW verarbeitet vier 16-Bit-Paare. Ein Überlauf in einer Lane darf weder in die nächste Lane tragen noch als vorzeichenbehaftete Sättigung interpretiert werden.

## Quellen und Grenzen

- [03-ammx.md](../../03-ammx.md)
- [seq/AMX-007.i](../../seq/AMX-007.i)
- [cores/core-11350/logs/AMX-007.run01.log](../../cores/core-11350/logs/AMX-007.run01.log)

Die verlinkten Protokolle betreffen die jeweiligen Teiltests. Gesamtzeiten stammen aus dem Kapitel.
