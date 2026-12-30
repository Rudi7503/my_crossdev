---
title: Adresse mit LEA erzeugen, nicht über ALU->EA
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
- address
- latency
- TIM-002
sources:
- 05-timing.md
- seq/TIM-002.i
- cores/core-11350/logs/TIM-002.run01.log
apollo68080db:
  schema: 1
  id: BP-TIM-002
  version: 1
  in_force: true
  disputed: false
  safety: normal
  verification: documented
  harness: null
  superseded_by: null
---

# Adresse mit LEA erzeugen, nicht über ALU->EA

**Quellenbefund** · Core 11350

Direkt vor einem Speicherzugriff die Adresse möglichst in der Adressrecheneinheit bilden. Den Abstand zwischen ALU-Ergebnis und erster Nutzung als Adresse variieren.

## Quellen und Grenzen

- [05-timing.md](../../05-timing.md)
- [seq/TIM-002.i](../../seq/TIM-002.i)
- [cores/core-11350/logs/TIM-002.run01.log](../../cores/core-11350/logs/TIM-002.run01.log)

Die verlinkten Protokolle betreffen die jeweiligen Teiltests. Gesamtzeiten stammen aus dem Kapitel.
