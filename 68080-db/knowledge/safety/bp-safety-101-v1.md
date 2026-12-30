---
title: v5 und v6 getrennt auswerten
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
- baseline
- calibration
sources:
- 09-harness.md
- 34-complete-harness-v6-reference.md
- ../AGENTS.md
- HANDOFF.md
apollo68080db:
  schema: 1
  id: BP-SAFETY-101
  version: 1
  in_force: false
  disputed: true
  safety: warning
  verification: documented
  harness: null
  superseded_by: null
---

# v5 und v6 getrennt auswerten

**Offener Widerspruch** · Methodik

Für neue Messungen gilt weiterhin Harness v5 nach AGENTS.md. HANDOFF.md nennt v6 als Nachfolger. Historische v6-Werte mit zehn inneren Wiederholungen und eigener Baseline kennzeichnen. Rohzyklen, Nettozyklen und Kosten je Operation immer getrennt vergleichen.

## Quellen und Grenzen

- [09-harness.md](../../09-harness.md)
- [34-complete-harness-v6-reference.md](../../34-complete-harness-v6-reference.md)
- [../AGENTS.md](../../../AGENTS.md)
- [HANDOFF.md](../../HANDOFF.md)
