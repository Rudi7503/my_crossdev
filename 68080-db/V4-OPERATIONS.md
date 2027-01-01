# V4 Standalone · Bedienung und Fehlerdiagnose

[Core-Wechsel, v7-Katalog und getrennte Hardwarefreigaben](v7/migration/CORE-CHANGE.md)

Dieses Handbuch ergänzt die [verbindlichen Projektregeln](../AGENTS.md).
Die folgenden Schritte gelten für die V4 Standalone. Alle Befehle laufen vom
Repository-Stamm aus. Vor einem Eingriff Zielgerät und aktuellen Dialog prüfen.

## 1. Zielsystem & Netzwerk-Verbindung

- **Zielmaschine:** Apollo Vampire V4 Standalone (Core 11350, ApolloOS 9.5).
- **IP-Adresse:** `192.168.178.50`
- **Dateitransfer (ACP):**
  ```powershell
  & "C:\Program Files\ApolloExplorer\acp.exe" <LokaleDatei> 192.168.178.50:RAM/
  ```
- **Remote-Ausführung (ASH):**
  ```powershell
  & "C:\Program Files\ApolloExplorer\ash.exe" 192.168.178.50 "RAM:<Programm>"
  ```
- **Dateibereinigung:** Nach Tests immer temporäre Binaries/Screenshots auf `RAM:` löschen (`delete RAM:<file> quiet`).

---

### Einrichtung unter ApolloOS 9.5

Für die Standalone mit Core 11350 zuerst die Volumes mit ACP prüfen.
Bei den Namen `ApolloOS_System:` und `ApolloOS_Programs:` braucht die
Startup-Sequence folgende Zuordnungen. Die erste vor `S:ApolloBoard`,
die zweite vor dem ersten Zugriff auf `Programs:Personal` eintragen.

```text
Assign >NIL: ApolloOS: SYS:
Assign >NIL: Programs: ApolloOS_Programs:
```

Bei „Please insert volume“ zuerst die Zuordnung zum vorhandenen Volume
prüfen. Nach dem Setzen der fehlenden Zuordnung einmal Retry wählen.
Auf diesem System startete danach auch WBDock.

Die drei Dateien unter `SYS:System/Network/AROSTCP/db/` vor Änderungen
sichern. Für dieses LAN wurde die freie Adresse vorab bestätigt.

| Datei | Einstellung |
|---|---|
| interfaces | net0 über v4net.device, UNIT=0, IP=192.168.178.50, NETMASK=255.255.255.0, UP |
| static-routes | `DEFAULT GATEWAY 192.168.178.1` |
| netdb-myhost | `HOST 192.168.178.1 gateway` und `NAMESERVER 192.168.178.1` auf getrennten Zeilen |

