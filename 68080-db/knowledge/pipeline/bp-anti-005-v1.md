---
title: Unausgerichtete Long-Writes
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
- misalignment
- store
- ANTI-005
sources:
- 08-antipatterns.md
- seq/ANTI-005.i
- cores/core-11350/logs/ANTI-005.run01.log
apollo68080db:
  schema: 1
  id: BP-ANTI-005
  version: 1
  in_force: true
  disputed: false
  safety: normal
  verification: documented
  harness: null
  superseded_by: null
---

# Unausgerichtete Long-Writes

**Quellenbefund** · Core 11350

Eine verschobene Zieladresse kann Long-Schreibzugriffe über Blockgrenzen verteilen. Verschiedene Startadressen mit gleicher Nutzlast durchmessen.

## Quellen und Grenzen

- [08-antipatterns.md](../../08-antipatterns.md)
- [seq/ANTI-005.i](../../seq/ANTI-005.i)
- [cores/core-11350/logs/ANTI-005.run01.log](../../cores/core-11350/logs/ANTI-005.run01.log)

Die verlinkten Protokolle betreffen die jeweiligen Teiltests. Gesamtzeiten stammen aus dem Kapitel.
