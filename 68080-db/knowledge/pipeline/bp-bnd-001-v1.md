---
title: Abhängiges MOVEQ + ADD mit zwei Zielen bonden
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
- bonding
- dependency
- BND-001
sources:
- 02-bonding.md
- seq/BND-001.i
- cores/core-11350/logs/BND-001.run01.log
apollo68080db:
  schema: 1
  id: BP-BND-001
  version: 1
  in_force: true
  disputed: false
  safety: normal
  verification: documented
  harness: null
  superseded_by: null
---

# Abhängiges MOVEQ + ADD mit zwei Zielen bonden

**Quellenbefund** · Core 11350

Wenn MOVEQ einen Operanden liefert und ADD ein anderes Ziel schreibt, bleiben beide Ergebnisse nutzbar. Diese Abhängigkeit von einer Fusion mit gemeinsamem Ziel unterscheiden.

## Quellen und Grenzen

- [02-bonding.md](../../02-bonding.md)
- [seq/BND-001.i](../../seq/BND-001.i)
- [cores/core-11350/logs/BND-001.run01.log](../../cores/core-11350/logs/BND-001.run01.log)

Die verlinkten Protokolle betreffen die jeweiligen Teiltests. Gesamtzeiten stammen aus dem Kapitel.
