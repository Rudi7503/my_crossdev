---
title: Skalierte Indizes in Huffman und Dequant prüfen
type: pitfall
owner: Rudi7503
status: draft
origin: ai-assisted
basis:
- other
components:
- toolchain
applies_to:
  core: Core 12900
  os:
  - any
  board:
  - v4-unicorn
tags:
- scaled-index
- vasm
sources:
- 46-a6000-audio.md
apollo68080db:
  schema: 1
  id: BP-SAFETY-149
  version: 1
  in_force: false
  disputed: false
  safety: warning
  verification: documented
  harness: null
  superseded_by: null
---

# Skalierte Indizes in Huffman und Dequant prüfen

**Warnung** · Core 12900

Mit skalierten Indexformen ×2 und ×4 meldet der Decoder −5,7 dB und 26.980 ms. Im betroffenen Pfad den Versatz mit ADD oder LSL bilden und unskaliert adressieren. Das ist ein Befund zu diesem Build, kein allgemeines Verbot für alle Assembler.

Quelle ist der lokale Nachtrag vom 24.–25.12.2026 zu Kapitel 46. Er ist im bisherigen Git-Stand des Kapitels nicht enthalten.

## Quellen und Grenzen

- [46-a6000-audio.md](../../46-a6000-audio.md)
