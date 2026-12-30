---
title: Baumlayout vor dem Schleifenvergleich festlegen
type: reference
owner: Rudi7503
status: reviewed
origin: ai-assisted
basis:
- other
components:
- cpu-68080
applies_to:
  core: Core 11350
  os:
  - any
  board:
  - v4-standalone
tags:
- search
- bst
- eytzinger
sources:
- 31-branchless-bst.md
- cores/core-11350/suites_v6/bst_v6_logs/BST-002.run01.log
- cores/core-11350/suites_v6/bst_v6_logs/BST-006.run01.log
apollo68080db:
  schema: 1
  id: BP-PIPELINE-122
  version: 1
  in_force: true
  disputed: false
  safety: normal
  verification: documented
  harness: null
  superseded_by: null
---

# Baumlayout vor dem Schleifenvergleich festlegen

**Quellenbefund** · Core 11350

Im v6-Vergleich benötigt BST-002 mit Basisversatz 5,5 Takte je Ebene. BST-006 erreicht 2,5 bei implizitem Eytzinger-Layout. Vor einer Übernahme Aufbaukosten, Suchrichtung und die Codierung des skalierten Index prüfen.

## Quellen und Grenzen

- [31-branchless-bst.md](../../31-branchless-bst.md)
- [cores/core-11350/suites_v6/bst_v6_logs/BST-002.run01.log](../../cores/core-11350/suites_v6/bst_v6_logs/BST-002.run01.log)
- [cores/core-11350/suites_v6/bst_v6_logs/BST-006.run01.log](../../cores/core-11350/suites_v6/bst_v6_logs/BST-006.run01.log)
