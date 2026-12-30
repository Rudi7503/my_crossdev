---
title: MP2 vor der Multiplikation zentrieren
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
- dequantization
- bounds
- MEM-916
- MEM-917
sources:
- 46-a6000-audio.md
- seq/MEM-916.i
- measurements/v5-files/MEM-916.run01.log
- seq/MEM-917.i
- measurements/v5-files/MEM-917.run01.log
apollo68080db:
  schema: 1
  id: BP-AUDIO-160
  version: 1
  in_force: true
  disputed: false
  safety: normal
  verification: documented
  harness: null
  superseded_by: null
---

# MP2 vor der Multiplikation zentrieren

**Quellenbefund** · Core 12900

Für ungerades L ist 2x + 1 − L gleich 2(x − floor(L/2)). Nach Zentrierung genügt eine Verschiebung um 13 statt 14 Bit. Der größte Betrag war 1.908.874.352 bei 64 Skalen und 17 Quantisierern. Neue Tabellen erfordern eine neue Bereichsprüfung.

## Quellen und Grenzen

- [46-a6000-audio.md](../../46-a6000-audio.md)
- [seq/MEM-916.i](../../seq/MEM-916.i)
- [measurements/v5-files/MEM-916.run01.log](../../measurements/v5-files/MEM-916.run01.log)
- [seq/MEM-917.i](../../seq/MEM-917.i)
- [measurements/v5-files/MEM-917.run01.log](../../measurements/v5-files/MEM-917.run01.log)

Die verlinkten Protokolle betreffen die jeweiligen Teiltests. Gesamtzeiten stammen aus dem Kapitel.
