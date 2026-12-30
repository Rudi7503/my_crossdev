---
title: Entrollung und Datenabhängigkeiten trennen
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
- unrolling
- dependency
- ANTI-007
sources:
- 08-antipatterns.md
- seq/ANTI-007.i
- cores/core-11350/logs/ANTI-007.run01.log
apollo68080db:
  schema: 1
  id: BP-ANTI-007
  version: 1
  in_force: true
  disputed: false
  safety: normal
  verification: documented
  harness: null
  superseded_by: null
---

# Entrollung und Datenabhängigkeiten trennen

**Quellenbefund** · Core 11350

Die flache Folge aus 16 ADDQ auf D0 enthält eine durchgehende Datenabhängigkeit. Sie isoliert weder den Einfluss der Codegröße noch einen Lernmechanismus des Decoders. Unabhängige Ziele als Gegenprobe verwenden.

## Quellen und Grenzen

- [08-antipatterns.md](../../08-antipatterns.md)
- [seq/ANTI-007.i](../../seq/ANTI-007.i)
- [cores/core-11350/logs/ANTI-007.run01.log](../../cores/core-11350/logs/ANTI-007.run01.log)

Die verlinkten Protokolle betreffen die jeweiligen Teiltests. Gesamtzeiten stammen aus dem Kapitel.
