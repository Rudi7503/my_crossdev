---
title: Emulation von PACKSSWB (Signed Saturation Word-zu-Byte mit PACKUSWB + Bias-Trick)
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
- signed
- packing
- AMX-010
sources:
- 03-ammx.md
- seq/AMX-010.i
- cores/core-11350/logs/AMX-010.run01.log
apollo68080db:
  schema: 1
  id: BP-AMX-010
  version: 1
  in_force: true
  disputed: false
  safety: normal
  verification: documented
  harness: null
  superseded_by: null
---

# Emulation von PACKSSWB (Signed Saturation Word-zu-Byte mit PACKUSWB + Bias-Trick)

**Quellenbefund** · Core 11350

Beim Übergang auf PACKUSWB die Wortwerte um 128 verschieben und den Bias anschließend in den Bytes zurücknehmen. Mit 127 als Bias kippt +128 auf −128. Auch Wortüberlauf vor dem Packen prüfen.

## Quellen und Grenzen

- [03-ammx.md](../../03-ammx.md)
- [seq/AMX-010.i](../../seq/AMX-010.i)
- [cores/core-11350/logs/AMX-010.run01.log](../../cores/core-11350/logs/AMX-010.run01.log)

Die verlinkten Protokolle betreffen die jeweiligen Teiltests. Gesamtzeiten stammen aus dem Kapitel.
