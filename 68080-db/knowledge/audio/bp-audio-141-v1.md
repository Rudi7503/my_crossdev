---
title: MP2-Tripel bei festen Adressen nachprüfen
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
- bitstream
- table
- MEM-976
- MEM-977
sources:
- 46-a6000-audio.md
- seq/MEM-976.i
- measurements/v5-files/MEM-976.run01.log
- seq/MEM-977.i
- measurements/v5-files/MEM-977.run01.log
apollo68080db:
  schema: 1
  id: BP-AUDIO-141
  version: 1
  in_force: true
  disputed: false
  safety: normal
  verification: documented
  harness: null
  superseded_by: null
---

# MP2-Tripel bei festen Adressen nachprüfen

**Quellenbefund** · Core 12900

Der erste Kandidat gewann nur drei von fünf Paaren einer Reihenfolge. Bei kontrollierten Adressen gewann die 9-Bit-Tabelle zehn von zehn Paaren mit rund 1,9 Prozent weniger Zyklen. Der Volltest schließt das Nachfüllen des Bitpuffers ein.

## Quellen und Grenzen

- [46-a6000-audio.md](../../46-a6000-audio.md)
- [seq/MEM-976.i](../../seq/MEM-976.i)
- [measurements/v5-files/MEM-976.run01.log](../../measurements/v5-files/MEM-976.run01.log)
- [seq/MEM-977.i](../../seq/MEM-977.i)
- [measurements/v5-files/MEM-977.run01.log](../../measurements/v5-files/MEM-977.run01.log)

Die verlinkten Protokolle betreffen die jeweiligen Teiltests. Gesamtzeiten stammen aus dem Kapitel.
