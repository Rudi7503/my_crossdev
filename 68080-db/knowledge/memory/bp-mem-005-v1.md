---
title: 64-Bit-Load/Store statt zweier 32-Bit-Zugriffe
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
- quad
- transfer
- MEM-005
sources:
- 06-memory.md
- seq/MEM-005.i
- cores/core-11350/logs/MEM-005.run01.log
apollo68080db:
  schema: 1
  id: BP-MEM-005
  version: 1
  in_force: true
  disputed: false
  safety: normal
  verification: documented
  harness: null
  superseded_by: null
---

# 64-Bit-Load/Store statt zweier 32-Bit-Zugriffe

**Quellenbefund** · Core 11350

Einen 64-Bit-Zugriff mit zwei Long-Zugriffen auf dieselben acht Bytes vergleichen. Die Halbierung der Befehlszahl allein belegt keine verdoppelte Datenrate.

## Quellen und Grenzen

- [06-memory.md](../../06-memory.md)
- [seq/MEM-005.i](../../seq/MEM-005.i)
- [cores/core-11350/logs/MEM-005.run01.log](../../cores/core-11350/logs/MEM-005.run01.log)

Die verlinkten Protokolle betreffen die jeweiligen Teiltests. Gesamtzeiten stammen aus dem Kapitel.
