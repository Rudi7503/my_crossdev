# V7-Migration und Core-Wechsel

[Core 11350 · 46 C-Gegenproben und 188 v7-Messläufe](11350-20270102.md)

## Umfang

Der [Buildkatalog](catalog.json) umfasst 414 unterschiedliche Quell-IDs.
Es gibt 311 Quellen im bisherigen Inventar und 103 weitere Kerne aus acht
Projektordnern. Die zusätzlichen Quellen werden direkt aus den Projekten
gelesen, damit keine zweite Kopie gepflegt werden muss. Alle ließen sich
mit vasm 2.0f in einem v7-Fenster mit einer Kopie assemblieren. Je ID
sind LF-Quellhash, generierter ASM-Hash, Binärhash, Größe, Tag, Hinweise
und Prüfstufe gespeichert. Das Assemblieren prüft keine Laufzeitsemantik.

| Stufe für V4 Standalone, 11350, ApolloOS 9.5, 92 MHz | Anzahl |
|---|---:|
| Für v7 ×1 freigegeben und bytegleich nachgebaut | 225 |
| C-Test und Messung abgeschlossen, Zähler oder Zuordnung offen | 6 |
| Weitere Referenzfälle zu implementieren | 1 |
| Gesonderte technische Prüfung nötig | 120 |
| Zusätzliche historische Projektquellen zu überprüfen | 12 |
| Für spätere A6000-Prüfung zurückgestellt | 50 |

[Weitere 18 Einzelprüfungen](scalar18.md) ergänzen den ersten Block.
Die 36 stammen aus den früheren Gruppen 109 und 179 (30 bzw. 6).
Bei FFT-005 und HUR-006 stellt der Kandidat vor jedem Fenster die
veränderlichen Eingaben wieder her. Prüfschritte vor einer Erweiterung
der [Freigabe](../release.json) sind C-Gleichheit, Register- und
Speichergrenzen einschließlich Makroexpansion, Listing, reale Hardware,
UART-Dateivergleich, wiederholte Logs und Bewertung der Zähler. Die
Offline-Werkzeuge ändern die Freigabe nicht. Insbesondere keine Ausführung
der 32 seq-v6-Kerne auf 11350 allein aufgrund eines erfolgreichen Builds.

## Historische Daten

[history.csv](history.csv) ordnet 3750 von 3812 Dateien aus den
historischen Core-Archiven, v5-files und log-v5/v6 über die ID zu.
402 IDs haben Treffer. Der seltene Ausnahmefall FFT-903 ist hier erfasst,
bleibt aber außerhalb des automatischen Builds. Die Spalten unterscheiden
Harness, Core und Herkunft der Core-Zuordnung. Bei archive stammt sie aus
dem Verzeichnis, bei log-only aus dem Protokoll und bei archive+log aus
beiden. ID-Gleichheit belegt keine Quellgleichheit. Zeitreihen verschiedener
Harness-Versionen bleiben getrennt. Test-Fixtures und die absichtlich
archivierten ungültigen W3-T16-Läufe gehören nicht zur Importmenge.

[unassigned.csv](unassigned.csv) enthält 52 Logs ohne passende Quelle,
drei ohne gesicherte Core-Zuordnung und sieben abweichende oder ungültige
Formate. Darunter sind unplausible Mittelwerte bei HUR-104 und HUR-105.
Es wurden weder Rohdaten korrigiert noch fehlende Quellen rekonstruiert.

## Vor dem Core-Wechsel

1. Tatsächliches Board, Core-Build, PCR, OS, Takt, Toolchain und
   zugehörigen Decoder dokumentieren. Eine Versionsnummer aus dem
   Apollo-Index ist kein Nachweis für das angeschlossene Gerät.
2. Die bestehende Freigabe gilt nur für das Ausgangsprofil. Eine Änderung
   von Board, Build, OS oder Takt setzt im Prüfplan alle 414 IDs auf
   target-review. Neue Laufdaten in einem eigenen Profilverzeichnis
   ablegen. Keine historischen Logs überschreiben oder umetikettieren.
3. Der reguläre v7-Rahmen benutzt selbst AMMX LOAD. 226 von 414 Quellen
   verwenden mindestens einen vom Scanner erfassten älteren Befehlsnamen.
   Bei der neuen 128-Bit-Architektur müssen ISA und Codierungen am
   [jeweiligen Decoder](../../../ApolloKnowledgeBase/core/cpu-68080/decoder/)
   geprüft werden. Der Namensfilter erkennt keine beliebigen Rohwörter.
   Er ist weder eine Whitelist noch eine Bestätigung der übrigen 188 Quellen.
