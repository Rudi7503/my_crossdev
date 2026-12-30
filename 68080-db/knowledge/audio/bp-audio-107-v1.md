---
title: Overlap-Add und vollständige IMDCT auseinanderhalten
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
- imdct
- overlap
- DCT-009
sources:
- 15-mdct.md
- 28-corpus-optimizations.md
- seq/DCT-009.i
- cores/core-11350/logs/DCT-009.run01.log
- cores/core-11350/suites/dsp_opt_logs/DCT-109.run01.log
apollo68080db:
  schema: 1
  id: BP-AUDIO-107
  version: 1
  in_force: true
  disputed: false
  safety: normal
  verification: documented
  harness: null
  superseded_by: null
---

# Overlap-Add und vollständige IMDCT auseinanderhalten

**Quellenbefund** · Core 11350

DCT-009 meldet 23 Rohtakte und nach Abzug von fünf Takten 18 für 18 Samples. Die vollständige gefensterte IMDCT samt Überlappung benötigt laut Projektlauf 795 Takte. Vor einem Vergleich mit DCT-109 die Baseline vereinheitlichen.

## Quellen und Grenzen

- [15-mdct.md](../../15-mdct.md)
- [28-corpus-optimizations.md](../../28-corpus-optimizations.md)
- [seq/DCT-009.i](../../seq/DCT-009.i)
- [cores/core-11350/logs/DCT-009.run01.log](../../cores/core-11350/logs/DCT-009.run01.log)

Die verlinkten Protokolle betreffen die jeweiligen Teiltests. Gesamtzeiten stammen aus dem Kapitel.
- [cores/core-11350/suites/dsp_opt_logs/DCT-109.run01.log](../../cores/core-11350/suites/dsp_opt_logs/DCT-109.run01.log)
