---
title: W2 tauscht Speicher gegen weniger Umwandlungen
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
- texture
sources:
- 37-water-ammx.md
- log-v6/W2-G16.run01.log
- log-v6/W2-P16.run01.log
apollo68080db:
  schema: 1
  id: BP-GRAPHICS-127
  version: 1
  in_force: true
  disputed: false
  safety: normal
  verification: documented
  harness: null
  superseded_by: null
---

# W2 tauscht Speicher gegen weniger Umwandlungen

**Quellenbefund** · Core 12900

W2 entpackt zwei 256×256-Texturen vorab in 32-Bit-Puffer. Das kostet 524.416 zusätzliche Bytes einschließlich Reserve. Im Fischvergleich fällt DrawFrame von 14,5985 auf 13,3282 ms bei gleicher Bildrate.

## Quellen und Grenzen

- [37-water-ammx.md](../../37-water-ammx.md)
- [log-v6/W2-G16.run01.log](../../log-v6/W2-G16.run01.log)
- [log-v6/W2-P16.run01.log](../../log-v6/W2-P16.run01.log)

Die verlinkten Protokolle betreffen die jeweiligen Teiltests. Gesamtzeiten stammen aus dem Kapitel.
