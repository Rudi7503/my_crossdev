---
title: PAVGB und PADDUSB ändern acht Bytes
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
- ammx128
- vector
- width
sources:
- 40-ammx-128.md
- log-v6/V128-DUAL.run01.log
- KNOWLEDGE-MAP.md
apollo68080db:
  schema: 1
  id: BP-AMMX-131
  version: 1
  in_force: true
  disputed: false
  safety: normal
  verification: documented
  harness: null
  superseded_by: null
---

# PAVGB und PADDUSB ändern acht Bytes

**Quellenbefund** · Core 12900

Das Ziel E4 änderte sich, E5 blieb erhalten. Postinkrement betrug acht Bytes. Das Suffix .q erzeugte dieselben Maschinenwörter. Zwei getrennte Hälften lieferten in jeweils 1.024 Fällen korrekte 16 Bytes. Für PMULA und PMULL/MULLW hält die bisherige Hurrican-Sammlung ebenfalls 64 Bit je geprüfter Codierung fest. MOVE16 belegt nur die Transferbreite.

## Quellen und Grenzen

- [40-ammx-128.md](../../40-ammx-128.md)
- [log-v6/V128-DUAL.run01.log](../../log-v6/V128-DUAL.run01.log)

Die verlinkten Protokolle betreffen die jeweiligen Teiltests. Gesamtzeiten stammen aus dem Kapitel.
- [Herkunft der bisherigen Best Practices](../../KNOWLEDGE-MAP.md#bisherige-sammlung)
