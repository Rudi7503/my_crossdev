---
title: TOUCH mit 12–15 Takten Vorlauf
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
- prefetch
- distance
- MEM-002
sources:
- 06-memory.md
- seq/MEM-002.i
- cores/core-11350/logs/MEM-002.run01.log
apollo68080db:
  schema: 1
  id: BP-MEM-002
  version: 1
  in_force: true
  disputed: false
  safety: normal
  verification: documented
  harness: null
  superseded_by: null
---

# TOUCH mit 12–15 Takten Vorlauf

**Quellenbefund** · Core 11350

Die Empfehlung von 12–15 Takten Vorlauf für TOUCH ist ein Startwert. Mit identischem Datenstrom gegen eine Schleife ohne TOUCH messen. Der Spielversuch in Kapitel 38 betrifft einen anderen Core. MEM-002 misst nur TOUCH selbst.

## Quellen und Grenzen

- [06-memory.md](../../06-memory.md)
- [seq/MEM-002.i](../../seq/MEM-002.i)
- [cores/core-11350/logs/MEM-002.run01.log](../../cores/core-11350/logs/MEM-002.run01.log)

Die verlinkten Protokolle betreffen die jeweiligen Teiltests. Gesamtzeiten stammen aus dem Kapitel.
