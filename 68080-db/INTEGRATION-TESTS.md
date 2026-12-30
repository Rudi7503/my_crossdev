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

## Phase 10 – Einzeltest in einem neuen Codex-Desktop-Chat

Im lokalen Projekt my_crossdev erhielt der neue Chat nur diese Frage

> Wie kann ich eine FFT auf der Vampire V4 mit AMMX beschleunigen?

Das Desktop-Protokoll verzeichnete 37,840 Sekunden für die gesamte
Antwortrunde. Alle vier MCP-Aufrufe über `knowledge_68080` waren erfolgreich.

| Aufruf | Suchbegriff oder ID | Dauer |
|---|---|---:|
| kb_search | butterfly | 67 ms |
| kb_search | FFT | 50 ms |
| kb_get | BP-AMX-011 | 42 ms |
| kb_get | BP-FPU-105 | 41 ms |

Beide Suchen verwendeten `core=11350`, `board=v4-standalone` und
`in_force=true`. Der Chat zog zusätzlich lokale Dokumentation heran.
Die Antwort nannte beide Artikel und AMX-007, verwies auf [13-fft.md](13-fft.md)
und warnte vor der Privilege Violation bei BFLYW im User-Modus.
Sie empfahl PADDW und PSUBW und kennzeichnete das Beispiel als ungeprüft.

Damit ist der automatische Abruf für diese Frage im eingerichteten
Projekt belegt. Der Test umfasst keine Ausführung auf der V4.
