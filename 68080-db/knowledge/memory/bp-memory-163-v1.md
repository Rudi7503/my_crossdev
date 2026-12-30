---
title: Ringzeile im Acht-Byte-Raster schreiben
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
- alignment
- stores
- MEM-954
- MEM-955
sources:
- 46-a6000-audio.md
- seq/MEM-954.i
- measurements/v5-files/MEM-954.run01.log
- seq/MEM-955.i
- measurements/v5-files/MEM-955.run01.log
apollo68080db:
  schema: 1
  id: BP-MEMORY-163
  version: 1
  in_force: true
  disputed: false
  safety: normal
  verification: documented
  harness: null
  superseded_by: null
---

# Ringzeile im Acht-Byte-Raster schreiben

**Quellenbefund** · Core 12900

Die Stores sinken von 45 auf 42 Takte. Im Volltest spart MP3 mit der geänderten Ringverwaltung 0,30 bis 0,38 Prozent. Alle 819.200 geprüften Wörter stimmen mit C überein. Aus dem Store-Ausschnitt allein folgt dieser Gesamtgewinn nicht.

## Quellen und Grenzen

- [46-a6000-audio.md](../../46-a6000-audio.md)
- [seq/MEM-954.i](../../seq/MEM-954.i)
- [measurements/v5-files/MEM-954.run01.log](../../measurements/v5-files/MEM-954.run01.log)
- [seq/MEM-955.i](../../seq/MEM-955.i)
- [measurements/v5-files/MEM-955.run01.log](../../measurements/v5-files/MEM-955.run01.log)

Die verlinkten Protokolle betreffen die jeweiligen Teiltests. Gesamtzeiten stammen aus dem Kapitel.
