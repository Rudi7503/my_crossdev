# amiga_tool.py – lokale amiagent-Brücke

## Stand

- **amiagent 0.17.1** auf der V4 Standalone mit Core 11350
- Agent auf der V4: `C:amiagent.020`, Port **7846**
- **Autostart aktiv** in `S:Startup-Sequence` nach `S:ApolloNetwork`
  und vor `EndCLI`. Original vor der Installation in `S:Startup-Sequence.preV4`.
- [Netzwerk, Laufwerksnamen und Dienststart](../68080-db/V4-OPERATIONS.md#einrichtung-unter-apolloos-95)
- Token: lokal in `~/.config/apollo-agent/env` (mode 600), **nicht im Repo**.
- Kein Cline, kein DeepSeek-API-Key, kein MCP nötig – der Harness ruft das
  CLI über Bash auf.

## Aufrufe

```bash
./Tools/amiga_tool.py probe
./Tools/amiga_tool.py info
./Tools/amiga_tool.py shell "dir C:"
./Tools/amiga_tool.py list C:
./Tools/amiga_tool.py read C:Version
./Tools/amiga_tool.py screenshot /tmp/v4.png
./Tools/amiga_tool.py pointer
./Tools/amiga_tool.py move 200 200
./Tools/amiga_tool.py click 100 100 --button left
./Tools/amiga_tool.py type "hello"
./Tools/amiga_tool.py key return
./Tools/amiga_tool.py ui-tree
./Tools/amiga_tool.py ui-click OK --window "Requester"
./Tools/amiga_tool.py menus
./Tools/amiga_tool.py menu-select "About..."
./Tools/amiga_tool.py arexx "ADDRESS AMIGA..."
```

## Verifiziert

- `probe`: amiagent 0.17.1, CPU **68080**, FPU, RAM, Volumes
- `probe` meldet Kickstart 51.3 und dos.library 50 auf diesem System.
- `list C:`: Dateien/Protection
- `screenshot`: 1280×720 PNG, korrekte Farben
- `move` + `pointer`: Pointer bei 200/200
- `ui-tree`: Workbench-Screen/Gadget-Baum lesbar

## Sicherheit

- TCP **plain**, Token im Klartext; nur vertrautes LAN, **kein Portforwarding**.
- Token und DeepSeek-API-Key sind getrennt; Token niemals in Chat/Git.
- Agent startet **automatisch** nach dem Netzwerk; Token liegt nur lokal in
  `S:Startup-Sequence`, nicht im Git.
- `amiga_tool.py` führt nur explizite Aufrufe aus.
