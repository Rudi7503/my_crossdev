---
title: RGB565 benötigt eine eigene Referenz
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
- rgb565
- precision
sources:
- 23-rgb565-alpha.md
- cores/core-11350/golden/rgb565_alpha.log
apollo68080db:
  schema: 1
  id: BP-GRAPHICS-114
  version: 1
  in_force: true
  disputed: false
  safety: normal
  verification: documented
  harness: null
  superseded_by: null
---

# RGB565 benötigt eine eigene Referenz

**Quellenbefund** · Core 11350

Rot und Blau besitzen fünf Bits, Grün sechs. Die skalare Suite prüft diese Aufteilung. Direktes PMULA auf gepackten RGB565-Bytes würde Kanalgrenzen mischen. Kapitel 45 dokumentiert separat den Weg über entpackte Kanäle auf Core 12900.

## Quellen und Grenzen

- [23-rgb565-alpha.md](../../23-rgb565-alpha.md)
- [cores/core-11350/golden/rgb565_alpha.log](../../cores/core-11350/golden/rgb565_alpha.log)

Die verlinkten Protokolle betreffen die jeweiligen Teiltests. Gesamtzeiten stammen aus dem Kapitel.
