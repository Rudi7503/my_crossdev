# Wissensartikel schreiben und prüfen

Phase 2 definiert das lokale Format 1. Es ergänzt das bestehende Sequenzmanifest
`entries.yaml`. Die 47 Messkapitel bleiben eigenständige Quellen. Der Prüfer
liest ausschließlich Markdown unter `knowledge/` und schreibt keine Daten.

## Einen Artikel anlegen

1. [Vorlage](templates/knowledge.md) in einen Fachordner unter [knowledge/](knowledge/)
   kopieren, beispielsweise als `knowledge/memory/bp-mem-001-v1.md`. Die
   Beispiel-ID ist kein bereits vergebener Befund.
2. Pro Aussage und Geltungsbereich eine freie ID wählen. Sie besteht aus
   `BP-`, einem Fachkürzel mit 2 bis 16 Großbuchstaben oder Ziffern (erster
   Buchstabe alphabetisch) und einer mindestens dreistelligen Nummer. Die ID
   bleibt auch bei einem Ordnerwechsel erhalten. Nie eine ID neu vergeben.
3. Deutschen Inhalt und englische Suchbegriffe ergänzen. Quellen mit Kapitel,
   Abschnitt oder konkretem Protokoll angeben. Die Feldwerte stehen in der
   [Werteliste](tools/knowledge-schema.json), die Regeln im
   [Prüfer](tools/check_knowledge.py).
4. Aus der Repository-Wurzel mit Python und dem vorhandenen PyYAML prüfen.

```powershell
python -B -X utf8 68080-db/tools/check_knowledge.py
python -B -X utf8 68080-db/tests/test_knowledge.py -v
```

Der erste Befehl prüft den Bestand, optional einen als Argument genannten
Verzeichnisbaum. Fehler liefern einen Exitcode ungleich null. Ein leerer
Bestand ist vor der Migration zulässig. Der zweite Befehl prüft künstliche
Fälle unabhängig vom Füllstand. Die Prüfung kontrolliert die Struktur.
Sie führt keine Hardwaretests aus und bestätigt weder die Inhalte verlinkter
Belege noch die Zustimmung zum Veröffentlichen.

## Versionen, Freigabe und Sichtbarkeit

- `apollo68080db.schema` bezeichnet das Format, `version` die Fassung eines
  Artikels. Jede neue Fassung erhält eine eigene Datei mit derselben ID in
  Kleinbuchstaben und dem Suffix `-vN.md`. Alle Fassungen ab 1 lückenlos behalten.
  Die neueste geprüfte Fassung bleibt bei normalen Folgeentwürfen erhalten.
  Neue Warnungen und Konflikte haben bereits im Entwurf Vorrang und sperren
  die bisherige Empfehlung. Sicherheitswarnungen bei jeder Überarbeitung
  fortführen. Eine Lockerung braucht ausdrückliche Zustimmung.
- Bei fachlicher Ablösung durch einen anderen Artikel die bisherige ID in
  einer neuen Fassung mit `status: deprecated`, `in_force: false` und der
  Nachfolger-ID in `apollo68080db.superseded_by` abschließen. Sonst ist der Wert
  `null`. Der Prüfer erkennt fehlende Ziele und Kreise.
- `draft` ist ungeprüft. `reviewed` darf nach fachlicher Freigabe dokumentierte
  Regeln aktivieren. `verified` verlangt Hardwarebeleg und `last_verified`
  im Format YYYY-MM-DD. Nur freigegebene Artikel erhalten `in_force: true`.
  Mit `disputed: true` gesperrte Aussagen bleiben als Konflikt sichtbar.
  `safety: warning` und `prohibited` bleiben unabhängig von der Aktivierung
  sichtbar. Sichtbarkeit allein ist keine Ausführungserlaubnis.
- `unverified` und `documented` bezeichnen unbestätigte bzw. quellenbelegte
  Aussagen ohne eigene Hardwaremessung. `measured`, `tolerance_pass` und
  `bit_exact` benötigen `measured` in `basis`, ein konkretes Board, eine
  identische Core-Angabe in `measured_on` und `applies_to.core`, außerdem
  `harness` und `evidence` im lokalen Block. Die letzten beiden Nachweisarten
  verlangen `reference`. Nur ganzzahliges `diff: 0` gilt als bitgleich.
  Für aktive gemessene Optimierungen vom Typ `best-practice` mit
  `safety: normal` ist Bitgleichheit Pflicht. Historische v5-Belege bleiben gültig.
  V7 erfordert Core 11350, `v4-standalone`, `apolloos-9.5` und einen Nachweis
  für den [freigegebenen Tag](v7/release.json) mit einer Kopie. V7-Beiträge
  werden manuell geprüft. Die automatische Veröffentlichung bleibt unverändert. Weitere Anforderungen
  an Messung und Freigabe stehen in der [Architektur](ARCHITECTURE.md).

## Abgrenzung zum Apollo-Format

Die gemeinsamen Felder folgen dem [Apollo-Schema](https://github.com/ApolloTeam-dev/ApolloKnowledgeBase/blob/HEAD/tools/schema.json)
(Git-Blob `f837e4926f8becadc07abeec45affc8ec39ba375`). Lokal ist die historische
Core-Nummer explizit, etwa `"Core 12900"`. `any` ist nur für tatsächlich
Core-unabhängige Aussagen vorgesehen. Ein konkretes lokales OS kann im
Zusatzfeld `apollo68080db.os_version` präzisiert werden. Das spätere Suchwerkzeug
muss solche Einschränkungen berücksichtigen.

Ein lokaler Artikel ist noch kein einreichbarer Apollo-Beitrag. Vor einem Export
die lokale Erweiterung entfernen, Nachfolger-IDs in Zielverweise auflösen,
Core- und OS-Gültigkeit gegen die Zielrevision prüfen und die dortige Vorlage
verwenden. Historische Ergebnisse niemals ungeprüft einem neueren Core zuordnen.
Jede Übermittlung erfordert eine gesonderte Zustimmung.
