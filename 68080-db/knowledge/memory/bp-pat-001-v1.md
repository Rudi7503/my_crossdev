---
title: Kopierschleife mit 16 Byte pro Iteration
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
- copy
- loop
- PAT-001
sources:
- 07-patterns.md
- seq/PAT-001.i
- cores/core-11350/logs/PAT-001.run01.log
apollo68080db:
  schema: 1
  id: BP-PAT-001
  version: 1
  in_force: true
  disputed: false
  safety: normal
  verification: documented
  harness: null
  superseded_by: null
---

# Kopierschleife mit 16 Byte pro Iteration

**Quellenbefund** · Core 11350

Für den 16-Byte-Kopierkern zuerst vollständige Gruppen zählen. Bei Länge null die Schleife überspringen und 1 bis 15 Restbytes separat übertragen.

## Quellen und Grenzen

- [07-patterns.md](../../07-patterns.md)
- [seq/PAT-001.i](../../seq/PAT-001.i)
- [cores/core-11350/logs/PAT-001.run01.log](../../cores/core-11350/logs/PAT-001.run01.log)

Die verlinkten Protokolle betreffen die jeweiligen Teiltests. Gesamtzeiten stammen aus dem Kapitel.
