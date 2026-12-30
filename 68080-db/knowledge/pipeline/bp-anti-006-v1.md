---
title: TOUCH unmittelbar vor dem Load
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
- prefetch
- late
- ANTI-006
sources:
- 08-antipatterns.md
- seq/ANTI-006.i
- cores/core-11350/logs/ANTI-006.run01.log
apollo68080db:
  schema: 1
  id: BP-ANTI-006
  version: 1
  in_force: true
  disputed: false
  safety: normal
  verification: documented
  harness: null
  superseded_by: null
---

# TOUCH unmittelbar vor dem Load

**Quellenbefund** · Core 11350

Ein TOUCH unmittelbar vor dem benötigten Load gibt dem Vorladen kaum Zeit. Ohne TOUCH und mit größerem Vorlauf getrennt testen.

## Quellen und Grenzen

- [08-antipatterns.md](../../08-antipatterns.md)
- [seq/ANTI-006.i](../../seq/ANTI-006.i)
- [cores/core-11350/logs/ANTI-006.run01.log](../../cores/core-11350/logs/ANTI-006.run01.log)

Die verlinkten Protokolle betreffen die jeweiligen Teiltests. Gesamtzeiten stammen aus dem Kapitel.
