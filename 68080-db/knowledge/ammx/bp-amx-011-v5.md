---
title: BFLYW auf Core 11350 nur für vier Registerformen unter ApolloOS 9.5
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
- v7/migration/VECTORS.md
- v7/migration/vec7-results.md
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
  version: 5
  in_force: true
  disputed: false
  safety: warning
  verification: documented
  harness: null
  superseded_by: null
---

# BFLYW auf Core 11350 nur für vier Registerformen unter ApolloOS 9.5

Nur auf der V4 Standalone mit Core 11350 und ApolloOS 9.5 im User-Modus
bei gesetztem Apollo-Bit ($0800) und ABI-konformer Registerübergabe sind diese
vier BFLYW-Formen freigegeben (BP-AMX-011):

- `e1,e0,e2:e3` (`FE098A1D`)
- `e3,e2,e12:e13` (`FE4BA41D`)
- `e5,e0,e12:e13` (`FE4D841D`)
- `e5,e6,e12:e13` (`FE4DE41D`)

Opcode im Listing prüfen. Andere Registerbelegungen, Speicheroperanden und
andere Zielprofile bleiben gesperrt. Bei unklaren Voraussetzungen oder außerhalb
der Freigabe `paddw` und `psubw` verwenden. Der frühere Fehler `0x80000008`
ist weiterhin ungeklärt.

Die Sequenz AMX-011 emuliert PACKSSWB. Sie belegt keine BFLYW-Freigabe. Die Freigabe betrifft die Funktion. FFT-903 misst nur FE098A1D.

Am 01.01.2027 bestanden alle vier Registerformen auf der V4 Standalone mit Core 11350 und ApolloOS 9.5 den separat genehmigten Funktionstest nach Setzen des Apollo-Bits. Bei 4.259.840 Wortpaarprüfungen stimmten Summe und Differenz bitgenau mit C und PADDW/PSUBW überein. Die frühere Privilege Violation bleibt ungeklärt. Die Ausnahme ist beendet.

Am 02.01.2027 bestanden auch FFT-003, FFT-004 und FFT-006 mit diesen Opcodes jeweils 1024 Zustandsvergleiche mit C. Auf 11350 bei 92 MHz maßen wir für die vollständigen Sequenzen 17, 15 und 14 Rohtakte je Fenster in vier v7-Läufen. Die Freigabe ist auf die vier genannten Formen begrenzt.

## Quellen und Grenzen

- [BFLYW mit v7](../../v7/migration/VECTORS.md)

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
