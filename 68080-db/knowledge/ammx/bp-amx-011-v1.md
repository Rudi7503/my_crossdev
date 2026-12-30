---
title: BFLYW auf Core 11350 gesperrt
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
- butterfly
- privilege
- AMX-011
- bflyw
- paddw
- psubw
sources:
- 03-ammx.md
- 13-fft.md
- 32-harness-v6-and-bfly.md
- 34-complete-harness-v6-reference.md
- ../AGENTS.md
- seq/AMX-011.i
apollo68080db:
  schema: 1
  id: BP-AMX-011
  version: 1
  in_force: false
  disputed: true
  safety: prohibited
  verification: documented
  harness: null
  superseded_by: null
---

# BFLYW auf Core 11350 gesperrt

**Gesperrt** · Core 11350

AMX-011 berichtet für BFLYW auf Core 11350 den Fehler 0x80000008. Kapitel 13, 32 und 34 beschreiben andere erfolgreiche Versuche. Bis Ausführungsmodus und Codierungen geklärt sind, gilt das Verbot aus AGENTS.md. Für Summe und Differenz PADDW und PSUBW verwenden. Die gleichnamige Sequenz emuliert PACKSSWB und ist kein BFLYW-Test.

## Quellen und Grenzen

- [03-ammx.md](../../03-ammx.md)
- [13-fft.md](../../13-fft.md)
- [32-harness-v6-and-bfly.md](../../32-harness-v6-and-bfly.md)
- [34-complete-harness-v6-reference.md](../../34-complete-harness-v6-reference.md)
- [../AGENTS.md](../../../AGENTS.md)
- [seq/AMX-011.i](../../seq/AMX-011.i)
