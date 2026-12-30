# Lokale Suche in der 68080-db

Die CLI liest die Markdown-Artikel in [knowledge/](knowledge/). Sie benötigt
Python mit SQLite FTS5 und PyYAML. Alle Befehle laufen aus der Repository-Wurzel.
Ein Server oder eine Netzwerkverbindung ist dafür nicht erforderlich.

```powershell
python -B -X utf8 68080-db/tools/kb.py stats
python -B -X utf8 68080-db/tools/kb.py search "Speicher Ausrichtung" --core 11350
python -B -X utf8 68080-db/tools/kb.py search "memory alignment" --board a6000 --limit 3
python -B -X utf8 68080-db/tools/kb.py search BFLYW --verification bit_exact --json
python -B -X utf8 68080-db/tools/kb.py search --all --core 12900 --board v4-unicorn
python -B -X utf8 68080-db/tools/kb.py get BP-AMX-011 --version 1 --json
python -B -X utf8 68080-db/tools/kb.py build
```

## Treffer lesen

- Ohne Begriffe listet `search` die passenden Artikel nach ID. Mit Suchbegriffen
  kombiniert es Wortanfänge per UND. ID, Titel und englische Tags wiegen bei
  der Sortierung stärker als der Text. Eine begrenzte deutsch-englische
  Wortliste ergänzt Begriffe wie Schmetterling, butterfly und BFLYW.
- Standardmäßig erscheinen aktive Fassungen. `--all` schließt inaktive
  ausgewählte Artikel ein. Mit `get` und `--version` lässt sich auch eine
  historische Fassung lesen. Der Katalog enthält alle Versionen.
- `--core` erwartet die Core-Nummer. `--board` und `--hardware` akzeptieren
  die Boardnamen des [Schemas](tools/knowledge-schema.json) sowie
  `v4` für Standalone und `a6000` oder `unicorn` für UniCorn.
  Übergreifende Artikel mit `any` gelten auch bei konkretem Filter.
- `--verification` wählt unverified, documented, measured, tolerance_pass
  oder bit_exact. Die Erstmigration ist als documented klassifiziert.
  Die Abfrage nach bit_exact kann daher trotz eines in der Quelle beschriebenen
  Golden-Tests leer bleiben.
- **Sicherheit**. Vor der Verwendung immer auch `warnings` lesen. Es enthält
  alle passenden Warnungen und Konflikte im angefragten Such- und Hardwarebereich,
  unabhängig von Aktivierung, Nachweis und Trefferlimit. Ein aktiver Hinweis
  kann zugleich in `results` stehen. `total` zählt Ergebnisse vor dem Limit.
  Eine Suche ersetzt die Sicherheitsregeln in [AGENTS.md](../AGENTS.md) nicht.
- Alle Befehle unterstützen `--json`. Für vollständige Inhalte eine ID mit
  `get` öffnen. Artikelpfade sind relativ zu `68080-db/`.

## Aktualisierung und Prüfung

Der erste Aufruf erzeugt die lokale, von Git ignorierte `knowledge.db` und
den [YAML-Katalog](knowledge-index.yaml). Weitere Aufrufe prüfen die
SHA-256-Werte der Artikel und des Katalogs. Änderungen lösen beim nächsten
Zugriff einen Neuaufbau aus. `build` erzwingt ihn. Bei ungültigen Artikeln
schlägt die Abfrage fehl, damit kein alter Stand als aktuell erscheint.
Ein Indexaufbau ändert weder die Quellen noch das [Markdown-Backup](KNOWLEDGE-BACKUP.md).

```powershell
python -B -X utf8 68080-db/tests/test_kb.py -v
```

Die Suche zeigt lokale und externe Ergebnisse in getrennten Gruppen. Mit
`--source local` oder `--source apollo` die Quelle wählen. Apollo-Entwürfe sind
über `--all` zugänglich. Siehe [Apollo-Austausch](EXCHANGE.md).
