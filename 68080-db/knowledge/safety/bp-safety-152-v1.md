---
title: E-Register über Taskwechsel schützen
type: pitfall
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
  mode:
  - os-friendly
tags:
- task-switch
- ammx
sources:
- 47-a6000-adpcm.md
- 46-a6000-audio.md
- ../Projects/ADPCM_Decoder/tests/A6000-results.txt
apollo68080db:
  schema: 1
  id: BP-SAFETY-152
  version: 1
  in_force: true
  disputed: false
  safety: warning
  verification: documented
  harness: null
  superseded_by: null
  os_version: A6000-Testumgebung der Kapitel 46 und 47
---

# E-Register über Taskwechsel schützen

**Warnung** · Core 12900

Der ADPCM-Player initialisiert das Apollo-SR-Bit $0800 einmal pro Task vor dem ASM-Pfad. Der MP3-Bericht nennt den Bibliothekseinstieg. Beide betreffen eigene Laufzeitkontexte. Keine pauschale SR-Schreibanweisung übernehmen. Vor einer Änderung Privilegien, OS und Taskwechsel prüfen.

## Quellen und Grenzen

- [47-a6000-adpcm.md](../../47-a6000-adpcm.md)
- [46-a6000-audio.md](../../46-a6000-audio.md)
- [../Projects/ADPCM_Decoder/tests/A6000-results.txt](../../../Projects/ADPCM_Decoder/tests/A6000-results.txt)
