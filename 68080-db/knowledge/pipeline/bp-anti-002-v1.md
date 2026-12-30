---
title: 68060-Scheduling durch Einschub einer unabhängigen Instruktion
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
- scheduling
- dependency
- ANTI-002
sources:
- 08-antipatterns.md
- seq/ANTI-002.i
- cores/core-11350/logs/ANTI-002.run01.log
apollo68080db:
  schema: 1
  id: BP-ANTI-002
  version: 1
  in_force: true
  disputed: false
  safety: normal
  verification: documented
  harness: null
  superseded_by: null
---

# 68060-Scheduling durch Einschub einer unabhängigen Instruktion

**Quellenbefund** · Core 11350

Ein vom 68060 übernommener unabhängiger Zwischenbefehl kann die Paarbildung verhindern. Die unabhängige Arbeit vor oder hinter das vollständige Paar verschieben und vergleichen.

## Quellen und Grenzen

- [08-antipatterns.md](../../08-antipatterns.md)
- [seq/ANTI-002.i](../../seq/ANTI-002.i)
- [cores/core-11350/logs/ANTI-002.run01.log](../../cores/core-11350/logs/ANTI-002.run01.log)

Die verlinkten Protokolle betreffen die jeweiligen Teiltests. Gesamtzeiten stammen aus dem Kapitel.
