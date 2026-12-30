---
title: Zwei MOVE.L (An)+,(Am)+ werden zu einem 64-Bit-Move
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
- postincrement
- FUS-004
sources:
- 01-fusing.md
- seq/FUS-004.i
- cores/core-11350/logs/FUS-004.run01.log
apollo68080db:
  schema: 1
  id: BP-FUS-004
  version: 1
  in_force: true
  disputed: false
  safety: normal
  verification: documented
  harness: null
  superseded_by: null
---

# Zwei MOVE.L (An)+,(Am)+ werden zu einem 64-Bit-Move

**Quellenbefund** · Core 11350

Zwei benachbarte Long-Kopien mit Postinkrement als Paar planen. Je Zeiger werden acht Bytes verbraucht. Überlappung und einen möglichen Rest separat behandeln.

## Quellen und Grenzen

- [01-fusing.md](../../01-fusing.md)
- [seq/FUS-004.i](../../seq/FUS-004.i)
- [cores/core-11350/logs/FUS-004.run01.log](../../cores/core-11350/logs/FUS-004.run01.log)

Die verlinkten Protokolle betreffen die jeweiligen Teiltests. Gesamtzeiten stammen aus dem Kapitel.
