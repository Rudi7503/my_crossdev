# Lokaler MCP-Server für die 68080-db

[Core-Wechsel, v7-Katalog und getrennte Hardwarefreigaben](v7/migration/CORE-CHANGE.md)

Der [Server](mcp/server.py) läuft als Python-Prozess für die jeweilige Sitzung.
Er verwendet die [lokale Suche](KNOWLEDGE-SEARCH.md), SQLite FTS5 und PyYAML.
Ein zusätzliches SDK ist nicht erforderlich. Alle Beispiele beginnen im
Repository-Stamm. Die lokale Codex-Konfiguration gehört nicht ins Repository.

## STDIO

Der Client startet Python mit dem absoluten Pfad zu `68080-db/mcp/server.py`
und den Optionen `-B -X utf8` vor dem Dateinamen. Das Schließen der
Standardeingabe beendet den Server. Standardausgabe ist für JSON-RPC reserviert.

Beispiel für einen lokalen Codex-Eintrag unter Windows mit Entwurfseingang:

```toml
[mcp_servers.knowledge_68080]
command = 'C:\Python314\python.exe'
args = ['-B', '-X', 'utf8', 'D:\programmier_ordner\my_crossdev\68080-db\mcp\server.py', '--allow-drafts']
```

Ohne `--allow-drafts` stehen die 16 Abfrage- und Vorschauwerkzeuge bereit.
Siehe [Apollo-Austausch](EXCHANGE.md) für die acht zusätzlichen Werkzeuge,
die Sitzungsautomatik und die Möglichkeit, sie abzuschalten.
Der Suchindex und der YAML-Katalog können bei Bedarf neu erzeugt werden.

## Optionales HTTP

Der zweite Zugang ist ein zustandsloser Streamable-HTTP-Endpunkt mit JSON-Antworten.
Er bindet ausschließlich an IPv4-Loopback. Das Beispiel erzeugt ein zufälliges
Token im aktuellen PowerShell-Prozess. Der Client braucht dasselbe Token über
seine lokale Geheimnisverwaltung. Keine Tokens in Git oder Chat übernehmen.

```powershell
$env:KB68080_TOKEN = python -B -c "import secrets; print(secrets.token_urlsafe(32))"
python -B -X utf8 68080-db/mcp/server.py --http --port 8786
```

Ziel ist `http://127.0.0.1:8786/mcp`. Clients senden POST mit
`Authorization: Bearer <Token>`, `Content-Type: application/json` sowie
`Accept: application/json, text/event-stream`. Browseranfragen mit Origin werden
abgewiesen. Es gibt keinen GET-Ereignisstrom, keine OAuth-Anmeldung und keinen
Netzwerkzugriff von anderen Rechnern. HTTP-Anfragen sind auf 1 MiB begrenzt.
Der manuell gestartete Prozess endet mit Strg+C. Das Token anschließend aus
der Prozessumgebung entfernen. Für die automatische Kopplung an eine Sitzung
STDIO bevorzugen.

## Werkzeuge

| Name | Beispiel für arguments | Ergebnis |
| --- | --- | --- |
| kb_search | `{"query":"butterfly","core":11350,"in_force":true}` | Treffer und separate Warnungen, standardmäßig bis zu zehn Treffer |
| kb_get | `{"id":"BP-AMX-011"}` | Metadaten und Text, optional mit version |
| kb_stats | `{}` | Anzahl der IDs, Versionen, aktiven Einträge, Entwürfe und Konflikte |
| kb_history | `{"id":"BP-MEM-001"}` | Alle vorhandenen Fassungen samt Ablösung |
| kb_conflicts | `{"core":11350}` | Offene Widersprüche, optional nach Suchbegriff und Board |
| kb_preflight | `{"core":12900,"board":"a6000"}` | Sicherheitsregeln und Warnungen zum angefragten Profil |
| kb_sequence | `{"id":"FUS-001"}` | Lokaler ASM-Quelltext mit Pfad und SHA-256 |
| kb_measurements | `{"id":"MEM-930","core":12900,"run":1,"harness":"v5"}` | Rohwerte, Baseline, alle acht Zähler, IPC und Pipe-Anteile |
| kb_create_draft | `{"title":"Test","body":"Befund prüfen","source":"Versuchsprotokoll","core":12900,"board":"a6000"}` | Nur mit Freigabeschalter verfügbar, erzeugt einen lokalen Vorschlag |

Die Wissens-ID bezeichnet einen Artikel. Die Sequenz-ID bezeichnet ein
Messprogramm. Bei AMX-009 und AMX-011 weichen die Bedeutungen im Kapitel von
den gleichnamigen Dateien ab. Vor jeder Anwendung die Warnungen lesen.
`kb_preflight` bestätigt weder angeschlossene Hardware noch Stack, ABI oder
Ausführbarkeit. Die [Projektregeln](../AGENTS.md) bleiben verbindlich.

Für v7 die Parameter `harness="v7"`, `core=11350` und die Sequenz-ID
an `kb_measurements` übergeben. `kb_sequence` akzeptiert ebenfalls v7.
Nur die [freigegebenen Quellstände](v7/release.json) mit einer Kopie
werden zugeordnet. Die Antwort enthält die ursprüngliche ID und den Log-Tag.
Experimentelle Serien mit zehn Kopien sind separat archiviert.
Nach Aktualisierung des Servers laufende MCP-Prozesse neu laden.

Historische Messwerte stammen aus `cores/core-*/logs`, den v5/v6-Suiten von Core 11350,
`measurements/v5-files` und `log-v6`. Der Leser erwartet das Format von
[check_log.py](tools/check_log.py) mit genau einer PERF-Zeile. Abgelehnte
Dateien stehen in `rejected`. Bei fehlender eindeutiger Zuordnung bleibt
`core` leer und der Lauf erscheint nur ohne Core-Filter. Rohwerte verschiedener
Harness-Versionen getrennt bewerten. Der Server führt keinen Assembler aus.

## Entwürfe und Grenzen

Vorschläge liegen mit zufälligem Dateinamen in `exchange/drafts/`.
Sie sind lokal, inaktiv und von Git ignoriert. Der Aufrufer kann weder
Zielpfad noch Freigabestatus wählen. Jeder Schreibvorgang legt eine neue Datei
an. Die Vorschläge werden vor einer Übernahme fachlich geprüft und dann ins
[Artikelformat](KNOWLEDGE-FORMAT.md) überführt. Der Server besitzt kein Werkzeug
zum Löschen, Aktivieren, Pushen, Ausführen fremder Skripte oder Einreichen bei Apollo.

## Prüfung

```powershell
python -B -X utf8 68080-db/tests/test_mcp_68080.py -v
```

Die Tests starten einen STDIO-Kindprozess und einen kurzlebigen HTTP-Server auf
einem freien lokalen Port. Schreibtests verwenden ein temporäres Verzeichnis.
Eine Registrierung im KI-Client und ein Test in einer neuen Sitzung sind
separate Schritte.

## Experimentelle v7-Daten

Mit `kb_measurements(id="MEM-004", harness="v7", core=11350, include_experimental=true)` sind auch zurückgestellte M7-Messungen abrufbar. `experimental` und `review_reason` kennzeichnen sie. Die Ausführungsfreigabe bleibt getrennt.

Für alle 414 IDs liefert `kb_sequence(id="BLT-006", catalog_only=true)` Status, Quellpfad, Prüfsummen, Register- und ISA-Hinweise für das V4-Basisprofil. Diese Abfrage liest keine fremden Projektdateien und erteilt keine Ausführungsfreigabe.
