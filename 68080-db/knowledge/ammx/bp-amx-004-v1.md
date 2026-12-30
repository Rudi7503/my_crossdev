---
title: Branchless Byte-Auswahl mit PCMPGTB + BSEL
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
- mask
- select
- AMX-004
sources:
- 03-ammx.md
- seq/AMX-004.i
- cores/core-11350/logs/AMX-004.run01.log
apollo68080db:
  schema: 1
  id: BP-AMX-004
  version: 1
  in_force: true
  disputed: false
  safety: normal
  verification: documented
  harness: null
  superseded_by: null
---

# Branchless Byte-Auswahl mit PCMPGTB + BSEL

**Quellenbefund** · Core 11350

PCMPGTB erzeugt die Maske für BSEL. Ein Test mit größeren, kleineren und gleichen Werten im selben Vektor deckt vertauschte Auswahloperanden auf.

## Quellen und Grenzen

- [03-ammx.md](../../03-ammx.md)
- [seq/AMX-004.i](../../seq/AMX-004.i)
- [cores/core-11350/logs/AMX-004.run01.log](../../cores/core-11350/logs/AMX-004.run01.log)

Die verlinkten Protokolle betreffen die jeweiligen Teiltests. Gesamtzeiten stammen aus dem Kapitel.