4. [Skalare Vorprüfung](next_core.py) getrennt vom alten v7-Tag durchführen.
   Die elf Vorschläge umfassen eine Leermessung und zehn reine Integer-Kerne
   mit separaten C-Referenzbuilds. Sie verwenden keinen AMMX-Seed, kein
   Setzen des Apollo-Bits und keine FP-Sicherung im Messrahmen. Exec, PCR,
   CCC, IEP1/2/3, BPC/BPW, DCH/DCM und UART müssen am Ziel bestätigt sein.
   Die neue Serie ist ausschließlich offline gebaut. Es gibt keinen
   freigegebenen neuen Core. Vor einem Vergleich muss die gleiche skalare
   Serie auch auf dem alten Core separat gemessen werden.
5. Bei bestätigter Hardware zunächst Leerprobe und C-Vergleiche, dann
   je vier Läufe mit 100 Warmups und 100 Messungen. Nach dem Hardwareblock
   die V4 [ausschalten](../../V4-OPERATIONS.md#abschalten). Neue ISA-Tests
   separat validieren. Weder ein Profilwechsel noch ein erfolgreicher
   Vergleich erteilt eine automatische Freigabe.

## Offline-Befehle

Vom Repository-Stamm in WSL aus. Das erste Beispiel erzeugt den Prüfplan
für das bisherige Profil. Für ein zukünftiges Profil alle vier Werte
explizit angeben. Ohne diese Angaben gilt das dokumentierte Ausgangsprofil.

```sh
cd 68080-db/v7/migration
python3 -B -X utf8 catalog.py --board v4-standalone --core 11350 --os "ApolloOS 9.5" --mhz 92
python3 -B -X utf8 catalog.py --vasm ../../../Compilers/vasm-2.0f/bin/vasmm68k_mot
python3 -B -X utf8 history.py
python3 -B -X utf8 next_core.py --vasm ../../../Compilers/vasm-2.0f/bin/vasmm68k_mot --cc ../../../Compilers/GCC-6.50-Latest/bin/m68k-amigaos-gcc --review /tmp/v7-scalar
```

Der Katalogbuild erzeugt die Binärdateien temporär. Mit `--out` bleiben
die 225 geprüften und 6 experimentellen Images in getrennten Verzeichnissen.
Die skalare Vorprüfung exportiert standardmäßig nur Listings und ASM zur Prüfung.
Nach der Prüfung dient `--export-reviewed <Verzeichnis>` zusammen mit
`--vasm` und `--cc` zum lokalen Export. Assembler, Messprogramme und
C-Referenzen müssen den bereits erfassten Prüfsummen entsprechen.
Der Export verändert die gespeicherten Prüfsummen nicht.
[scalar.json](scalar.json) enthält erwartete Prüfsummen. Kein Werkzeug
flasht einen Core, startet ein Programm auf der V4 oder schaltet das Relais.

Für `next_core.py --compare ALT NEU` benötigt jedes Verzeichnis eine
`target.json` mit board, core (Ganzzahl), os, mhz, pcr (zwei Zeichenketten)
und images (je Kontroll-ID die tatsächlich geprüfte SHA-256). Für alle
Kontrollen außer EMPTY enthält references die SHA-256 des zugehörigen
C-Programms. Die Ausgabe in C7-ID.txt muss 1024 Fälle, diff=0 und PASS
für die richtige Fallnummer bestätigen. Dazu kommen
je Tag vier Dateien I7-ID.run01.log bis I7-ID.run04.log. Der Vergleich
prüft die Identität beider Serien und liefert Änderungen der Rohmediane
in Takten je Fenster. Abweichende Boards, Takte, OS-Versionen, fehlende
Core-Felder und gemischte Serien werden zurückgewiesen. Die Zuordnung
der Images ist vom Aufzeichner zu bestätigen. Alle Zahlen der automatischen
Vergleichstests sind synthetisch und keine Gerätemessungen.

## Weitere Grenzen nach der Messung am 2. Januar 2027

Die Freigabe hat keine feste Anzahl. Maßgeblich sind [Register](../release.json)
und [Belege](reviewed.json). Die ursprüngliche Stufe in catalog.json ist ein
historischer Eingangswert. Für den aktuellen Stand plan(BASE) oder
kb_sequence mit catalog_only=true verwenden.

Vor dem [Vektorblock](VECTORS.md) fehlten 61 Referenzen. Diese nutzen E-Register. 13 berühren auch A4.
Der skalare Prüfer allein deckt diese Register nicht ab. Unter 173 gesondert
zu prüfenden Quellen finden sich 100 mit Makroexpansion, 102 mit Kontrollfluss,
32 mit anderem Core und 15 mit reservierten Registern. Die Gruppen überlappen.
FFT-003, FFT-004 und FFT-006 sind nach BP-AMX-011 v5 mit geprüften Opcodes freigegeben. Zusätzlich zu 32 seq-v6-Quellen sind MEM-918 bis MEM-935 laut Quellkopf A6000-Tests mit ACC-Zugriffen. Sie werden bei 12900 geprüft.
Von den 103 Projektquellen haben 84 E-Register-Hinweise und 23 schreiben
potenziell Eingabedaten. Die Zuordnung zu einer historischen ID genügt nicht.
W3-T16 erfordert die korrigierte Quelle und neue Messungen.
