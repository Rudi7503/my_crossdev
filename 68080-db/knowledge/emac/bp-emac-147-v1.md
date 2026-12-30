---
title: ACC2 und ACC3 vor Verwendung prüfen
type: pitfall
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
- accumulator
- encoding
sources:
- 46-a6000-audio.md
- KNOWLEDGE-MAP.md
apollo68080db:
  schema: 1
  id: BP-EMAC-147
  version: 1
  in_force: false
  disputed: false
  safety: warning
  verification: documented
  harness: null
  superseded_by: null
---

# ACC2 und ACC3 vor Verwendung prüfen

**Warnung** · Core 12900

Die getesteten $4Cxx-Varianten schrieben ACC0 und ACC1. Bei ACC2 und ACC3 blieben die ausgelesenen Werte null. Die bisherige Sammlung nennt auch $2036 und $2436 als erfolglose Varianten. Bei neuen Codierungen getrennte Muster je Akkumulator zurücklesen.

Quelle ist der lokale Nachtrag vom 24.–25.12.2026 zu Kapitel 46. Er ist im bisherigen Git-Stand des Kapitels nicht enthalten.

## Quellen und Grenzen

- [46-a6000-audio.md](../../46-a6000-audio.md)
- [Herkunft der bisherigen Best Practices](../../KNOWLEDGE-MAP.md#bisherige-sammlung)
