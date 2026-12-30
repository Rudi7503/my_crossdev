---
title: Interleaving je Matrixgröße prüfen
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
- interleave
- matrix
sources:
- 28-corpus-optimizations.md
- cores/core-11350/suites/fix_opt_logs/FIX-101.run01.log
apollo68080db:
  schema: 1
  id: BP-PIPELINE-119
  version: 1
  in_force: true
  disputed: false
  safety: normal
  verification: documented
  harness: null
  superseded_by: null
---

# Interleaving je Matrixgröße prüfen

**Quellenbefund** · Core 11350

Für die 2×2-Festkommamatrix sinkt der Aufwand von 17 auf 12 Takte, bei 3×3 mit frühem Speichern von 34 auf 30. Für skalare FPU-Varianten getrennt prüfen, ob zusätzliche Teilergebnisse Register verdrängen.

## Quellen und Grenzen

- [28-corpus-optimizations.md](../../28-corpus-optimizations.md)
- [cores/core-11350/suites/fix_opt_logs/FIX-101.run01.log](../../cores/core-11350/suites/fix_opt_logs/FIX-101.run01.log)
