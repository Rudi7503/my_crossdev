---
title: MOVEQ + OR.L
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
- immediate
- bitwise
- FUS-003
sources:
- 01-fusing.md
- seq/FUS-003.i
- cores/core-11350/logs/FUS-003.run01.log
apollo68080db:
  schema: 1
  id: BP-FUS-003
  version: 1
  in_force: true
  disputed: false
  safety: normal
  verification: documented
  harness: null
  superseded_by: null
---

# MOVEQ + OR.L

**Quellenbefund** · Core 11350

MOVEQ erweitert das Byte mit Vorzeichen. Vor der Kombination mit OR.L das vollständige 32-Bit-Muster prüfen, insbesondere bei gesetztem Bit 7.

## Quellen und Grenzen

- [01-fusing.md](../../01-fusing.md)
- [seq/FUS-003.i](../../seq/FUS-003.i)
- [cores/core-11350/logs/FUS-003.run01.log](../../cores/core-11350/logs/FUS-003.run01.log)

Die verlinkten Protokolle betreffen die jeweiligen Teiltests. Gesamtzeiten stammen aus dem Kapitel.
