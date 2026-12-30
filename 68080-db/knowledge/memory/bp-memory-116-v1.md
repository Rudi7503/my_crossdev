---
title: Tabelle und direkte Berechnung vergleichen
type: reference
owner: Rudi7503
status: reviewed
origin: ai-assisted
basis:
- other
components:
- cpu-68080
applies_to:
  core: any
  os:
  - any
  board:
  - any
tags:
- lookup
- cache
sources:
- 26-coding-guidelines.md
apollo68080db:
  schema: 1
  id: BP-MEMORY-116
  version: 1
  in_force: true
  disputed: false
  safety: normal
  verification: documented
  harness: null
  superseded_by: null
---

# Tabelle und direkte Berechnung vergleichen

**Quellenbefund** · Methodik

Bei datenabhängigen Tabellenzugriffen zusätzlich eine Rechenvariante bauen. Arbeitsmenge und Zugriffsmuster variieren. Die im Kapitel genannten zehn Rechentakte sind eine Faustregel und keine feste Speicherlatenz.

## Quellen und Grenzen

- [26-coding-guidelines.md](../../26-coding-guidelines.md)
