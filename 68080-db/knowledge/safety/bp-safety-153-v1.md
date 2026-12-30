---
title: Nullwerte der PMU richtig lesen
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
- cache
- counters
sources:
- 09-harness.md
- 46-a6000-audio.md
- ../AGENTS.md
apollo68080db:
  schema: 1
  id: BP-SAFETY-153
  version: 1
  in_force: true
  disputed: false
  safety: warning
  verification: documented
  harness: null
  superseded_by: null
---

# Nullwerte der PMU richtig lesen

**Warnung** · Methodik

Wenn DCH und DCM beide null liefern, ist keine Trefferquote bestimmbar. Entsprechend BPC und BPW behandeln. Eine niedrigere Zykluszahl kann trotz sinkendem IPC gewinnen. Versorgungslücken nur mit geeigneter Gegenprobe einer Ursache zuordnen.

## Quellen und Grenzen

- [09-harness.md](../../09-harness.md)
- [46-a6000-audio.md](../../46-a6000-audio.md)
- [../AGENTS.md](../../../AGENTS.md)
