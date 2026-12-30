---
title: ADPCM mit direktem Speicheroperanden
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
- overflow
- saturation
- MEM-978
- MEM-979
sources:
- 47-a6000-adpcm.md
- ../Projects/ADPCM_Decoder/tests/A6000-results.txt
- seq/MEM-978.i
- measurements/v5-files/MEM-978.run01.log
- seq/MEM-979.i
- measurements/v5-files/MEM-979.run01.log
apollo68080db:
  schema: 1
  id: BP-AUDIO-143
  version: 1
  in_force: true
  disputed: false
  safety: normal
  verification: documented
  harness: null
  superseded_by: null
---

# ADPCM mit direktem Speicheroperanden

**Quellenbefund** · Core 12900

D6 hält den Bitstrom und D7 den Index. Ohne D0 als Ladehilfe sank der Stereo-Median im Wiederholungstest von 832 auf 782. Im M/S-Pfad muss die vorzeichenbehaftete Überlaufprüfung bleiben. PADDW und PSUBW allein liefern keine Sättigung.

## Quellen und Grenzen

- [47-a6000-adpcm.md](../../47-a6000-adpcm.md)
- [../Projects/ADPCM_Decoder/tests/A6000-results.txt](../../../Projects/ADPCM_Decoder/tests/A6000-results.txt)
- [seq/MEM-978.i](../../seq/MEM-978.i)
- [measurements/v5-files/MEM-978.run01.log](../../measurements/v5-files/MEM-978.run01.log)
- [seq/MEM-979.i](../../seq/MEM-979.i)
- [measurements/v5-files/MEM-979.run01.log](../../measurements/v5-files/MEM-979.run01.log)

Die verlinkten Protokolle betreffen die jeweiligen Teiltests. Gesamtzeiten stammen aus dem Kapitel.
