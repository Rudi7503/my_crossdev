---
title: Zwei kurze Datenströme beim Löschen vergleichen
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
- streaming
- prefetch
- MEM-901
- MEM-902
sources:
- 46-a6000-audio.md
- seq/MEM-901.i
- measurements/v5-files/MEM-901.run01.log
- seq/MEM-902.i
- measurements/v5-files/MEM-902.run01.log
apollo68080db:
  schema: 1
  id: BP-MEMORY-158
  version: 1
  in_force: true
  disputed: false
  safety: normal
  verification: documented
  harness: null
  superseded_by: null
---

# Zwei kurze Datenströme beim Löschen vergleichen

**Quellenbefund** · Core 12900

Acht Stores auf zwei Bereiche von je 32 Bytes liefern in beiden Anordnungen einen Median von zehn Takten. Beim Wechsel der Bereiche steigt das Maximum auf 51. Die Ursache ist offen. Der kurze Test entscheidet die Apollo-Empfehlung zu getrennten großen Schleifen nicht.

## Quellen und Grenzen

- [46-a6000-audio.md](../../46-a6000-audio.md)
- [seq/MEM-901.i](../../seq/MEM-901.i)
- [measurements/v5-files/MEM-901.run01.log](../../measurements/v5-files/MEM-901.run01.log)
- [seq/MEM-902.i](../../seq/MEM-902.i)
- [measurements/v5-files/MEM-902.run01.log](../../measurements/v5-files/MEM-902.run01.log)

Die verlinkten Protokolle betreffen die jeweiligen Teiltests. Gesamtzeiten stammen aus dem Kapitel.
