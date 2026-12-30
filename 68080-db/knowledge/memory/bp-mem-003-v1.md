---
title: Sequentielle Loads lösen den Auto-Prefetch aus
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
- streaming
- prefetch
- MEM-003
sources:
- 06-memory.md
- seq/MEM-003.i
- cores/core-11350/logs/MEM-003.run01.log
apollo68080db:
  schema: 1
  id: BP-MEM-003
  version: 1
  in_force: true
  disputed: false
  safety: normal
  verification: documented
  harness: null
  superseded_by: null
---

# Sequentielle Loads lösen den Auto-Prefetch aus

**Quellenbefund** · Core 11350

Lineare Loads dienen als Kontrolle für automatisches Prefetching. Beim Vergleich mit Sprüngen durch den Puffer Arbeitsmenge und Cachezustand konstant halten.

## Quellen und Grenzen

- [06-memory.md](../../06-memory.md)
- [seq/MEM-003.i](../../seq/MEM-003.i)
- [cores/core-11350/logs/MEM-003.run01.log](../../cores/core-11350/logs/MEM-003.run01.log)

Die verlinkten Protokolle betreffen die jeweiligen Teiltests. Gesamtzeiten stammen aus dem Kapitel.
