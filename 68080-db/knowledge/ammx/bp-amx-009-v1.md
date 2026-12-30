---
title: PAVGB und die abweichende Zuordnung von AMX-009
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
- average
- rounding
- AMX-009
- pavgb
sources:
- 03-ammx.md
- seq/AMX-009.i
apollo68080db:
  schema: 1
  id: BP-AMX-009
  version: 1
  in_force: false
  disputed: true
  safety: warning
  verification: documented
  harness: null
  superseded_by: null
---

# PAVGB und die abweichende Zuordnung von AMX-009

**Offener Widerspruch** · Core 11350

PAVGB bildet acht Byte-Mittelwerte. Gerade und ungerade Summen prüfen, damit die Rundung des Halbpixelpfads zur Codec-Referenz passt. Die Überschrift AMX-009 kollidiert mit der gleichnamigen skalaren Maximum-Sequenz. Deren Logs belegen PAVGB nicht.

## Quellen und Grenzen

- [03-ammx.md](../../03-ammx.md)
- [seq/AMX-009.i](../../seq/AMX-009.i)
