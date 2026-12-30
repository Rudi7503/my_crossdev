---
title: SAGA-Bandbreite unter aktiver Ausgabe messen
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
- saga
- bandwidth
- dma
sources:
- 35-saga-display-and-bandwidth.md
- log-v6/SAGA-BW-001.log
apollo68080db:
  schema: 1
  id: BP-GRAPHICS-125
  version: 1
  in_force: true
  disputed: false
  safety: normal
  verification: documented
  harness: null
  superseded_by: null
---

# SAGA-Bandbreite unter aktiver Ausgabe messen

**Quellenbefund** · Core 11350

Die Display-DMA konkurriert mit den Speicherzugriffen des Renderers. Modus, Farbtiefe, Quell- und Zielbereich sowie Bildausgabe beim Vergleich festhalten. Das Umschalten des Bildzeigers und das Erzeugen eines Bilds separat messen.

## Quellen und Grenzen

- [35-saga-display-and-bandwidth.md](../../35-saga-display-and-bandwidth.md)
- [log-v6/SAGA-BW-001.log](../../log-v6/SAGA-BW-001.log)

Die verlinkten Protokolle betreffen die jeweiligen Teiltests. Gesamtzeiten stammen aus dem Kapitel.