[ApolloExplorer 1.4.0](https://github.com/ronybeck/ApolloExplorer/releases/tag/1.4.0)
liefert ApolloExplorerSrv und ApolloExplorerTool für C:.
[amiagent 0.17.1](https://github.com/thomas-luebker/amimcp/releases/tag/v0.17.1)
läuft als C:amiagent.020. Nach S:ApolloNetwork bei ONLINE=YES die
Ausführungsrechte prüfen, fünf Sekunden warten und beide Dienste mit
`Run <>NIL: QUIET` starten. Für amiagent den lokalen Token sowie
`QUIET WAITNET=60` verwenden. Das Original S:Startup-Sequence.preV4
enthält die Ergänzungen noch nicht. Keine Startdatei mit Token einchecken.

Zum Verbindungstest ohne sichtbares CLI-Fenster unter Windows
`acp.exe -d 192.168.178.50:` verwenden. Danach in WSL mit
`python3 Tools/amiga_tool.py probe` und `ui-tree` prüfen.
COM4 schaltet das Relais. Den separaten UART vor Messungen identifizieren.

### Abschalten

Die V4 bleibt außerhalb eines aktiven Hardwareblocks aus. Nach Abschluss,
Fehler oder Abbruch auch vor längeren Auswertungen oder Wartezeiten die
temporären RAM-Dateien entfernen, Schreibvorgänge abschließen und COM3
schließen. Erst prüfen, dass niemand die V4 weiter nutzt und keine ungesicherten
Daten oder laufenden Schreibvorgänge vorliegen. Hardwarezuordnung bestätigen.
Das gemeinsam verwendete Relais darf nur die V4 schalten. Bei unklarer
Zuordnung oder Nutzung nachfragen. COM4 ist der CH340 an USB 1-4.

```powershell
python -m serial.tools.list_ports -v
python '\\wsl.localhost\Ubuntu\home\papa\relay.py' off
```

Der Öffnerkontakt unterbricht bei aktiviertem Relais die Stromversorgung.
Das Relais muss dafür versorgt bleiben. Nach fünf Sekunden zweimal Ping
und TCP 7846 auf 192.168.178.50 prüfen. Ein unerreichbarer Host allein
ist kein Nachweis der Schaltstellung. Bei Fehler die Abschaltung als
unbestätigt melden. Kein automatischer Neustart zum Test.

## 2. Fernsteuerung der GUI & Maus (amiagent)

Auf der V4 läuft `C:amiagent.020` als Hintergrunddienst auf Port **7846**.
Die Authentifizierung erfolgt mit dem lokalen Token (definiert in `S:Startup-Sequence`).

Das Python-CLI [`Tools/amiga_tool.py`](../Tools/amiga_tool.py) steuert die V4 vollautomatisch:

- **GUI-Baum inspizieren:**
  ```bash
  ./Tools/amiga_tool.py ui-tree
  ```
- **Button im aktiven Fenster klicken:**
  ```bash
  ./Tools/amiga_tool.py ui-click <ButtonText> [--window "<WindowName>"]
  ```
- **Beliebige Mauskoordinaten anklicken:**
  ```bash
  ./Tools/amiga_tool.py click <x> <y> --button left
  ```
- **Screenshot erstellen:**
  ```bash
  ./Tools/amiga_tool.py screenshot /tmp/v4.png
  # oder auf Amiga-Seite:
  ash.exe 192.168.178.50 "grabrtgwb bmp RAM:shot.bmp"
  ```
- **Software Failure / Guru-Requester behandeln:**
  1. `./Tools/amiga_tool.py ui-tree` ausführen.
  2. Falls ein Fenster `Recoverable Alert!` über `Software Failure!` liegt:
     `./Tools/amiga_tool.py ui-click Continue`
  3. Danach im `Software Failure!`-Fenster den Reboot auslösen:
     `./Tools/amiga_tool.py ui-click Reboot --window "Software Failure!"`
     (Reboot dauert ca. 5 Sekunden).

---

## 3. Serielles Logging & UART-Framework (RS232)

- **Hardware-Schnittstelle:** Port **`COM3`** (`USB-SERIAL CH340`, USB 1-5), 115.200 Baud, 8N1.
  COM4 (USB 1-4) bleibt dem Relais vorbehalten. Nach einem Umbau vor dem
  Messen eine eindeutige Testkennung über `C:Echo >SER:115200/8N1 V4-Testkennung`
  senden und auf dem bereits geöffneten PC-Port vergleichen. Beim aktuellen
  Aufbau kamen drei verschiedene Kennungen an. SER0: und SER1: blieben stumm.
- **Framework-Dateien:**
  - [`uart_asm.s`](../Projects/Matrix_Mul/uart_asm.s): Schreibt direkt in Custom-Chip-Register `$dff030` (`SERDAT`) mit `$dff032` (`SERPER = 30`).
  - [`lifecycle.h`](../Projects/Matrix_Mul/lifecycle.h): Stellt Makros für Testläufe bereit:
    - `TEST_START("prog")` → Initialisiert UART, sendet `START;prog;dev\n`.
    - `test_alive("prog", n)` → Sendet `ALIVE;prog;n\n` über UART und `printf`.
    - `TEST_DONE("prog")` → Sendet `DONE;prog;dev\n`.
- **Seriellen Port auf dem Host abfragen:**
  Vor oder während der Programmausführung den COM-Port öffnen (z. B. via Python `serial.Serial('COM3', 115200)`), damit Daten nicht im Hardware-FIFO verfallen.

---

## 4. Häufige Absturzursachen auf der 68080 / V4 & Pre-Flight-Prüfliste

Vor jedem Upload und Ausführen von Assembler-Code auf der echten V4-Hardware muss folgende Prüfliste strikt abgearbeitet werden, um Core-Halts, Line-F-Traps und Guru Meditations zu verhindern:

### 1. Stack-Symmetrie (Kritisch)
- **Problem:** Bedingte `push`/`pop`-Befehle in verzweigten Pfaden (z. B. `movem.l -(sp)` nur bei $j > 0$, aber gemeinsames `movem.l (sp)+` am Schleifenende) verschieben den Stack-Pointer. Beim abschließenden `rts` springt die CPU in beliebige Speicherbereiche -> sofortiger Double Bus Fault / Halt.
- **Regel:** Niemals dynamische Pushes in bedingten Schleifenzweigen durchführen. Wenn lokaler Speicher benötigt wird, immer einen festen Stack-Frame via `link.w a6,#-Size` / `unlk a6` anlegen oder Variablen in dedizierten Stack-Slots verwalten.

### 2. Register-Aliasing & Clobbering in geschachtelten Schleifen
- **Problem:** Ein Register, das eine Schleifenobergrenze oder einen Zähler der äußeren Schleife hält (z. B. `d4` für `half`), wird im inneren Rechenkern für temporäre Daten überschrieben. Dies führt zu Endlosschleifen oder unkontrollierten Speicherzugriffen.
- **Regel:** Vor dem Schreiben jedes Assembler-Blocks eine explizite Register-Belegungstabelle führen. Schleifenvariablen der äußeren Schleife müssen entweder in Callee-Saved Registern (`d2–d7`) verbleiben (die innen unberührt bleiben) oder im Stack-Frame (`-X(a6)`).

### 3. Callee-Saved Register (ABI-Erhalt) – *Realer Absturz-Vorfall `_mc_block_prefetch`*
- **Scratch (flüchtig – frei nutzbar):** `d0, d1, a0, a1, fp0, fp1`
- **Preserved (strikt zu sichern vor jeder Modifikation!):** `d2–d7, a2–a6, fp2–fp7`
- **Was beim `_mc_block_prefetch`-Crash passierte:**
  In einer Prefetch-Routine wurden `d2` und `a2` verwendet, ohne sie via `movem.l` auf dem Stack zu sichern. Da GCC/libnix `a2` als Kontextzeiger für `printf`/I/O und `d2` für lokale Variablen hält, zerstörte der Aufruf den Stack-Frame von `main()`. Beim anschließenden `rts` sprang die CPU ins Nirvana -> sofortiger Systemabsturz und Freeze der V4.
- **Eiserne Regel:** Assembler-Subroutinen für C dürfen **ausschließlich** Scratch-Register (`d0-d1`, `a0-a1`) anfassen. Werden weitere Register benötigt, MUSS am Funktionskopf zwingend:
  ```asm
  movem.l d2-d7/a2-a6,-(sp)
  ; ... Code ...
  movem.l (sp)+,d2-d7/a2-a6
  rts
  ```
  stehen. Keine Ausnahmen!

### 4. Instruktions-Restriktionen der 68k / 68080
- **BFLYW** · [BP-AMX-011 v4](knowledge/ammx/bp-amx-011-v4.md) erlaubt vier Registerformen auf der V4 Standalone mit Core 11350 und ApolloOS 9.5 im User-Modus bei gesetztem Apollo-Bit und ABI-konformer Übergabe. Sonst `paddw` und `psubw` verwenden. Der frühere Fehler `0x80000008` bleibt ungeklärt.
- **`TOUCH`-Syntax in vasm:**
  `touch (An)` ist in vasm syntaktisch ungültig. Es MUSS immer die indizierte Form `touch (An, Dn.w)` oder `touch (An, Dn.l)` verwendet werden (z. B. `moveq #0,d1` gefolgt von `touch (a0,d1.w)`).
- **Adressregister als Arithmetik-Ziel:** `muls`, `mulu`, `asr`, `lsr`, `spl` dürfen **nicht** auf Adressregister (`An`) zielen. Vor der Zuweisung immer Datenregister nutzen oder über temporäre Variablen im Stack-Frame arbeiten.
- **`subq.l #1, An`:** Verändert die Condition Codes (Z-Flag) **nicht**! Ein nachfolgendes `bne` prüft ein altes Flag und führt zu einer Endlosschleife.
- **Immediate-Shifts:** `asr.l #imm, Dn` / `lsl.l #imm, Dn` akzeptieren nur Werte von `1..8`. Größere Shifts müssen über ein Register (`asr.l Dx, Dy`) oder kaskadiert (`asr.l #8`, `asr.l #7`) realisiert werden.
- **Memory-Shifts:** `lsl.l #1, (ea)` ist im 68k-Befehlssatz ungültig (nur Word `lsl.w (ea)` ist erlaubt). Long-Shifts müssen über Datenregister abgewickelt werden.
- **68040-Mnemonics:** Niemals `fsmul` oder `fsadd` verwenden; immer standardkonformes `fmul.s` / `fadd.s` bzw. 3-Operanden `fmul fp0,fp2,fp4`.

### 5. Modale Intuition Requesters ("Software Failure") & amiagent Entstörung
- **Problem:** Stürzt ein AmigaOS-Prozess ab (z. B. durch Privilege Violation oder Nullzeiger), öffnet Intuition ein modales Systemfenster („Software Failure: Press left mouse button to continue“ bzw. Suspend/Reboot-Knöpfe). Solange dieser Requester offen ist, schließt der Kindprozess seine Streams nicht, und amiagent blockiert im Wartezustand.
- **Lösung ohne Reboot:**
  Nicht den Netzstecker ziehen! Über `amiga_tool.py` kann der Dialog softwareseitig geschlossen werden:
  ```bash
  # Option A: UI-Klick auf den Suspend-Button
  ./Tools/amiga_tool.py ui-click Suspend
  # Option B: Direkter Mausklick auf den Suspend-Button (typische Koordinaten 446, 570)
  ./Tools/amiga_tool.py click 446 570 --button left
  ```
  Anschließend mit `ui-tree` und einer erneuten Statusabfrage prüfen, ob der Dialog geschlossen und amiagent wieder erreichbar ist. Suspend garantiert keine fehlerfreie Fortsetzung.
