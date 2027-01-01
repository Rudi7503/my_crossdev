# Architektur der 68080-Wissensdatenbank

**Stand nach Phase 1:** Die Ausgangsdaten sind lokal gesichert. Die Verzeichnisse für
Wissensartikel, Austausch und MCP sind angelegt. Die bestehenden Kapitel, Messdaten
und Werkzeuge bleiben maßgeblich. Alle nachfolgend als Ziel beschriebenen Abläufe
benötigen noch Implementierung und Freigabe der jeweiligen Phase.

## Bestand und Sicherung

Ausgangspunkt ist `main` bei `a7af91df3c246b9107672e2883d2f66d1463ed6f`.
Der lokale Verweis `origin/main` stand beim Sichern auf demselben Commit.
Der Arbeitsbaum der Datenbank enthielt zusätzlich eine geänderte Fassung von
[Kapitel 46](46-a6000-audio.md) und drei noch nicht versionierte Dateien
(`68080-best-practices.md`, Decoder-Tabelle und Firmware für Core 12900).

Die lokale Sicherung vom 30.12.2026 um 07:59:57 UTC enthält alle 5.085 Dateien
unter `68080-db/` vor dem Umbau, darunter die Kapitel 01–47. Erfasst wurden
4.260 versionierte, drei unversionierte und 822 von Git ignorierte Dateien.
Der Git-Verlauf und andere Projekte im Repository liegen außerhalb dieser Sicherung.

| Datei in `entry-backup-phase1-20261230T075957Z/` | Inhalt |
| --- | --- |
| `68080-db.zip` | Arbeitskopie mit relativem Stammverzeichnis `68080-db/` |
| `SHA256SUMS` | Prüfsumme pro Originaldatei mit Pfad ab Repository-Wurzel |
| `git-state.json` | Zeitpunkt, Branch, Commit, lokale Abweichungen und Kapitelliste |
| `CHECKSUMS.sha256` | Prüfsummen von ZIP, Dateiliste und Git-Protokoll |

SHA-256 von `68080-db.zip` ist
`611ca37b5f5217afb5a6963a84620eabb1f847c1fa441455556103a94713fe28`.

Der Ordner fällt unter die bestehende [Git-Ausnahme](.gitignore) für
`entry-backup-*/`. Er bleibt lokal auf demselben Laufwerk. Ein neuer Klon enthält
diese Sicherung nicht. Bei einer Wiederherstellung zuerst die drei Prüfsummen
kontrollieren, dann in einen neuen, leeren Ordner entpacken und dort alle Pfade
und Hashes gegen `SHA256SUMS` prüfen. Erst nach einem Vergleich einzelne Dateien
zurückholen. Die Probewiederherstellung in Phase 1 bestand für alle 5.085 Dateien.

## Zuständigkeiten im Zielsystem

| Ort relativ zu `68080-db/` | Aufgabe |
| --- | --- |
| [Kapitelindex](index.md), [Manifest](entries.yaml), [Sequenzen](seq/), [Core-Archive](cores/) | Technische Details, Referenzprogramme und Messbelege bleiben an ihren bisherigen Orten. |
| [knowledge/](knowledge/) | Deutsche Einzelartikel mit englischen YAML-Feldern und Suchbegriffen. Jeder Befund hat eine stabile ID und verweist auf seine Belege. |
| `68080-best-practices.md` | Vollständige lesbare Sicherung der eigenen Artikel mit Metadaten. Aktuelle Befunde stehen im Hauptteil, historische und widerlegte im Anhang. |
| `knowledge-index.yaml` und `knowledge.db` | Aus Artikeln erzeugter Katalog und lokaler SQLite-FTS5-Suchindex. Beide lassen sich neu erzeugen. |
| [mcp/](mcp/) und [tools/](tools/) | MCP über STDIO, authentifiziertes HTTP auf Loopback bei Bedarf sowie Python-CLI mit derselben Suche. |
| `../ApolloKnowledgeBase/` | Geplantes separates Git-Submodul mit eigener Herkunft und Revision. |
| [exchange/lessons/](exchange/lessons/) | Lokale englische Beitragsentwürfe für das Apollo-Team. |
| [exchange/conflicts/](exchange/conflicts/) | Offene Widersprüche mit beiden Quellen, Revision und Zielhardware. |
| [exchange/pending-retests/](exchange/pending-retests/) | Erforderliche Nachmessungen mit Begründung und Ziel-Core. |

