---
title: Branchless Byte-Blend mit AMMX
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
- blend
- mask
- PAT-004
sources:
- 07-patterns.md
- seq/PAT-004.i
- cores/core-11350/logs/PAT-004.run01.log
apollo68080db:
  schema: 1
  id: BP-PAT-004
  version: 1
  in_force: true
  disputed: false
  safety: normal
  verification: documented
  harness: null
  superseded_by: null
---

# Branchless Byte-Blend mit AMMX

**Quellenbefund** · Core 11350

Beim verzweigungsfreien Byte-Blend dieselbe Maske auf gemischte Vorder- und Hintergrundwerte anwenden. Die vollständig gesetzte und die leere Maske getrennt testen.

## Quellen und Grenzen

- [07-patterns.md](../../07-patterns.md)
- [seq/PAT-004.i](../../seq/PAT-004.i)
- [cores/core-11350/logs/PAT-004.run01.log](../../cores/core-11350/logs/PAT-004.run01.log)

Die verlinkten Protokolle betreffen die jeweiligen Teiltests. Gesamtzeiten stammen aus dem Kapitel.
