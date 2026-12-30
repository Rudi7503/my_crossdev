---
title: Chunky-to-Planar mit C2P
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
- planar
- conversion
- AMX-005
sources:
- 03-ammx.md
- seq/AMX-005.i
- cores/core-11350/logs/AMX-005.run01.log
apollo68080db:
  schema: 1
  id: BP-AMX-005
  version: 1
  in_force: true
  disputed: false
  safety: normal
  verification: documented
  harness: null
  superseded_by: null
---

# Chunky-to-Planar mit C2P

**Quellenbefund** · Core 11350

C2P ordnet Chunky-Pixel in Bitplanes um. Mit einzelnen gesetzten Bits zuerst Pixelreihenfolge und Planereihenfolge prüfen, danach die Stores für die Zielbreite messen.

## Quellen und Grenzen

- [03-ammx.md](../../03-ammx.md)
- [seq/AMX-005.i](../../seq/AMX-005.i)
- [cores/core-11350/logs/AMX-005.run01.log](../../cores/core-11350/logs/AMX-005.run01.log)

Die verlinkten Protokolle betreffen die jeweiligen Teiltests. Gesamtzeiten stammen aus dem Kapitel.
