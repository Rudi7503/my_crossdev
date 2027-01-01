---
title: I2C-Wartezeit für den ESP32 anpassen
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
tags: [I2C, ESP32, backoff]
sources: [../Projects/I2C-test/v4_master/v4_master.h]
apollo68080db:
  schema: 1
  id: BP-IO-203
  version: 1
  in_force: false
  disputed: false
  safety: normal
  verification: documented
  harness: null
  superseded_by: null
---

# I2C-Wartezeit für den ESP32 anpassen

Der Master beginnt vor dem Lesen bei 2000 µs. Bei Framing-Fehlern verdoppelt V4_WAIT_BACKOFF die Wartezeit bis 100000 µs und merkt sie für Folgetransaktionen. BUSY wird gesondert behandelt. Die Werte gelten für dieses Protokoll.

## Nachweis und Grenzen

[Projektquelle](../../../Projects/I2C-test/v4_master/v4_master.h), Zeilen 26–48. Quellbefund ohne bestätigten Core-Build oder neue Hardwaremessung. Die offenen Filter sind keine Zusage für andere Systeme.
