---
title: Zwei MACL mit verschiedenen Akkumulatoren
type: reference
owner: Rudi7503
status: draft
origin: ai-assisted
basis:
- other
components:
- cpu-68080
applies_to:
  core: Core 12900
  os:
  - any
  board:
  - v4-unicorn
tags:
- dual-issue
- macl
sources:
- 46-a6000-audio.md
apollo68080db:
  schema: 1
  id: BP-EMAC-145
  version: 1
  in_force: false
  disputed: false
  safety: normal
  verification: documented
  harness: null
  superseded_by: null
---

# Zwei MACL mit verschiedenen Akkumulatoren

**Entwurf** · Core 12900

Die Mikro-PMU vom 24.12. meldet rund einen Takt für das Paar mit ACC0 und ACC1. Ein zusammengefasster Quad-Load neben Register-MACL erreicht IPC 3,07. Der reale Fensterpfad mit zusätzlichen Loads wurde dennoch langsamer. Nur die geprüften Operandenformen vergleichen.

Quelle ist der lokale Nachtrag vom 24.–25.12.2026 zu Kapitel 46. Er ist im bisherigen Git-Stand des Kapitels nicht enthalten.

## Quellen und Grenzen

- [46-a6000-audio.md](../../46-a6000-audio.md)
