---
title: VBL an den tatsächlichen Grafikmodus binden
type: reference
owner: Rudi7503
status: reviewed
origin: ai-assisted
basis:
- other
components:
- saga-video-isabelle
applies_to:
  core: Core 11350
  os:
  - any
  board:
  - v4-standalone
tags:
- vbl
- triple-buffering
sources:
- 36-vbl-frequencies-and-triple-buffering.md
apollo68080db:
  schema: 1
  id: BP-GRAPHICS-126
  version: 1
  in_force: true
  disputed: false
  safety: normal
  verification: documented
  harness: null
  superseded_by: null
---

# VBL an den tatsächlichen Grafikmodus binden

**Quellenbefund** · Core 11350

Im dokumentierten Test lagen der native Modus bei 49,49 Hz und Modus $02 bei 59,49 Hz. Das Bildbudget aus dem gemessenen Intervall ableiten. Bei drei Puffern zwischen angezeigtem, fertigem und gerade beschriebenem Puffer unterscheiden.

## Quellen und Grenzen

- [36-vbl-frequencies-and-triple-buffering.md](../../36-vbl-frequencies-and-triple-buffering.md)
