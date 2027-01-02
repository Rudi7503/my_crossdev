---
title: Harness v7 für validierte Sequenzen, v5 als historischer Vergleich
type: pitfall
owner: Rudi7503
status: reviewed
origin: ai-assisted
basis:
- other
components:
- cpu-68080
applies_to:
  core: any
  os:
  - any
  board:
  - any
tags:
- core-change
- migration
- v7
- harness
- counters
- warmup
sources:
- v7/migration/reviewed.json
- v7/migration/11350-20270102.md
- v7/migration/CORE-CHANGE.md
- v7/migration/catalog.json
- v7/migration/scalar.json
- v7/migration/README.md
- v7/release.json
- V4-OPERATIONS.md
- 09-harness.md
- ../AGENTS.md
- harness-v5.asm
apollo68080db:
  schema: 1
  id: BP-SAFETY-100
  version: 4
  in_force: true
  disputed: false
  safety: warning
  verification: documented
  harness: null
  superseded_by: null
---

# Harness v7 für validierte Sequenzen, v5 als historischer Vergleich

**Warnung** · Methodik

Nur auf der V4 Standalone mit Core 11350 und ApolloOS 9.5 gilt Harness v7 mit einer Kernkopie für die einzeln geprüften Quellstände in v7/release.json bei 92 MHz. Es gibt keine feste Obergrenze. Voraussetzung sind geprüfte Listings, bitgenauer C-Test, passende Quell- und Binärprüfsummen, wiederholte Hardwaremessungen und geprüfte Zähler. Experimentelle Messdaten sind separat abrufbar und erteilen keine Ausführungsfreigabe. Vor dem Build release.py mit der konkreten ID prüfen. Andere Quellen, geänderte Kerne und weitere Ziele benötigen eine eigene Validierung. V5 dient dem historischen Vergleich. C-Gegenprobe mit diff = 0 und PASS bleibt Pflicht.

Nach 100 Warmups unter Forbid() 100 Messungen durchführen. CCC per MOVEC mit dem Registernamen lesen. Im separaten PERF-Lauf CCC, IEP1/2/3, DCH, DCM, BPC und BPW erfassen. IPC ist die Summe der drei IEP geteilt durch CCC. Die Pipe-Anteile beziehen sich auf die IEP-Summe. Bei Nenner null bleibt die Kennzahl unbestimmt.

V4 nur für aktive Hardwarearbeit einschalten. Nach dem Nutzungsblock auch bei Abbruch RAM bereinigen, Schreibzugriffe abschließen und über das bestätigte COM4-Relais ausschalten. Bei anderweitiger Nutzung oder unklarer Zuordnung zuerst klären.

Vor jedem Core-Wechsel die skalaren Kontrollen auf dem alten und dem neuen Ziel getrennt prüfen. Der Standardrahmen setzt selbst AMMX LOAD ein. Selbst reine Integer-Sequenzen benötigen deshalb einen geeigneten Rahmen. Neue Profile übernehmen keine Freigaben aus 11350. Der Offline-Katalog umfasst 414 Quellen einschließlich der zusätzlichen Projektsequenzen. Ein Build oder eine historische ID ist kein Nachweis der Hardwarekompatibilität.

## Quellen und Grenzen

- [Core-Wechsel und Prüfumfang](../../v7/migration/CORE-CHANGE.md)
- [Buildkatalog](../../v7/migration/catalog.json)
- [Skalare Kontrollserie](../../v7/migration/scalar.json)

- [Freigabeverfahren](../../v7/migration/README.md)
- [Quellstände und Binärprüfsummen](../../v7/release.json)
- [Abschalten](../../V4-OPERATIONS.md#abschalten)

- [09-harness.md](../../09-harness.md)
- [../AGENTS.md](../../../AGENTS.md)
- [harness-v5.asm](../../harness-v5.asm)
