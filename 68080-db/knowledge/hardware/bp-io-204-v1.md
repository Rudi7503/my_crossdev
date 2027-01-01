---
title: BT-Joy protokolliert Tastenwechsel
type: example
owner: Rudi7503
status: draft
origin: ai-assisted
basis: [source-code]
components: [hardware]
applies_to:
  core: any
  os: [any]
  board: [any]
  mode: [any]
tags: [BT-Joy, joystick, debug]
sources: [../Projects/BT-Joy/v4_master/v4_debug.c]
apollo68080db:
  schema: 1
  id: BP-IO-204
  version: 1
  in_force: false
  disputed: false
  safety: normal
  verification: documented
  harness: null
  superseded_by: null
---

# BT-Joy protokolliert Tastenwechsel

In v4_dbg_input zuerst den vorherigen Eingabestatus in eine lokale Kopie retten. Erst dann s_in_alt aktualisieren und die Differenz zur Kopie bilden. Sonst bleibt der Vergleich ohne Änderung. Das erklärt fehlende Tastenmeldungen. Die Ursache des MUI-Absturzes bleibt offen.

## Nachweis und Grenzen

[Projektquelle](../../../Projects/BT-Joy/v4_master/v4_debug.c), Zeilen 867–872. Quellbefund ohne bestätigten Core-Build oder neue Hardwaremessung. Die offenen Filter sind keine Zusage für andere Systeme.
