# WSL-Projektabgleich vom 1. Januar 2027

Der Vergleich erfasste 1.994 reguläre Dateien im WSL-Projektbaum.
Von 1.346 Dateien ohne Nullbyte waren 849 nach Zeilenendenabgleich gleich,
494 fehlten am entsprechenden Windows-Pfad und drei unterschieden sich.
Diese Zahlen betreffen den Ausgangsstand. Generierte Dateien und lokale
Medien zählen mit. Sie sind keine Anzahl neuer Erkenntnisse.

## Erkenntnisse und Grenzen

| Entwurf | Quellbefund |
|---|---|
| [BP-GRAPHICS-201](knowledge/graphics/bp-graphics-201-v1.md) | RGB888-Kacheln nach Deckkraft behandeln |
| [BP-AUDIO-202](knowledge/audio/bp-audio-202-v1.md) | AUD15 im TileShooter für den Musikloop reservieren |
| [BP-IO-203](knowledge/hardware/bp-io-203-v1.md) | I2C-Wartezeit bei Framing-Fehlern anheben |
| [BP-IO-204](knowledge/hardware/bp-io-204-v1.md) | Vorherigen Tastenstatus vor dem Aktualisieren retten |

Die vier Einträge bleiben bis zur Prüfung außerhalb der Standardsuche.
Die Quellprüfung von 249 ASM- und Include-Dateien aus 33 Verzeichnissen
umfasste Muster für Registererhalt, Sprünge, problematische Instruktionen
und Speicherzugriffe. Sie ist kein Beweis für alle Ausführungspfade.

- [Neun BFLYW-Stellen und Vergleichsaufbau](tests/butterfly/README.md).
  Keine Ausführung alter Debug- oder FFT-Programme.
- A2 wird auch in DebugTest/test_pavgb_asm.s und in den Sprite-Tests
  print_mask_asm.s, test_ilm_bsel_asm.s, test_only_bsel_asm.s,
  test_only_storeilm_asm.s und test_vec_cmp_asm.s als Argumentregister
  überschrieben. Vor Aufrufen aus C den ABI-Erhalt prüfen (BP-SAFETY-156).
- V4_ModeBench/modebench.s und prm_check.s sowie V4_TileShooter/display.s
  enthalten Zugriffe auf SR. Den OS- und Privilegienkontext vor jedem
  Hardwaretest prüfen. Keine generelle Freigabe aus BP-SAFETY-152 ableiten.
- MPEGA_Harness/optimization_db.md ist historisch und teilweise abgeschnitten.
  P1 enthält bereits ADDX, P3 addiert im Stereopfad $1000. Das Review-PASS
  für P2 ersetzt keinen Vergleich mit C. Sieben ASM-Module und drei
  ModeBench-Quellen ließen sich mit vasm 2.0f assemblieren.
- Video_Optimizations/RESULTS.md gibt für Half-Pel 69/69/100 Takte an,
  [Kapitel 18](18-h264.md) in einem Lauf 70/69/101. Messungen getrennt
  halten. PCR 1088/1 allein identifiziert keinen Build (siehe BP-AMX-009).

## Reproduzierbarkeit

ADPCM und bgdbserver sind als Git-Submodule mit Herkunft und Revision
erfasst. Nach dem Klonen mit `git submodule update --init` beziehen.
Der lokale ADPCM-Crossbuild erfolgt mit
`make -C Projects/ADPCM -f ../ADPCM-Cross.mk build`.
Der isolierte Crossbuild einschließlich Linken gelang. Der offizielle
ADPCM-XQ-Stand d04b1dc korrigiert die Behandlung kurzer Blöcke in adpcm-dns.c.

Für den MPEGA-Harness werden eine lokale libmad-Quellstruktur unter
MPEGA_DIR und ein eigenes test_mp3.h mit einem Array test_mp3 benötigt.
Für TileShooter bleiben die zusätzlichen Medien lokal. Das Hauptprogramm
benötigt insbesondere assets/pilot_cockpit.raw und assets/sfx_letsfight.raw.
Der lokale Linktest mit diesen Dateien gelang. Werkzeuge unter
V4_TileShooter/tools lesen Eingaben aus tools/inputs oder aus den in den
Skripten benannten TILE_*-Variablen. Keine privaten Quellpfade einchecken.

## Externer Abgleich

Aus WDrijver/ApolloCrossDev bei 065359275 wurden 82 separat nutzbare
Dateien übernommen. Dazu gehören Compiler-Patches, vasm-Unterlagen,
exFAT-Dokumentation und der optionale AMMX-Header für Core 12969 oder
neuer. Keine Patches wurden angewendet. Der Header ist keine Freigabe für
11350 oder 12900. Der vollständige Merge kollidiert in .gitignore,
drei VS-Code-Dateien und CLAUDE.md. Die Upstream-Makefiles enthalten
außerdem für GCC 6.5.0 gesperrte C-Optionen. Lokale Toolchain,
Editor-Konfiguration, ApolloExplorer und Sicherheitsvorgaben bleiben erhalten.

Das offizielle ApolloKnowledgeBase-Submodul folgt 1a89930. Der separate
Fork bei ea089dd hat keine gemeinsame Git-Basis mit diesem Stand.
Die vier Feature-Zweige bleiben eigenständig. Kein erzwungener Abgleich.
