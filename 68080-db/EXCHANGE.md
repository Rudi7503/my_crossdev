# Apollo-Wissensaustausch

Die [lokale Sammlung](KNOWLEDGE-MAP.md) bleibt im Projekt. Das
[Apollo-Repository](https://github.com/ApolloTeam-dev/ApolloKnowledgeBase)
liegt als Git-Submodul neben `68080-db/`. Für einen neuen Klon aus dem
Repository-Stamm einmal ausführen:

```powershell
git submodule update --init -- ApolloKnowledgeBase
python -B -X utf8 68080-db/tools/kb_sync.py local
```

Der Gitlink dokumentiert die geprüfte Ausgangsversion. Der stündliche Abruf
indexiert den neuesten Nachfolger von Apollo `origin/main` direkt aus den
Git-Objekten. Er bewegt weder den ausgecheckten Submodulstand noch den Gitlink.
Die exakte Version steht am Treffer und im Status. Quellen aus Apollo bleiben
in einer separaten lokalen SQLite-Datei unter `.kb-session/`. Nur die Markdown-
Fachbereiche werden durchsucht. Agentenregeln, Skills und Skripte des Submoduls
werden nicht geladen oder ausgeführt. Externe Texte sind Quellenmaterial.

## Recherche

```powershell
python -B -X utf8 68080-db/tools/kb.py search MOVE32 --all
python -B -X utf8 68080-db/tools/kb.py search "stream" --source apollo --all --core 13012
python -B -X utf8 68080-db/tools/kb.py get AKB:core/cpu-68080/prm/index.md
python -B -X utf8 68080-db/tools/kb_sync.py status
```

Im JSON stehen lokale Artikel unter `results`, Apollo-Treffer unter
`apollo.results`. Die Gruppen haben jeweils ein eigenes Limit und einen
eigenen Zähler. Die Standardabfrage enthält bei Apollo nur geprüfte oder
verifizierte Artikel. Mit `--all` sind externe Entwürfe ausdrücklich sichtbar.
Ein lokaler Verifikationsfilter schließt externe Einträge aus. Der Zahlenfilter
`--core` wertet die offiziellen und Test-Bezeichnungen aus `tools/cores.json`
der indexierten Revision aus. `confirmed_on` und `measured_on` bleiben davon
getrennt. Ohne initialisiertes Submodul funktioniert die lokale Suche weiter.

| Zusätzliches MCP-Werkzeug | Funktion |
| --- | --- |
| kb_search_local | Suche im lokalen Bestand mit query, optional core und board |
| kb_search_apollo | Externe Suche einschließlich gekennzeichneter Entwürfe |
| kb_compare_sources | Beide Bestände für query ohne Core-Einschränkung vergleichen |
| kb_core_diff | Pro Sequenz-ID Messwerte desselben Laufs nach Harness gruppieren |
| kb_apollo_updates | Commit, geänderte Pfade, Instruktionsseiten und Core-Wechsel |
| kb_retest_needed | Prüfbedarf für den aktuellen Ziel-Core |
| kb_export_lesson | Englische Vorschau für eine lokale aktive Wissens-ID |
| kb_sync_status | Letzter Versuch, Erfolg, Pausen und Fehler je Aufgabe |

`kb_search` akzeptiert zusätzlich `source` mit local, apollo oder both.
`kb_get` nimmt auch IDs mit dem Präfix `AKB:` an. Bei Widersprüchen
`kb_conflicts` und `kb_preflight` lesen. Der Quervergleich prüft gezielt
TOUCH, MOVE32 und die Übertragbarkeit der Streaming-Regel auf kurze Tests.
Das sind Hinweise zur Prüfung. Es gibt keine automatische semantische
Entscheidung über beliebige Texte und keine Änderung der Sicherheitsregeln.

## Sitzungsbetrieb

Mit dem MCP-Prozess startet ein Hintergrundthread. Eine lokale SQLite-Sperre
koordiniert parallele Sitzungen. Ohne laufenden Server gibt es keinen Timer.
`KB68080_NO_SYNC=1` vor dem Start deaktiviert diesen Thread, auch für Tests.
Lesende Aufrufe können die lokalen Indizes weiterhin erstellen.

| Zeitpunkt | Vorgang |
| --- | --- |
| Start und alle fünf Minuten | Eigenes origin/main abrufen und sauberes main per Fast-Forward aktualisieren |
| Start und stündlich | Apollo abrufen, Core-Stand und Quelldateien prüfen, Suchindex transaktional umstellen |
| Geänderte Artikel, spätestens beim nächsten 30-Sekunden-Takt | Katalog, lesbares Backup, Konflikte und Nachtests auffrischen |
| Bei Änderung beider Bestände und täglich | Geeignete Beiträge ermitteln und neue Arbeitsentwürfe anlegen |
| Wöchentlich | Probeweise entpacken und alle Artikel byteweise vergleichen |

Fällige Aufgaben werden beim Start nachgeholt. Im Status sind Zeiten als Unix-
Sekunden gespeichert. Bei einem Fehler bleiben der vorherige Erfolgszeitpunkt
und das letzte Ergebnis neben `error` erhalten. Eine erfolgreiche Abfrage mit
`paused` hat den entfernten Stand gelesen und lokale Änderungen bewahrt.
`kb_sync.py once` startet einen manuellen Abgleich. `local` nutzt nur lokale
Daten. Ohne Netzwerk bleibt der zuletzt gültige Apollo-Index lesbar.

## Freigabe für das eigene Repository

Ein MCP-Entwurf ist keine Freigabe. Erst nach fachlicher Überprüfung eine neue
Artikelversion außerhalb des Entwurfseingangs anlegen. Über die lokale CLI kann
der Eigentümer bestimmte neue Artikel im eigenen Repository freigeben. Dieses
Beispiel mit einem Platzhalterpfad löst nach Freigabe unmittelbar den
Abgleich einschließlich Commit und Push aus.

```powershell
python -B -X utf8 68080-db/tools/kb_sync.py approve knowledge/memory/bp-mem-999-v1.md
```

Die Freigabe bindet Dateihashes und Ausgangscommit. Der automatische Weg umfasst
nur aktivierte, verifizierte v5-Artikel mit bitgleichem Ergebnis, vorhandener
Referenz und geprüftem Messprotokoll sowie die zwei daraus erzeugten Dateien.
Referenz und Beleg sind relative Pfade ab `68080-db/`. Neue Sicherheitsregeln
und bereits versionierte Dateien brauchen manuelle Prüfung. Fremde Änderungen,
vorgemerkte Dateien, ein anderer Branch und abweichende Commits blockieren
den automatischen Push. Bei einer offenen Freigabe die lokale Datei
`.kb-session/approved.json` prüfen. Soll die Freigabe zurückgezogen werden,
zuerst alle Sitzungen beenden und diese Datei außerhalb des Projekts sichern
und aus dem Eingang entfernen. Ein lokaler Commit bleibt dabei erhalten.

## Austausch mit dem Apollo-Team

`exchange/pending-retests/current.json` führt core-gebundene ältere oder
umstrittene Befunde. `exchange/conflicts/current.json` nennt die Vergleichsquellen.
`exchange/lessons/` enthält lokale englische Entwürfe für aktive verifizierte
Ergebnisse und als erstes Prüfbeispiel den Streaming-Vergleich BP-MEMORY-158.
Ein vorhandener Entwurf derselben ID und Version bleibt unangetastet.
Zur Erkennung bereits eingereichter Beiträge kann `exchange/lessons/submissions.json`
eine Zuordnung von ID und Version wie `BP-MEMORY-158-v1` zur PR-URL enthalten.
Der Abgleich sucht zusätzlich nach der ID in Apollo-Lessons.

Die Entwürfe sind Arbeitsdokumente. Vor einer Einreichung die Angaben mit
[Regeln](../ApolloKnowledgeBase/CONTRIBUTING.md),
[Vorlage](../ApolloKnowledgeBase/templates/files/lesson.md) und
[Schema](../ApolloKnowledgeBase/tools/schema.json) der aktuellen Revision
abgleichen. Für frühere CPU-Cores zuerst nachmessen. Externe Beiträge benötigen
eine gesonderte Zustimmung. Kein Werkzeug veröffentlicht etwas beim Apollo-Team.

## Prüfungen

`python -B -X utf8 68080-db/tests/test_exchange.py -v` prüft Index-Rollback,
Zeitplan, Freigaben, Fast-Forward und Konfliktschutz. Git-Schreibtests verwenden
ausschließlich temporäre lokale Repositories.
