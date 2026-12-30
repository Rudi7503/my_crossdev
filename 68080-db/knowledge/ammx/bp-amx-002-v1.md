---
title: Acht Byte-Additionen mit PADDB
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
- byte
- addition
- wrap
- AMX-002
sources:
- 03-ammx.md
- seq/AMX-002.i
- cores/core-11350/logs/AMX-002.run01.log
apollo68080db:
  schema: 1
  id: BP-AMX-002
  version: 1
  in_force: true
  disputed: false
  safety: normal
  verification: documented
  harness: null
  superseded_by: null
---

# Acht Byte-Additionen mit PADDB

**Quellenbefund** · Core 11350

PADDB addiert acht Bytepaare getrennt. Bei Überlauf wird das Ergebnis je Lane gekürzt. Für begrenzte Farbwerte zusätzlich PADDUSB vergleichen.

## Quellen und Grenzen

- [03-ammx.md](../../03-ammx.md)
- [seq/AMX-002.i](../../seq/AMX-002.i)
- [cores/core-11350/logs/AMX-002.run01.log](../../cores/core-11350/logs/AMX-002.run01.log)

Die verlinkten Protokolle betreffen die jeweiligen Teiltests. Gesamtzeiten stammen aus dem Kapitel.
