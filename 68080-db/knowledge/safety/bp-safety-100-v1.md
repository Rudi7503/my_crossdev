---
title: Harness v5 als Pflichtmessung
type: pitfall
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
- harness
- counters
- warmup
sources:
- 09-harness.md
- ../AGENTS.md
- harness-v5.asm
apollo68080db:
  schema: 1
  id: BP-SAFETY-100
  version: 1
  in_force: true
  disputed: false
  safety: warning
  verification: documented
  harness: null
  superseded_by: null
---

# Harness v5 als Pflichtmessung

**Warnung** · Methodik

Nach 100 Warmups unter Forbid() 100 Messungen durchführen. CCC per MOVEC mit dem Registernamen lesen. Im separaten PERF-Lauf CCC, IEP1/2/3, DCH, DCM, BPC und BPW erfassen. IPC ist die Summe der drei IEP geteilt durch CCC. Die Pipe-Anteile beziehen sich auf die IEP-Summe. Bei Nenner null bleibt die Kennzahl unbestimmt.

## Quellen und Grenzen

- [09-harness.md](../../09-harness.md)
- [../AGENTS.md](../../../AGENTS.md)
- [harness-v5.asm](../../harness-v5.asm)
