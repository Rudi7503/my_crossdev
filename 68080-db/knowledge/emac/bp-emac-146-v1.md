---
title: Akkumulatoren unmittelbar nacheinander lesen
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
- movec
- scheduling
sources:
- 46-a6000-audio.md
apollo68080db:
  schema: 1
  id: BP-EMAC-146
  version: 1
  in_force: false
  disputed: false
  safety: normal
  verification: documented
  harness: null
  superseded_by: null
---

# Akkumulatoren unmittelbar nacheinander lesen

**Entwurf** · Core 12900

Zwei MOVEC benötigen im beschriebenen Test 1,99 Takte. Ein eingeschobenes MOVEA.L erhöht den Wert auf 2,99. ADDA.W für den Zeigerversatz 504 verursachte im 16-Tap-Pfad dagegen keine zusätzlichen Takte. Das ist eine Differenz im Ablauf und keine allgemeine Null-Latenz.

Quelle ist der lokale Nachtrag vom 24.–25.12.2026 zu Kapitel 46. Er ist im bisherigen Git-Stand des Kapitels nicht enthalten.

## Quellen und Grenzen

- [46-a6000-audio.md](../../46-a6000-audio.md)
