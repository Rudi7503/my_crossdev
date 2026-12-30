---
title: Sättigende unsigned Byte-Adds mit PADDUSB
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
- saturation
- unsigned
- AMX-003
sources:
- 03-ammx.md
- seq/AMX-003.i
- cores/core-11350/logs/AMX-003.run01.log
apollo68080db:
  schema: 1
  id: BP-AMX-003
  version: 1
  in_force: true
  disputed: false
  safety: normal
  verification: documented
  harness: null
  superseded_by: null
---

# Sättigende unsigned Byte-Adds mit PADDUSB

**Quellenbefund** · Core 11350

PADDUSB begrenzt die Summe pro vorzeichenlosem Byte auf 255. Testfälle mit 254 + 1 und 255 + 1 unterscheiden Sättigung von Überlauf.

## Quellen und Grenzen

- [03-ammx.md](../../03-ammx.md)
- [seq/AMX-003.i](../../seq/AMX-003.i)
- [cores/core-11350/logs/AMX-003.run01.log](../../cores/core-11350/logs/AMX-003.run01.log)

Die verlinkten Protokolle betreffen die jeweiligen Teiltests. Gesamtzeiten stammen aus dem Kapitel.
