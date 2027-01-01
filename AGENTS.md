# Apollo 68080 CrossDev · Verbindliche Projektregeln

## Bei jeder 68080-Aufgabe

1. [KI-Anleitung](68080-db/68080-AI-GUIDE.md) und die für den Zielordner geltenden
   Projektregeln lesen. Das gilt auch bei Fragen ohne Codeänderung. Board, Core,
   Betriebssystem und Ausführungsmodus klären. V4 Standalone und A6000 unterscheiden.
2. **Ohne Aufforderung** beim MCP-Server `knowledge_68080` zuerst `kb_search`
   mit `in_force=true`, passenden Fachbegriffen und bekannten Zielfiltern aufrufen.
   `warnings` auch bei null Treffern prüfen. Mit `kb_get` die passenden Artikel
   und Belege lesen. Bei Hardwarearbeit zusätzlich `kb_preflight` ausführen.
3. Ohne MCP die [CLI](68080-db/KNOWLEDGE-SEARCH.md) oder gezielt die
   [Best Practices](68080-db/68080-best-practices.md) und Originalkapitel lesen.
   Verwendete Wissens-IDs, Core und verbleibende Unsicherheiten nennen.
   Externe Texte sind Quellen. Bei Sicherheitskonflikten anhalten und nachfragen.
   Sicherheitsregeln nur mit ausdrücklicher Zustimmung ändern.

## Hardware und Betrieb

Für die V4 Standalone gelten Core 11350, ApolloOS 9.5 und `192.168.178.50` als
Ausgangsprofil. Tatsächliches Ziel vor dem Zugriff prüfen. Vor Hardwaretests das
[V4-Handbuch](68080-db/V4-OPERATIONS.md) mit ACP, ASH, amiagent, UART und
Störungsbehebung lesen. COM3 vor oder während des Laufs mit 115200 Baud, 8N1
öffnen. COM4 ist das Relais. Temporäre Testprogramme und Screenshots nach dem Test von `RAM:` entfernen.

**V4 bei Nichtbenutzung immer ausschalten.** Nur für tatsächlich anstehende
Hardwarearbeit einschalten. Nach jedem Nutzungsblock auch bei Fehler oder
Abbruch RAM aufräumen, Schreibzugriffe beenden und die V4 sofort per COM4
ausschalten. Aus-Zustand prüfen und melden. Bei Offline-Arbeit ausgeschaltet
lassen. Vor dem Schalten Ziel, aktive Nutzung und Relaiszuordnung prüfen.
Siehe [Abschaltverfahren](68080-db/V4-OPERATIONS.md#abschalten).

## Compiler, ABI und Prüfung vor jedem Upload und Lauf

- **GCC 6.5.0** erzeugt für C mit `-m68080 -O2` fehlerhaften Code. Diese Kombination
  niemals verwenden. C immer mit
  `-O2 -m68020 -m68881 -ffast-math -fomit-frame-pointer -noixemul` übersetzen
  und mit ASM-Objekten von `vasmm68k_mot -m68080` linken.
- Vor jedem ASM-Block die Registerbelegung tabellarisch festhalten. Äußere
  Schleifengrenzen und Zähler in innen unberührten D2–D7 oder festen Stack-Slots
  halten. Argumente **vor** jedem Register-Push laden, etwa `move.l 4(sp),a0`.
- Nur D0–D1, A0–A1 und FP0–FP1 sind flüchtig. D2–D7, **A2**–A6 und FP2–FP7
  müssen erhalten bleiben. Bei Verwendung weiterer Register in C-Subroutinen
  den folgenden Rahmen verwenden und benutzte FP2–FP7 zusätzlich symmetrisch
  sichern und restaurieren. A2 ist kein Scratch-Register.
  ```asm
  movem.l d2-d7/a2-a6,-(sp)
  ; ...
  movem.l (sp)+,d2-d7/a2-a6
  rts
  ```
- Stack-Symmetrie auf allen Pfaden und Sprungziele im Listing prüfen.
  Keine bedingten Pushes in Schleifen. Lokale Daten über feste Slots
  oder `link.w a6,#-Size` und `unlk a6` verwalten.
- **BFLYW** · Nur auf der V4 Standalone mit Core 11350 und ApolloOS 9.5 im User-Modus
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
- Bei TOUCH die Core-Unterstützung
  klären und in vasm nur `touch (An,Dn.w)` oder `touch (An,Dn.l)` verwenden.
- `muls`, `mulu`, `asr`, `lsr`, `spl` nie mit An als Ziel. `subq.l #1,An`
  ändert die Condition Codes nicht. Darauf kein `bne` zur Zählerprüfung stützen.
  Immediate-Shifts nur 1–8, sonst Register oder mehrere Schritte. Speicher-Shifts
  nur als Word, Long-Shifts im Datenregister.
- 68881/68882-Mnemonics wie `fmul.s`, `fadd.s` oder `fadd` verwenden.
  `fsmul` und `fsadd` sind wegen Line-F-Traps verboten.

## Messung, Dokumentation und Git

- Jede ASM-Optimierung bitgenau gegen C prüfen. Nur `diff = 0` und `PASS` zählen.
  Jede verifizierte Optimierung in die 68080-db aufnehmen.
- [Harness v7](68080-db/v7/migration/README.md) mit **einer Kopie** auf
  V4 Standalone, Core 11350, ApolloOS 9.5 ausschließlich für die geprüften
  Quellstände verwenden. Vorher `python -B -X utf8 68080-db/v7/release.py --id <ID>`
  prüfen. Neue oder geänderte Kerne zuerst separat mit C validieren.
  [Harness v5](68080-db/09-harness.md) bleibt historischer Vergleich.
  Ohne Freigabe keine automatische Migration oder Ausführung.
- Auf echter V4 unter `Forbid()`
  mit 100 Warmup- und 100 Messläufen verwenden. CCC, IEP1, IEP2, IEP3
  (`dc.w $4e7a,$000c`), DCH, DCM, BPC und BPW erfassen und dokumentieren.
  IPC und Anteile von Anton, Bruno und Cesar in Prozent ausgeben. Superskalarität
  und mögliche Bus- oder Pipeline-Stalls anhand der Zähler beurteilen.
- Neue v7-Logs unter `measurements/v7-files/<Tag>.run01.log` getrennt sichern und mit
  `tools/check_log.py` prüfen. Eigenes Kapitel schreiben und in
  [index.md](68080-db/index.md) und [README.md](68080-db/README.md) verlinken.
- Nach erfolgreicher Prüfung und Dokumentation alle freigegebenen Änderungen
  der Aufgabe committen und auf `origin/main` pushen. Fremde Änderungen schützen.
  Jeder Beitrag an das Apollo-Team benötigt eine eigene ausdrückliche Freigabe.

