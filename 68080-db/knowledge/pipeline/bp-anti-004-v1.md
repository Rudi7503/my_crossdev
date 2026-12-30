---
title: Zwei mehrzyklische Instruktionen auf Pipe 1 erwarten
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
- resource
- contention
- ANTI-004
sources:
- 08-antipatterns.md
- seq/ANTI-004.i
- cores/core-11350/logs/ANTI-004.run01.log
apollo68080db:
  schema: 1
  id: BP-ANTI-004
  version: 1
  in_force: true
  disputed: false
  safety: normal
  verification: documented
  harness: null
  superseded_by: null
---

# Zwei mehrzyklische Instruktionen auf Pipe 1 erwarten

**Quellenbefund** · Core 11350

Zwei mehrzyklische Befehle können dieselbe Ausführungseinheit benötigen. Eine unabhängige ALU-Operation als Kontrollfall verwenden und den Unterschied über IEP1 und IEP2 messen.

## Quellen und Grenzen

- [08-antipatterns.md](../../08-antipatterns.md)
- [seq/ANTI-004.i](../../seq/ANTI-004.i)
- [cores/core-11350/logs/ANTI-004.run01.log](../../cores/core-11350/logs/ANTI-004.run01.log)

Die verlinkten Protokolle betreffen die jeweiligen Teiltests. Gesamtzeiten stammen aus dem Kapitel.
