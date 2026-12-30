---
title: C und AMMX getrennt übersetzen
type: pitfall
owner: Rudi7503
status: reviewed
origin: ai-assisted
basis:
- other
components:
- toolchain
applies_to:
  core: any
  os:
  - any
  board:
  - any
tags:
- abi
- compiler
sources:
- 09-harness.md
- ../AGENTS.md
- KNOWLEDGE-MAP.md
apollo68080db:
  schema: 1
  id: BP-SAFETY-156
  version: 1
  in_force: true
  disputed: false
  safety: warning
  verification: documented
  harness: null
  superseded_by: null
---

# C und AMMX getrennt übersetzen

**Warnung** · Methodik

Für GCC 6.5.0 gilt das Projektverbot für -m68080 mit -O2 bei C. C mit -O2 -m68020 -m68881 -ffast-math -fomit-frame-pointer -noixemul übersetzen, AMMX mit vasm -m68080. Versionen und Linkeroptionen festhalten. Im Listing Sprungweiten, symmetrischen Stack und Erhalt von D2–D7, A2–A6 und FP2–FP7 prüfen.

Ergänzende Quelle ist die lokale Sammlung 68080-best-practices.md vor der Migration.

## Quellen und Grenzen

- [09-harness.md](../../09-harness.md)
- [../AGENTS.md](../../../AGENTS.md)
- [Herkunft der bisherigen Best Practices](../../KNOWLEDGE-MAP.md#bisherige-sammlung)