Die ersten Fachordner unter `knowledge/` sind `pipeline`, `ammx`, `emac`,
`memory`, `fpu`, `graphics`, `audio` und `safety`. Die drei Austauschordner
ignorieren lokale Arbeitsdateien per Git. Freigegebene Erkenntnisse und ihre
Historie gehören in die versionierten Artikel.

## Von der Quelle zur Empfehlung

1. **Einordnen.** Hardwaremodell, Apollo-Core, PCR, VCoreRev, Takt, OS und
   Testbedingungen getrennt erfassen. Die Zeile `CORE` im Log allein reicht zur
   Zuordnung nicht aus. Siehe [Core-Identität](templates/CORE-INFO.md).
2. **Belegen.** Eigene Messung, externe Angabe und abgeleitete Empfehlung
   auseinanderhalten. Bei Hardwaremessungen Sequenz, Log, Referenzprüfung und
   Messverfahren verlinken. Mikrotest und Gesamtanwendung getrennt bewerten.
3. **Prüfen.** Für neue ASM-Optimierungen gelten [AGENTS.md](../AGENTS.md) und
   die [begrenzte Freigabe für Harness v7](v7/migration/README.md) mit 100 Warmups, 100 Messläufen unter `Forbid()`,
   CCC, IEP1/2/3, DCH, DCM, BPC, BPW, IPC und Anteilen für Anton, Bruno und Cesar.
   Bitgleichheit erfordert `diff = 0` gegen C. Ein Toleranztest oder ein schneller
   Lauf allein genügt dafür nicht. V6-Ergebnisse behalten ihre eigene Methodik.
4. **Konflikte klären.** Quellenqualität, konkrete Instruktionsform, Ausführungsmodus
   und Ziel-Core vergleichen. Abweichende Ergebnisse dokumentieren und Nachtests
   vormerken. Bei Sicherheitsfragen entscheidet der Nutzer. So bleibt das Verbot
   von BFLYW auf der V4 trotz abweichender Benchmarkberichte bestehen.
5. **Freigeben.** Schreibende Clients dürfen Entwürfe anlegen. Nur geprüfte und
   freigegebene Erkenntnisse werden aktiv. Änderungen an Sicherheitsregeln
   erfordern ausdrückliche Zustimmung. Ersetzte Erkenntnisse bleiben mit ihrer
   Versionsgeschichte und Verweis auf den Nachfolger erhalten.

Die Erstübernahme umfasst alle 47 Kapitel und die bisherige handgepflegte Sammlung.
Vor dem ersten Generieren von `68080-best-practices.md` muss jede bestehende
Erkenntnis übernommen oder als offen kenntlich gemacht sein. Kapitel 46 und ein
späterer Einstieg unter `cores/core-12900/` verweisen anschließend auf die passenden
Abschnitte. Rohdaten, Decoder-Tabelle und Firmware bleiben unverändert.

## Gemeinsame Suche und Sicherung

Die geplante zweisprachige `68080-AI-GUIDE.md` erklärt den Zugriff auf Deutsch
und Englisch. Kurze Verweise in `AGENTS.md`, `CLAUDE.md`, `GEMINI.md`,
`.github/copilot-instructions.md` und `.cursor/rules/68080.mdc` führen dorthin.

