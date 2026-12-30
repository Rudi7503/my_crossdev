---
title: Zwei Long-Writes an einer Quad-Grenze ausrichten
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
- alignment
- writes
- MEM-001
sources:
- 06-memory.md
- seq/MEM-001.i
- cores/core-11350/logs/MEM-001.run01.log
apollo68080db:
  schema: 1
  id: BP-MEM-001
  version: 1
  in_force: true
  disputed: false
  safety: normal
  verification: documented
  harness: null
  superseded_by: null
---

# Zwei Long-Writes an einer Quad-Grenze ausrichten

**Quellenbefund** · Core 11350

Bei zwei Long-Stores zuerst die Zieladresse modulo acht variieren. Ein geteilter Acht-Byte-Block kann andere Kosten haben als ein ausgerichteter.

## Quellen und Grenzen

- [06-memory.md](../../06-memory.md)
- [seq/MEM-001.i](../../seq/MEM-001.i)
- [cores/core-11350/logs/MEM-001.run01.log](../../cores/core-11350/logs/MEM-001.run01.log)

Die verlinkten Protokolle betreffen die jeweiligen Teiltests. Gesamtzeiten stammen aus dem Kapitel.
