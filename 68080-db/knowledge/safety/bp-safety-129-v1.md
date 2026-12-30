---
title: W3-T16 braucht einen neuen Hardwarelauf
type: pitfall
owner: Rudi7503
status: reviewed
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
- touch
- invalid
- benchmark
sources:
- 38-water-touch.md
- seq-v6/W3-T16.i
apollo68080db:
  schema: 1
  id: BP-SAFETY-129
  version: 1
  in_force: false
  disputed: true
  safety: warning
  verification: documented
  harness: null
  superseded_by: null
---

# W3-T16 braucht einen neuen Hardwarelauf

**Offener Widerspruch** · Core 12900

Die alte Folge überschrieb zunächst D5 und nutzte später A6 statt A4 als zweite Quelle. Den archivierten Vergleich mit G16 verwerfen. Vor einer Bewertung die korrigierte Sequenz mit unverändertem Zeitregister neu messen. Im Spiel hatte A6 eine andere Rolle.

## Quellen und Grenzen

- [38-water-touch.md](../../38-water-touch.md)
- [seq-v6/W3-T16.i](../../seq-v6/W3-T16.i)
