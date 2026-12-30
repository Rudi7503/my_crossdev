---
title: Gleiches Ziel ist Fusing, nicht Bonding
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
- destination
- BND-002
sources:
- 02-bonding.md
- seq/BND-002.i
- cores/core-11350/logs/BND-002.run01.log
apollo68080db:
  schema: 1
  id: BP-BND-002
  version: 1
  in_force: true
  disputed: false
  safety: normal
  verification: documented
  harness: null
  superseded_by: null
---

# Gleiches Ziel ist Fusing, nicht Bonding

**Quellenbefund** · Core 11350

Für die Klassifikation zuerst die Zielregister vergleichen. Aktualisieren beide Befehle dasselbe Ergebnis, die konkrete Kombination bei den Fusing-Paaren prüfen.

## Quellen und Grenzen

- [02-bonding.md](../../02-bonding.md)
- [seq/BND-002.i](../../seq/BND-002.i)
- [cores/core-11350/logs/BND-002.run01.log](../../cores/core-11350/logs/BND-002.run01.log)

Die verlinkten Protokolle betreffen die jeweiligen Teiltests. Gesamtzeiten stammen aus dem Kapitel.
