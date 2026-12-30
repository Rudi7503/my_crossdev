---
title: MOVE.L + NEG.L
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
- fusion
- negate
- FUS-002
sources:
- 01-fusing.md
- seq/FUS-002.i
- cores/core-11350/logs/FUS-002.run01.log
apollo68080db:
  schema: 1
  id: BP-FUS-002
  version: 1
  in_force: true
  disputed: false
  safety: normal
  verification: documented
  harness: null
  superseded_by: null
---

# MOVE.L + NEG.L

**Quellenbefund** · Core 11350

MOVE.L kopiert den Wert vor NEG.L. Das Paar erlaubt das Negieren in einem zweiten Register, während die Quelle erhalten bleibt. Vor einer Umstellung die benötigten Flags prüfen.

## Quellen und Grenzen

- [01-fusing.md](../../01-fusing.md)
- [seq/FUS-002.i](../../seq/FUS-002.i)
- [cores/core-11350/logs/FUS-002.run01.log](../../cores/core-11350/logs/FUS-002.run01.log)

Die verlinkten Protokolle betreffen die jeweiligen Teiltests. Gesamtzeiten stammen aus dem Kapitel.
