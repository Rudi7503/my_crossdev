---
title: DCT-Spiegelung gegen Positionsrauschen prüfen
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
- dct
- mirror
- MEM-974
- MEM-975
sources:
- 46-a6000-audio.md
- seq/MEM-974.i
- measurements/v5-files/MEM-974.run01.log
- seq/MEM-975.i
- measurements/v5-files/MEM-975.run01.log
apollo68080db:
  schema: 1
  id: BP-AUDIO-164
  version: 1
  in_force: true
  disputed: false
  safety: normal
  verification: documented
  harness: null
  superseded_by: null
---

# DCT-Spiegelung gegen Positionsrauschen prüfen

**Quellenbefund** · Core 12900

Bei zwei um 64 Bytes versetzten Codepositionen gewann die direkte Spiegelung 18 von 20 Paaren. Die Tickmediane blieben unverändert. Bei MP3 lagen die gemeldeten 0,082 bis 0,106 Prozent nahe dem Kontrollunterschied von 0,072 Prozent. Als Versuch behandeln.

## Quellen und Grenzen

- [46-a6000-audio.md](../../46-a6000-audio.md)
- [seq/MEM-974.i](../../seq/MEM-974.i)
- [measurements/v5-files/MEM-974.run01.log](../../measurements/v5-files/MEM-974.run01.log)
- [seq/MEM-975.i](../../seq/MEM-975.i)
- [measurements/v5-files/MEM-975.run01.log](../../measurements/v5-files/MEM-975.run01.log)

Die verlinkten Protokolle betreffen die jeweiligen Teiltests. Gesamtzeiten stammen aus dem Kapitel.
