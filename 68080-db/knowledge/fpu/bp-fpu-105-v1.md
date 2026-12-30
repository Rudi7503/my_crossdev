---
title: FFT-Schmetterlinge ohne BFLYW
type: pitfall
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
- fft
- butterfly
sources:
- 13-fft.md
- 03-ammx.md
- ../AGENTS.md
apollo68080db:
  schema: 1
  id: BP-FPU-105
  version: 1
  in_force: true
  disputed: false
  safety: warning
  verification: documented
  harness: null
  superseded_by: null
---

# FFT-Schmetterlinge ohne BFLYW

**Warnung** · Core 11350

Für Radix 2 Real- und Imaginärteile über VPERM gruppieren und Summe und Differenz mit PADDW und PSUBW bilden. Die im FFT-Kapitel genannten Zeiten einer BFLYW-Fassung sind keine Messung dieses Ersatzpfads. Die jeweilige FFT-Größe gegen die passende Referenz prüfen.

## Quellen und Grenzen

- [13-fft.md](../../13-fft.md)
- [03-ammx.md](../../03-ammx.md)
- [../AGENTS.md](../../../AGENTS.md)
