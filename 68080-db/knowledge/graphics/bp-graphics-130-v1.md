---
title: W4 spart Quelldaten ohne gesicherten Zeitgewinn
type: reference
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
- texture
- reuse
sources:
- 39-water-reuse.md
- log-v6/W4-REUSE.run01.log
apollo68080db:
  schema: 1
  id: BP-GRAPHICS-130
  version: 1
  in_force: true
  disputed: false
  safety: normal
  verification: documented
  harness: null
  superseded_by: null
---

# W4 spart Quelldaten ohne gesicherten Zeitgewinn

**Quellenbefund** · Core 12900

Bei fünf vollen Perioden sinkt das theoretische Lesevolumen der beiden Schichten von 5.120 auf 512 Bytes. Im Lauf A benötigt REUSE trotzdem 8,5147 statt 8,4361 ms. Die individuellen Hintergründe bleiben pro Zielblock zu bearbeiten.

## Quellen und Grenzen

- [39-water-reuse.md](../../39-water-reuse.md)
- [log-v6/W4-REUSE.run01.log](../../log-v6/W4-REUSE.run01.log)

Die verlinkten Protokolle betreffen die jeweiligen Teiltests. Gesamtzeiten stammen aus dem Kapitel.
