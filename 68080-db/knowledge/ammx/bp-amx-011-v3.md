---
title: BFLYW auf Core 11350 gesperrt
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
- butterfly
- privilege
- AMX-011
- bflyw
- paddw
- psubw
sources:
- tests/butterfly/exception/range-result.txt
- tests/butterfly/README.md
- tests/butterfly/exception/function.txt
- measurements/v5-files/FFT-903.run01.log
- 03-ammx.md
- 13-fft.md
- 32-harness-v6-and-bfly.md
- 34-complete-harness-v6-reference.md
- ../AGENTS.md
- seq/AMX-011.i
apollo68080db:
  schema: 1
  id: BP-AMX-011
  version: 3
  in_force: false
  disputed: true
  safety: prohibited
  verification: documented
  harness: null
  superseded_by: null
---

# BFLYW auf Core 11350 gesperrt

**Gesperrt** · Core 11350

AMX-011 berichtet für BFLYW auf Core 11350 den Fehler 0x80000008. Kapitel 13, 32 und 34 beschreiben andere erfolgreiche Versuche. Bis Ausführungsmodus und Codierungen geklärt sind, gilt das Verbot aus AGENTS.md. Für Summe und Differenz PADDW und PSUBW verwenden. Die gleichnamige Sequenz emuliert PACKSSWB und ist kein BFLYW-Test.

Am 01.01.2027 lief FE098A1D (bflyw e1,e0,e2:e3) auf der V4 Standalone mit Core 11350 und ApolloOS 9.5 in einer ausdrücklich genehmigten Ausnahme. Nach Setzen des Apollo-Bits und mit ABI-konformer Übergabe stimmten alle acht Ergebnisse eines Testvektors mit C und PADDW/PSUBW überein. FFT-903 ergab 99-mal zwei und einmal drei Rohtakte. Die Ursache des früheren Fehlers ist ungeklärt. Die Ausnahme ist beendet. Die Sperre gilt weiter.

Am 01.01.2027 bestanden alle vier Registerformen auf der V4 Standalone mit Core 11350 und ApolloOS 9.5 den separat genehmigten Funktionstest nach Setzen des Apollo-Bits. Bei 4.259.840 Wortpaarprüfungen stimmten Summe und Differenz bitgenau mit C und PADDW/PSUBW überein. Die frühere Privilege Violation bleibt ungeklärt. Die Ausnahme ist beendet.

## Quellen und Grenzen

- [Grenzwerttest](../../tests/butterfly/exception/range-result.txt)

- [Funktionstest und Messkontext](../../tests/butterfly/README.md)
- [UART und C-Vergleich](../../tests/butterfly/exception/function.txt)
- [FFT-903](../../measurements/v5-files/FFT-903.run01.log)

- [03-ammx.md](../../03-ammx.md)
- [13-fft.md](../../13-fft.md)
- [32-harness-v6-and-bfly.md](../../32-harness-v6-and-bfly.md)
- [34-complete-harness-v6-reference.md](../../34-complete-harness-v6-reference.md)
- [../AGENTS.md](../../../AGENTS.md)
- [seq/AMX-011.i](../../seq/AMX-011.i)
