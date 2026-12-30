---
title: Rundungsrichtung bei ungeraden Taps umkehren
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
- rounding
- pmulh
- MEM-942
- MEM-943
sources:
- 46-a6000-audio.md
- seq/MEM-942.i
- measurements/v5-files/MEM-942.run01.log
- seq/MEM-943.i
- measurements/v5-files/MEM-943.run01.log
apollo68080db:
  schema: 1
  id: BP-AUDIO-162
  version: 1
  in_force: true
  disputed: false
  safety: normal
  verification: documented
  harness: null
  superseded_by: null
---

# Rundungsrichtung bei ungeraden Taps umkehren

**Quellenbefund** · Core 12900

PMULH rundet nach unten. Für die ungeraden Taps den negierten Q15-Koeffizienten speichern und das hohe Produktwort subtrahieren. Beide Varianten benötigen im Ausschnitt 25 Takte. Die geprüfte Koeffizientengrenze ±32767 schließt die problematische Negation von −32768 aus.

## Quellen und Grenzen

- [46-a6000-audio.md](../../46-a6000-audio.md)
- [seq/MEM-942.i](../../seq/MEM-942.i)
- [measurements/v5-files/MEM-942.run01.log](../../measurements/v5-files/MEM-942.run01.log)
- [seq/MEM-943.i](../../seq/MEM-943.i)
- [measurements/v5-files/MEM-943.run01.log](../../measurements/v5-files/MEM-943.run01.log)

Die verlinkten Protokolle betreffen die jeweiligen Teiltests. Gesamtzeiten stammen aus dem Kapitel.
