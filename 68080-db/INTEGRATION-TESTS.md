# 68080-db – Integrationstests (Phase 9)

Im Projektstamm mit Python und PyYAML ausführen.

```powershell
python -B -X utf8 -m unittest discover -s 68080-db/tests -p "test_*.py"
python -B -X utf8 68080-db/tools/check_knowledge.py
python -B -X utf8 68080-db/tools/knowledge_backup.py check
```

Beim Abschluss von Phase 9 bestanden 35 Tests. Die Prüfung ergab 113 IDs,
108 standardmäßig sichtbare Einträge und 113 gesicherte Artikeldateien.

## Reproduzierbare Fehlerfälle

- **Netzausfall** – Ein simulierter Fetch-Fehler bei leerer SQLite-Datei
  lässt die lokale Apollo-Arbeitskopie für die Prüfung verfügbar.
  Der Status hält den Abruffehler fest. Ein expliziter Offline-Lauf
  ruft keine Daten über Git ab. Ohne lokale Apollo-Quelle bleibt die
  eigene Artikelsuche nutzbar.
- **Wiederherstellung** – Der Test entpackt die Markdown-Sicherung in
  ein leeres Verzeichnis und ersetzt einen defekten lokalen Suchindex
  durch einen Neubau. Markdown und YAML-Katalog müssen anschließend
  bytegenau mit den Originalen übereinstimmen.
- **Git-Konflikt** – Zwei lokale Klone mit unterschiedlichen Änderungen
  derselben Datei behalten ihre jeweiligen Commits. Das Testziel ist
  ein temporäres Bare-Repository.
- **Suche** – Singular und Plural von Schmetterling und butterfly müssen
  BP-AMX-011 als Warnung liefern. Wasser, MOVE32 und instruction pairing
  müssen den jeweiligen Referenzartikel unter den ersten drei Treffern
  liefern. Der Entwurf BP-EMAC-145 bleibt bei dual macl standardmäßig
  ausgeblendet und ist mit `in_force=False` auffindbar.

Die Tests prüfen lokale Abläufe. Der automatische Aufruf durch Codex
in einer neuen Desktop-Sitzung ist separat zu prüfen.
