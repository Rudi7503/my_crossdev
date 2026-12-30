---
title: MOVE32 kopiert in den geprüften Formen 16 Bytes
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
tags:
- move32
- stride
sources:
- 41-move-family.md
- log-v6/MF-M32.run01.log
- log-v6/MF-R32.run01.log
apollo68080db:
  schema: 1
  id: BP-MEMORY-132
  version: 1
  in_force: true
  disputed: false
  safety: warning
  verification: documented
  harness: null
  superseded_by: null
---

# MOVE32 kopiert in den geprüften Formen 16 Bytes

**Warnung** · Core 12900

Je 1.024 Adresskombinationen ergaben bei MOVE8, MOVE16 und MOVE32 die Breiten 8, 16 und 16 Bytes. Auch die Zeiger stiegen entsprechend. Eine Schleifenrechnung mit 32 Bytes würde bei der letzten Codierung die Hälfte auslassen.

## Quellen und Grenzen

- [41-move-family.md](../../41-move-family.md)
- [log-v6/MF-M32.run01.log](../../log-v6/MF-M32.run01.log)
- [log-v6/MF-R32.run01.log](../../log-v6/MF-R32.run01.log)

Die verlinkten Protokolle betreffen die jeweiligen Teiltests. Gesamtzeiten stammen aus dem Kapitel.
