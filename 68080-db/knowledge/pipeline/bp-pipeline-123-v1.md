---
title: Nutzdaten und Busverkehr getrennt zählen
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
- bandwidth
- throughput
sources:
- 32-harness-v6-and-bfly.md
- 34-complete-harness-v6-reference.md
apollo68080db:
  schema: 1
  id: BP-PIPELINE-123
  version: 1
  in_force: true
  disputed: false
  safety: normal
  verification: documented
  harness: null
  superseded_by: null
---

# Nutzdaten und Busverkehr getrennt zählen

**Quellenbefund** · Core 11350

Für eine Kopie von N Bytes beträgt die logische Nutzlast N. Lesen und Schreiben umfassen zusammen 2N Bytes. Das ist keine Messung des externen Busverkehrs. Cacheverhalten und DMA können ihn verändern.

## Quellen und Grenzen

- [32-harness-v6-and-bfly.md](../../32-harness-v6-and-bfly.md)
- [34-complete-harness-v6-reference.md](../../34-complete-harness-v6-reference.md)
