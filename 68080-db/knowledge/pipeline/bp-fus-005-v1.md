---
title: Zwei CLR.L (An)+ werden zu einem Quad-Clear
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
- clear
- postincrement
- FUS-005
sources:
- 01-fusing.md
- seq/FUS-005.i
- cores/core-11350/logs/FUS-005.run01.log
apollo68080db:
  schema: 1
  id: BP-FUS-005
  version: 1
  in_force: true
  disputed: false
  safety: normal
  verification: documented
  harness: null
  superseded_by: null
---

# Zwei CLR.L (An)+ werden zu einem Quad-Clear

**Quellenbefund** · Core 11350

Zwei aufeinanderfolgende CLR.L mit demselben fortgeschriebenen Ziel bilden einen Acht-Byte-Block. Am Ende nur die verbleibenden Bytes löschen.

## Quellen und Grenzen

- [01-fusing.md](../../01-fusing.md)
- [seq/FUS-005.i](../../seq/FUS-005.i)
- [cores/core-11350/logs/FUS-005.run01.log](../../cores/core-11350/logs/FUS-005.run01.log)

Die verlinkten Protokolle betreffen die jeweiligen Teiltests. Gesamtzeiten stammen aus dem Kapitel.
