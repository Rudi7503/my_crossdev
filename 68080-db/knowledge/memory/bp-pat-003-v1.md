---
title: Zeiger in der EA-Einheit fortschreiben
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
- pointer
- increment
- PAT-003
sources:
- 07-patterns.md
- seq/PAT-003.i
- cores/core-11350/logs/PAT-003.run01.log
apollo68080db:
  schema: 1
  id: BP-PAT-003
  version: 1
  in_force: true
  disputed: false
  safety: normal
  verification: documented
  harness: null
  superseded_by: null
---

# Zeiger in der EA-Einheit fortschreiben

**Quellenbefund** · Core 11350

Die Zeigerfortschaltung dem Adresspfad zuordnen. Bei Postinkrement die tatsächliche Breite jedes Zugriffs mit dem erwarteten Endzeiger vergleichen.

## Quellen und Grenzen

- [07-patterns.md](../../07-patterns.md)
- [seq/PAT-003.i](../../seq/PAT-003.i)
- [cores/core-11350/logs/PAT-003.run01.log](../../cores/core-11350/logs/PAT-003.run01.log)

Die verlinkten Protokolle betreffen die jeweiligen Teiltests. Gesamtzeiten stammen aus dem Kapitel.
