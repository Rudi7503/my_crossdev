---
title: Wavelet-Schleifen getrennt entrollen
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
- wavelet
- lifting
sources:
- 29-wavelet-dwt.md
- cores/core-11350/suites/dwt_opt_logs/DWT-011.run01.log
- cores/core-11350/suites/dwt_opt_logs/DWT-012.run01.log
apollo68080db:
  schema: 1
  id: BP-AMMX-120
  version: 1
  in_force: true
  disputed: false
  safety: normal
  verification: documented
  harness: null
  superseded_by: null
---

# Wavelet-Schleifen getrennt entrollen

**Quellenbefund** · Core 11350

DWT-011 verschlechtert Haar von 1,00 auf 1,25 Takte je Sample. Beim CDF-5/3-Lifting sinkt der Wert mit DWT-012 leicht von etwa 2,12 auf 2,06. Für 2D-Haar zusätzlich den Zeilenabstand festhalten.

## Quellen und Grenzen

- [29-wavelet-dwt.md](../../29-wavelet-dwt.md)
- [cores/core-11350/suites/dwt_opt_logs/DWT-011.run01.log](../../cores/core-11350/suites/dwt_opt_logs/DWT-011.run01.log)
- [cores/core-11350/suites/dwt_opt_logs/DWT-012.run01.log](../../cores/core-11350/suites/dwt_opt_logs/DWT-012.run01.log)
