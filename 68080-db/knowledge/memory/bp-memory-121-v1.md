---
title: Negative Nettozeit bei STR-001
type: pitfall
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
- string
- baseline
sources:
- 30-memory-string-sorting.md
- cores/core-11350/suites/str_logs/STR-001.run01.log
apollo68080db:
  schema: 1
  id: BP-MEMORY-121
  version: 1
  in_force: false
  disputed: true
  safety: warning
  verification: documented
  harness: null
  superseded_by: null
---

# Negative Nettozeit bei STR-001

**Offener Widerspruch** · Core 11350

Der Acht-Zeichen-Kern meldet vier Rohtakte und nach Baseline-Abzug minus einen Takt. Das ist keine physische Latenz. Die angegebenen 0,50 Takte pro Zeichen stammen vom Rohwert. Für kurze Kerne mehr Arbeit pro Messung bündeln.

## Quellen und Grenzen

- [30-memory-string-sorting.md](../../30-memory-string-sorting.md)
- [cores/core-11350/suites/str_logs/STR-001.run01.log](../../cores/core-11350/suites/str_logs/STR-001.run01.log)
