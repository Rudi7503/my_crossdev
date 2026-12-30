---
title: W6 kombiniert direkten Zugriff und geteilte Oberfläche
type: reference
owner: Rudi7503
status: reviewed
origin: ai-assisted
basis:
- other
components:
- cpu-68080
applies_to:
  core: Core 12900
  os:
  - any
  board:
  - v4-unicorn
tags:
- water
- strips
sources:
- 43-water-strips.md
- log-v6/W6-SPLIT.run01.log
apollo68080db:
  schema: 1
  id: BP-GRAPHICS-134
  version: 1
  in_force: true
  disputed: false
  safety: normal
  verification: documented
  harness: null
  superseded_by: null
---

# W6 kombiniert direkten Zugriff und geteilte Oberfläche

**Quellenbefund** · Core 12900

Modus 5 senkt DrawWater von 6,4827 auf 6,1783 ms. Die zeilenweise Variante 7 benötigt 6,6306 ms. Der isolierte SPLIT-Gewinn von 26,3 Prozent betrifft nur den Oberflächenabschnitt.

## Quellen und Grenzen

- [43-water-strips.md](../../43-water-strips.md)
- [log-v6/W6-SPLIT.run01.log](../../log-v6/W6-SPLIT.run01.log)

Die verlinkten Protokolle betreffen die jeweiligen Teiltests. Gesamtzeiten stammen aus dem Kapitel.