Bei jeder 68080-Aufgabe soll die KI zuerst Zielhardware und Core klären und
`kb_search` mit `in_force=true` verwenden. Die Suche liefert Wissens-IDs, Quelle,
Gültigkeit und Belege. Relevante Sicherheitswarnungen und offene Konflikte bleiben
auch bei diesem Filter sichtbar. Fehlt MCP, stehen CLI und die lesbare Sammlung
als Rückfallwege zur Verfügung.

Mehrere Clients koordinieren Schreibzugriffe. Vor dem Ersetzen von Katalog,
Index und Markdown-Sicherung prüft das System Vollständigkeit, SHA-256 und die
Wiederherstellbarkeit der Einzelartikel samt Metadaten. Bei Fehlern bleibt der
letzte gültige Stand verfügbar. Die Sammlung sichert Artikel, während das
Phase-1-Archiv auch die damaligen Rohdaten und lokalen Dateien enthält.

## Synchronisation während einer KI-Sitzung

Die spätere Automatik läuft nur mit einem aktiven Sitzungsprozess. Beim Start
werden versäumte Prüfungen nachgeholt. Reines Lesen einer Markdown-Datei startet
keinen Prozess. Es gibt keinen Windows-Dienst und keine geplante Windows-Aufgabe.

| Auslöser | Geplanter Ablauf |
| --- | --- |
| Start, alle fünf Minuten und nach freigegebenen Änderungen | Eigenes Repository mit `origin/main` abgleichen. |
| Stündlich | Apollo-Revision und Core-Stand prüfen, Änderungen auswerten und Index aktualisieren. |
| Bei Wissensänderungen | Konflikte prüfen, Sicherung und Index erneuern. Nach Verifikation auch einen Apollo-Entwurf prüfen und vorbereiten. |
| Täglich | Gesamtbestand nach weiteren geeigneten Beiträgen durchsuchen und Duplikate erkennen. |
| Wöchentlich | Integrität prüfen und Wiederherstellung getrennt testen. |

Git aktualisiert bei sauberem, eindeutigem Stand ausschließlich per Fast-Forward.
Vor automatischem Commit und Push nur freigegebene Datenbankpfade auswählen und
**alle** ausgehenden Commits prüfen. Bei fremden lokalen Commits, ungeklärten
Änderungen oder Konflikten pausiert die Synchronisation. Kein Force-Push, kein
automatisches Auflösen von Konflikten. Offline bleibt der letzte Stand lesbar,
mit sichtbarer Angabe der letzten erfolgreichen Synchronisation.

## Austausch mit dem Apollo-Team

Das [Apollo-Repository](https://github.com/ApolloTeam-dev/ApolloKnowledgeBase)
bleibt eine eigene Quelle. Artikel mit Commit-ID und Pfad indexieren, lokale
und externe Treffer getrennt kennzeichnen. Externe Skripte und KI-Anweisungen
werden durch das Einlesen nicht ausgeführt. Bei fehlgeschlagener Aktualisierung
bleiben die zuletzt geprüfte Revision und ihr Index aktiv.

Vor einem Beitrag die [Beitragsregeln](https://github.com/ApolloTeam-dev/ApolloKnowledgeBase/blob/HEAD/CONTRIBUTING.md),
das [Schema](https://github.com/ApolloTeam-dev/ApolloKnowledgeBase/blob/HEAD/tools/schema.json)
und die [Lesson-Vorlage](https://github.com/ApolloTeam-dev/ApolloKnowledgeBase/blob/HEAD/templates/files/lesson.md)
der jeweiligen Revision prüfen. Nur zulässige Felder exportieren. Core-abhängige
Ergebnisse von älteren Cores bleiben lokal erhalten und kommen bei Bedarf auf
die Nachtestliste. Quellen, Urheberschaft und [Lizenzhinweise](NOTICE) beachten.
Keine automatische Weitergabe fremder Dateien, Firmware oder lokaler Zugangsdaten.

**Jede Veröffentlichung beim Apollo-Team benötigt eine ausdrückliche Freigabe.**
Der automatische Push ins eigene Repository erteilt keine Freigabe für einen
externen Pull Request oder ein Issue.
