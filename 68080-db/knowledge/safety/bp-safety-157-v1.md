---
title: V4 und A6000 vor dem Test unterscheiden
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
- hardware
- deployment
sources:
- 47-a6000-adpcm.md
- ../Projects/ADPCM_Decoder/tests/A6000-results.txt
- KNOWLEDGE-MAP.md
apollo68080db:
  schema: 1
  id: BP-SAFETY-157
  version: 1
  in_force: true
  disputed: false
  safety: warning
  verification: documented
  harness: null
  superseded_by: null
---

# V4 und A6000 vor dem Test unterscheiden

**Warnung** · Core 12900

Die vorhandenen Profile unterscheiden V4 Standalone und UniCorn. Für A6000-Läufe mit Core 12900 sind 99 MHz eine zu prüfende Annahme. Identität und Takt vor Ort erfassen. Dateien nach ApolloExplorer-Transfer zurücklesen. Für amiagent (Port 7846) Zugangsdaten lokal halten. Die lokalen Adressen und die Relaiszuordnung vor Nutzung im Betriebsprofil prüfen. Neustartbedingungen angleichen und den externen Wiederherstellungsweg nur nach Freigabe verwenden.

Ergänzende Quelle ist die lokale Sammlung 68080-best-practices.md vor der Migration.

## Quellen und Grenzen

- [47-a6000-adpcm.md](../../47-a6000-adpcm.md)
- [../Projects/ADPCM_Decoder/tests/A6000-results.txt](../../../Projects/ADPCM_Decoder/tests/A6000-results.txt)
- [Herkunft der bisherigen Best Practices](../../KNOWLEDGE-MAP.md#bisherige-sammlung)
