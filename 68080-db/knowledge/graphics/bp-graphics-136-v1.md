---
title: PMULA nach dem Entpacken von RGB565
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
- lamp
- pmula
- rgb565
sources:
- 45-soft-lamp-pmula.md
- 23-rgb565-alpha.md
- log-v6/LAMP-PMULA.run01.log
apollo68080db:
  schema: 1
  id: BP-GRAPHICS-136
  version: 1
  in_force: true
  disputed: false
  safety: normal
  verification: documented
  harness: null
  superseded_by: null
---

# PMULA nach dem Entpacken von RGB565

**Quellenbefund** · Core 12900

Kanäle durch Bitreplikation erweitern, nach der Multiplikation abschneiden und die Faktoren 0 und 255 separat nachbilden. Die C-Gegenprobe umfasst 16.384 Pixel und alle Faktoren. Die weiche und gestufte Maske unterscheiden sich optisch.

## Quellen und Grenzen

- [45-soft-lamp-pmula.md](../../45-soft-lamp-pmula.md)
- [23-rgb565-alpha.md](../../23-rgb565-alpha.md)
- [log-v6/LAMP-PMULA.run01.log](../../log-v6/LAMP-PMULA.run01.log)

Die verlinkten Protokolle betreffen die jeweiligen Teiltests. Gesamtzeiten stammen aus dem Kapitel.
