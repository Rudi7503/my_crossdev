---
title: Zwei unabhängige ALU-Instruktionen sind normales Superscalar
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
- dual-issue
- independent
- BND-003
sources:
- 02-bonding.md
- seq/BND-003.i
- cores/core-11350/logs/BND-003.run01.log
apollo68080db:
  schema: 1
  id: BP-BND-003
  version: 1
  in_force: true
  disputed: false
  safety: normal
  verification: documented
  harness: null
  superseded_by: null
---

# Zwei unabhängige ALU-Instruktionen sind normales Superscalar

**Quellenbefund** · Core 11350

Unabhängige ALU-Befehle können verschiedene Pipes belegen. Ein hoher IPC allein weist kein Bonding nach. Datenfluss und Vergleichsfolge dokumentieren.

## Quellen und Grenzen

- [02-bonding.md](../../02-bonding.md)
- [seq/BND-003.i](../../seq/BND-003.i)
- [cores/core-11350/logs/BND-003.run01.log](../../cores/core-11350/logs/BND-003.run01.log)

Die verlinkten Protokolle betreffen die jeweiligen Teiltests. Gesamtzeiten stammen aus dem Kapitel.
