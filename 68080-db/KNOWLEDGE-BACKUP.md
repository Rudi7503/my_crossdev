# Best Practices erzeugen und wiederherstellen

[68080-best-practices.md](68080-best-practices.md) enthält den lesbaren
Wissensstand und im letzten Abschnitt jede Markdown-Quelldatei unter
[knowledge/](knowledge/) mit YAML, Pfad, Länge und SHA-256. Frühere Fassungen
bleiben enthalten. Verlinkte Programme, Messprotokolle, Firmware und die
Git-Historie sind separat zu sichern. Die handgepflegte Vorgängerdatei liegt
lokal in `entry-backup-phase4-manual/` mit eigener Prüfsumme.

## Aktualisieren

Mit Python ab 3.9 und PyYAML aus der Repository-Wurzel ausführen.
Nur die [Einzelartikel](KNOWLEDGE-FORMAT.md) bearbeiten.

```powershell
python -B -X utf8 68080-db/tools/knowledge_backup.py build
python -B -X utf8 68080-db/tools/knowledge_backup.py check
```

Der Aufruf erzeugt die Sammlung ohne Netzwerkzugriff. Er prüft das Schema,
stellt alle Artikel vor dem Ersetzen probeweise wieder her und vergleicht
die Bytes sowie die regenerierte Sammlung. Erst dann ersetzt er die bisherige
Datei atomar. Ein fehlender bisheriger Artikel, ungültige Daten oder eine
beschädigte Sammlung stoppen den Vorgang. Bei einem Fehler den letzten gültigen
Stand aus Git vergleichen und die Ursache beheben. Der Sitzungsprozess für
automatische Aufrufe folgt in der Synchronisationsphase.

## In einen neuen Ordner entpacken

```powershell
python -B -X utf8 68080-db/tools/knowledge_backup.py restore 68080-db/entry-backup-restore
```

Der Zielordner muss neu sein. Die Ausgabe enthält die Fachordner direkt.
Bei Bedarf mit `--archive PFAD` eine andere Sicherung lesen. Die Wiederherstellung
benötigt den Prüfer, die Werteliste und PyYAML, aber keine bestehenden Artikel.
Zuerst die wiederhergestellten Dateien vergleichen und dann gezielt übernehmen.

Der letzte HTML-Kommentar enthält die SHA-256-Prüfsumme aller vorangehenden
Bytes. Sie erkennt Übertragungsfehler. Sie ist keine Signatur. Nur Dateien
aus vertrauenswürdiger Herkunft verwenden und die Markdown-Datei im Original
mit LF-Zeilenenden speichern, da die gerenderte Ansicht die Dateidaten verändert.

## Test

```powershell
python -B -X utf8 68080-db/tests/test_knowledge_backup.py -v
```
