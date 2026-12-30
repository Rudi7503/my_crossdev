---
title: Unabhängige ADDQ mit MACL kombinieren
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
- macl
- scheduling
- MEM-919
- MEM-930
- MEM-935
sources:
- 46-a6000-audio.md
- seq/MEM-919.i
- measurements/v5-files/MEM-919.run01.log
- seq/MEM-930.i
- measurements/v5-files/MEM-930.run01.log
- seq/MEM-935.i
- measurements/v5-files/MEM-935.run01.log
apollo68080db:
  schema: 1
  id: BP-EMAC-137
  version: 1
  in_force: true
  disputed: false
  safety: normal
  verification: documented
  harness: null
  superseded_by: null
---

# Unabhängige ADDQ mit MACL kombinieren

**Quellenbefund** · Core 12900

16 MACL benötigen im gemeinsamen Rahmen 27 Takte. Mit unabhängigen ADDQ im Wechsel bleiben es 27, in getrennten Blöcken 37. Die Unabhängigkeit vom Akkumulator ist Voraussetzung.

## Quellen und Grenzen

- [46-a6000-audio.md](../../46-a6000-audio.md)
- [seq/MEM-919.i](../../seq/MEM-919.i)
- [measurements/v5-files/MEM-919.run01.log](../../measurements/v5-files/MEM-919.run01.log)
- [seq/MEM-930.i](../../seq/MEM-930.i)
- [measurements/v5-files/MEM-930.run01.log](../../measurements/v5-files/MEM-930.run01.log)
- [seq/MEM-935.i](../../seq/MEM-935.i)
- [measurements/v5-files/MEM-935.run01.log](../../measurements/v5-files/MEM-935.run01.log)

Die verlinkten Protokolle betreffen die jeweiligen Teiltests. Gesamtzeiten stammen aus dem Kapitel.
