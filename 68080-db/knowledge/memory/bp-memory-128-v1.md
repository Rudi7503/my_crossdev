---
title: TOUCH im Fischvergleich
type: reference
owner: Rudi7503
status: reviewed
origin: ai-assisted
basis:
- other
components:
- cpu-68080
applies_to:
  core: Core 12900
  os:
  - any
  board:
  - v4-unicorn
tags:
- touch
- prefetch
sources:
- 38-water-touch.md
apollo68080db:
  schema: 1
  id: BP-MEMORY-128
  version: 1
  in_force: true
  disputed: false
  safety: normal
  verification: documented
  harness: null
  superseded_by: null
---

# TOUCH im Fischvergleich

**Quellenbefund** · Core 12900

Im Lauf a steigt die Wasserzeit mit W3a von 8,3041 auf 8,8971 ms trotz höherem IPC. Die Zahl der Aufrufe variiert. Das Ergebnis gilt für den Spielpfad und erlaubt keine genaue Zuordnung zu einzelnen Cachezugriffen.

## Quellen und Grenzen

- [38-water-touch.md](../../38-water-touch.md)
