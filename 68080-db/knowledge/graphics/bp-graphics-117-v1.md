---
title: Nullblöcke nur bei teurer Zielarbeit überspringen
type: reference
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
- hurrican
- transparency
sources:
- 27-hurrican-blitting.md
- log-v6/HUR-057.log
- log-v6/HUR-060.log
apollo68080db:
  schema: 1
  id: BP-GRAPHICS-117
  version: 1
  in_force: true
  disputed: false
  safety: normal
  verification: documented
  harness: null
  superseded_by: null
---

# Nullblöcke nur bei teurer Zielarbeit überspringen

**Quellenbefund** · Core 11350

HUR-060 verlor beim BlitKey gegen direktes STOREILM. Bei BlitAdd vermied HUR-057 für leere Acht-Pixel-Gruppen das Lesen und Schreiben des Ziels. Die Verteilung leerer Gruppen im realen Level mitmessen.

## Quellen und Grenzen

- [27-hurrican-blitting.md](../../27-hurrican-blitting.md)
- [log-v6/HUR-057.log](../../log-v6/HUR-057.log)
- [log-v6/HUR-060.log](../../log-v6/HUR-060.log)
