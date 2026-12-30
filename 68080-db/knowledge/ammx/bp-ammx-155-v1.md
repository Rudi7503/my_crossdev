---
title: Farben der Decoder-Tabelle einordnen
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
- decoder
- width
sources:
- 40-ammx-128.md
- 41-move-family.md
- KNOWLEDGE-MAP.md
apollo68080db:
  schema: 1
  id: BP-AMMX-155
  version: 1
  in_force: true
  disputed: false
  safety: normal
  verification: documented
  harness: null
  superseded_by: null
---

# Farben der Decoder-Tabelle einordnen

**Quellenbefund** · Core 12900

Nach der lokalen Legende schließt Rot in Spalte 128 die entsprechende Breite aus. Rot markiert sind SPLATB, SPLATW, SPLATL, PACKPIX, PAND, POR, PEOR, PANDN, MULA, C2P, BSEL und LSR.Q. Ein leeres Feld belegt keine Unterstützung. Für jede Codierung unterschiedliche Muster in beiden Hälften verwenden, Zeigeränderung, Nachbarregister und Schutzbytes prüfen. Die Tabelle und Firmware verbleiben lokal.

Ergänzende Quelle ist die lokale Sammlung 68080-best-practices.md vor der Migration.

## Quellen und Grenzen

- [40-ammx-128.md](../../40-ammx-128.md)
- [41-move-family.md](../../41-move-family.md)
- [Herkunft der bisherigen Best Practices](../../KNOWLEDGE-MAP.md#bisherige-sammlung)
