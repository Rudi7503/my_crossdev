---
title: NOP zwischen MOVE und abhängigem ADD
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
- nop
- adjacency
- ANTI-001
sources:
- 08-antipatterns.md
- seq/ANTI-001.i
- cores/core-11350/logs/ANTI-001.run01.log
apollo68080db:
  schema: 1
  id: BP-ANTI-001
  version: 1
  in_force: true
  disputed: false
  safety: normal
  verification: documented
  harness: null
  superseded_by: null
---

# NOP zwischen MOVE und abhängigem ADD

**Quellenbefund** · Core 11350

Ein NOP zwischen MOVE und dem abhängigen ADD unterbricht das dokumentierte Fusionspaar. Als Gegenprobe taugt die Folge, als Standardabstand nicht.

## Quellen und Grenzen

- [08-antipatterns.md](../../08-antipatterns.md)
- [seq/ANTI-001.i](../../seq/ANTI-001.i)
- [cores/core-11350/logs/ANTI-001.run01.log](../../cores/core-11350/logs/ANTI-001.run01.log)

Die verlinkten Protokolle betreffen die jeweiligen Teiltests. Gesamtzeiten stammen aus dem Kapitel.
