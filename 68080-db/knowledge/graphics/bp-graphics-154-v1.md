---
title: Spielzustand und Reihenfolge kontrollieren
type: reference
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
- profiling
- gameplay
sources:
- 42-water-premix.md
- 43-water-strips.md
- 45-soft-lamp-pmula.md
- KNOWLEDGE-MAP.md
apollo68080db:
  schema: 1
  id: BP-GRAPHICS-154
  version: 1
  in_force: true
  disputed: false
  safety: normal
  verification: documented
  harness: null
  superseded_by: null
---

# Spielzustand und Reihenfolge kontrollieren

**Quellenbefund** · Methodik

Einen reproduzierbaren Eingabeverlauf aufzeichnen. Varianten im selben Programm nach Warmup in beiden Reihenfolgen prüfen. Bildintervall, DrawFrame und den einzelnen Effekt mit Mittelwert, p95 und Ausreißern erfassen. Kontrollbilder außerhalb der Messung vergleichen. Für Stunt Car Racer zuerst Darstellung, Kopie und Spielupdate trennen.

Ergänzende Quelle ist die lokale Sammlung 68080-best-practices.md vor der Migration.

## Quellen und Grenzen

- [42-water-premix.md](../../42-water-premix.md)
- [43-water-strips.md](../../43-water-strips.md)
- [45-soft-lamp-pmula.md](../../45-soft-lamp-pmula.md)
- [Herkunft der bisherigen Best Practices](../../KNOWLEDGE-MAP.md#bisherige-sammlung)
