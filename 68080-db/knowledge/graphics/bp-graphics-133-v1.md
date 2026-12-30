---
title: W5a mischt die Wasserphase vorab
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
- premix
- texture
sources:
- 42-water-premix.md
- log-v6/W5-MIX.run01.log
apollo68080db:
  schema: 1
  id: BP-GRAPHICS-133
  version: 1
  in_force: true
  disputed: false
  safety: normal
  verification: documented
  harness: null
  superseded_by: null
---

# W5a mischt die Wasserphase vorab

**Quellenbefund** · Core 12900

Im Vergleich a sinkt die Wasserzeit von 8,3598 auf 6,4059 ms. Beide Varianten bestehen je 7.168 Fälle einschließlich 128 Phasen gegen die RGB565-Referenz. Bei dynamischen Texturen auch die Aktualisierungskosten einrechnen.

## Quellen und Grenzen

- [42-water-premix.md](../../42-water-premix.md)
- [log-v6/W5-MIX.run01.log](../../log-v6/W5-MIX.run01.log)

Die verlinkten Protokolle betreffen die jeweiligen Teiltests. Gesamtzeiten stammen aus dem Kapitel.
