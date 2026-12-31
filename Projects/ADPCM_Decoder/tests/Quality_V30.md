# ADPX Studio V30 · Erster Versuch zur Nachsuche

[Versuchsversion öffnen](../experiments/Encoder_V30.html) · [V29](Quality_V29.md) · [Aufgaben aus dem Masterplan](Masterplan_V29_V40.md#v30)

**Stand** · Der Browser kann jetzt bis zu vier Anschlüsse pro Abschnitt prüfen. Die Voreinstellung bleibt bei einem Anschluss. Der zusätzliche Klanggewinn ist im Vergleich der beiden vollständigen Titel sehr klein. Für den damaligen Versuch war V29 die Referenz. Inzwischen liegt die [geprüfte V30-Fassung](Quality_V30_Final.md) vor.

**Fortsetzung** · [V30b](Quality_V30b.md) untersucht Rücksprünge, überlappende Fenster, mehrere Endpfade und die längere Vorausschau. Dieser erste Bericht bleibt als Vergleich erhalten.

## So lässt sich der Versuch wiederholen

**Schnell + gezielt · adaptiv** wählen, **Gezielte Nachsuche** aktivieren und ein Shaping-Profil einschalten. Bei **Anschlüsse je Abschnitt** zwischen 1, 2 und 4 wählen. Für die Messungen wurde Feedback 2. Ordnung mit aktivierter Vorausschau und deaktivierter Stereo-Automatik verwendet.

Für jeden markierten Abschnitt sucht der Encoder mit 16 Pfaden einen Ersatz. Der Suchpfad kann direkt oder über ein bis zwei Codes wieder einmünden. Der Encoder behält die besten unterschiedlichen Codefolgen mit positivem Gewinn bei der Summe der quadratischen Fehler. Bei M/S berechnet er die Abweichung im linken und rechten Kanal mit dem aktuellen Gegenkanal. Doppelte Vorschläge werden aussortiert.

Jeder Versuch beginnt mit demselben unveränderten Pfad. Der Encoder spielt die neue Folge und den restlichen Abschnitt mit den ursprünglichen Filtergewichten nach. Vor dem nächsten Block müssen PCM, Index und alle weiterverwendeten Fehlerwerte exakt übereinstimmen. Am Dateiende entfällt nur der Anschluss. Steigende Filterkosten sind unzulässig. Scheitert der erste Vorschlag, kann der nächste übernehmen. Bei identischer Anfangskodierung bleibt die bisherige Prüfung der ganzen Datei aktiv.

## Ergebnisse auf beiden vollständigen Titeln

Die Tabelle addiert die Abschnitte über alle 18 Formate und beide Titel. Die Differenzen beziehen sich auf einen Anschluss. Die Zahl der übernommenen Abschnitte allein sagt wenig über die Größe des Gewinns aus.

| Anschlüsse | Geprüfte Abschnitte | Gerettete Vorschläge | Vorgeschlagen | Im Dateivergleich verworfen | Übernommen | Δ SNR in dB | Δ gewichteter Fehler in dB | Δ Modell |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| [1](v29-04-2-full.csv) | 19778 | – | 2128 | 652 | 1476 | 0,000000 | 0,000000 | 0,000000 |
| [2](v30-01-2-full.csv) | 19778 | 195 | 2323 | 704 | 1619 | 0,000303 | −0,000386 | −0,000068 |
| [4](v30-01-4-full.csv) | 19778 | 252 | 2379 | 717 | 1662 | 0,000400 | −0,000402 | −0,000098 |

Mit vier Anschlüssen gab es in 16.011 Abschnitten keinen besseren passenden Anschluss. In weiteren 1.388 Abschnitten scheiterten alle Vorschläge an der Filterprüfung. 252 Vorschläge wurden erst beim zweiten bis vierten Versuch möglich. Die geänderte erste M/S-Spur kann die Suche der zweiten Spur beeinflussen. Die Gesamtzahl der Vorschläge steigt deshalb gegenüber V29 um 251. Die Prüfung des Gesamtergebnisses behält in 26 von 36 Fällen die Nachsuche bei. 19 der 36 Dateien unterscheiden sich von V29.

Bei 2 Bit bleiben die sechs Dateien mit vier Anschlüssen unverändert. Bei 3 Bit sinkt der mittlere gewichtete Fehler nur um rund 0,0002 dB. Der größte Einzelgewinn liegt bei etwa 0,0042 dB für 6 Bit M/S von „Kakao bei Lotte“. Die größte Verschlechterung liegt bei 0,0003 dB für 5 Bit Mono von „Satt und stolz“.

[Erster Vergleich](v30-01-joins.csv) · Vier Varianten auf je 108 kurzen Ausschnitten, jeweils ein Lauf nach Aufwärmen. V29 und V30 mit einem Anschluss erzeugen bytegleiche Ergebnisse. Von 372 Abschnitten werden 47, 53 und 55 Korrekturen bei einem, zwei und vier Anschlüssen übernommen.

[Serieller Zeitvergleich](v30-03-timing.csv) · Mittelwert der Mediane aus vier Messungen auf je 108 Ausschnitten in wechselnder Reihenfolge. V29 benötigt 56,21 ms, V30 mit einem Anschluss 56,31 ms und V30 mit vier Anschlüssen 56,52 ms pro Kodierung. Die Zeiten der parallel kodierten vollständigen Titel sind getrennt dokumentiert. Ein gemessener Unterschied bei unveränderten Bytes ist kein Qualitätsgewinn.

## Getrennte Suchversuche

[540 Kodierungen](v30-02-search.csv) · Für diese Versuche wird nur eine Arbeitskopie des Workers im Arbeitsspeicher erweitert. Die Kontrollvariante liefert dieselben Bytes wie der Browser-Worker mit vier Anschlüssen. Bei den Suchbreiten 32 bis 128 ändert sich nur der zweite Durchlauf. Die Zeiten sind einfache Vergleichsläufe unter gleichzeitiger Rechnerlast.

| Änderung | Mittelwert in ms | Übernommen | Δ gewichteter Fehler alle in dB | Δ bei 2 Bit | Δ bei 3 Bit | Δ Modell alle |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| 16 Pfade, Kontrolle | 115,61 | 55 | 0,000000 | 0,000000 | 0,000000 | 0,000000 |
| 8 erste Folgecodes für 3 Bit | 114,93 | 54 | −0,002408 | 0,000000 | 0,013402 | −0,002154 |
| 32 Pfade | 124,15 | 54 | 0,008496 | 0,000073 | 0,003063 | −0,000054 |
| 64 Pfade | 156,36 | 75 | 0,005007 | 0,000072 | −0,006764 | −0,000359 |
| 128 Pfade | 252,59 | 84 | −0,001124 | −0,000538 | −0,004003 | −0,001685 |

Bei allen acht möglichen ersten Folgecodes der 3-Bit-Prognose sinkt der Modellwert der 3-Bit-Dateien um 0,0055 und der SNR steigt um 0,0212 dB. Der gewichtete Fehler steigt um 0,0134 dB. Die Variante ändert 30 von 108 Dateien. Bei den höheren Pfadzahlen überzeugen die kleinen, uneinheitlichen Gewinne angesichts des Aufwands noch nicht. Diese Varianten bleiben im Testskript.

[Elternindizes](v30-parents.csv) · Für 255 und 256 Pfade genügt ein Byte, ab 257 verwendet der Versuchsaufbau zwei. Der Test erreicht die Elternindizes 254, 255, 256, 511 und 2.047. Jede Speicherung wird überprüft und der rekonstruierte Codepfad stimmt mit der 32-Bit-Kontrolle überein. Bei 2.048 Pfaden belegen Codes und Elternindizes für 256 Samples zusammen 1.572.864 Byte pro Kanal. Weitere Pfadzustände und Eingabedaten kommen hinzu. Der synthetische Test mit 48 Samples prüft die Speicherung.

## Umfang und offene Punkte

Der [Anschlusstest](v29-joins.cjs) spielt zehn aktive Profile mit dem aktuellen M/S-Partner unabhängig ab Sample null nach. 141 innere Blöcke haben geringere Filterkosten, 17 zusätzliche Vorschläge entstehen durch weitere Anschlüsse. [Der Browser-Test](v24-ui.cjs) deckt den Umschalter, die kombinierte Automatik, die Ausgabe und den JSON-Export ab.

Offen bleiben insbesondere die adaptive Vorausschau bis 32 Folgesamples, das gezielte Erhalten verschiedener Pfadzustände, die Rückgriffe um 16 bis 256 Samples, mehrere Endpfade, überlappende Fenster und eine Verlängerung des Nachlaufs. Die aktuelle Versuchsdatei arbeitet mit den bestehenden 256er-Blöcken. Es liegt kein Hörurteil vor.

## Nachprüfen

Die Auswertung `node tests/v30-results.cjs` benötigt nur Node und die archivierten Daten. Für erneute Messungen aus `Projects/ADPCM_Decoder` gelten die Voraussetzungen von V29. Die vollständigen Messreihen und der serielle Zeitvergleich werden nacheinander gestartet.

```powershell
node tests/v29-joins.cjs 30
node tests/v30-search.cjs
node tests/v30-bench.cjs 01-joins
$env:ADPX_JOBS="2"
node tests/v30-bench.cjs 01-2-full
node tests/v30-bench.cjs 01-4-full
node tests/v30-bench.cjs 02-search
node tests/v30-bench.cjs 03-timing
$env:ADPX_VERSION="30a"
node tests/v24-ui.cjs
node tests/v30-results.cjs
```
