# ADPX Studio V29 · Vorausschau und Noise Shaping

[Encoder V29](../Encoder_V29.html) · [V28](Quality_V28.md) · [Masterplan](Masterplan_V29_V40.md#v29) · [Ergebnisse je Format](v29-summary.csv)

## Was sich für die beiden Testtitel lohnt

Unter **Trellis-Suche** die Option **Schnell + gezielt · adaptiv** wählen. **Gezielte Nachsuche** bleibt eingeschaltet. Zum Test der neuen Prognose **Shaping in der Vorausschau** aktivieren. V28 bleibt separat verfügbar. Die neue Prognose ist beim Öffnen von V29 ausgeschaltet.

- Bei **2 Bit** ist **Feedback 3. Ordnung** mit der neuen Vorausschau ein Hörkandidat. Gegenüber V28 mit Feedback 2. Ordnung sinkt der gewichtete Fehler um 0,593 dB, der Modellwert um 0,043. Der SNR fällt um 0,179 dB. Gegen das interne Klangprofil sind es −0,805 dB Fehler und −0,653 dB SNR, mit einem zusätzlichen Clip in der Summe der sechs Kodierungen.
- Bei **3 Bit** bewährt sich **Klang · gewichtet** als Vergleich. Separates Shaping ersetzt diese interne Gewichtung. Feedback 3. Ordnung senkt den gewichteten Fehler gegenüber V28 mit Feedback 2. Ordnung um 0,575 dB. Gegen das interne Klangprofil bleiben 0,176 dB weniger Fehler, während der Modellwert um 0,219 steigt. Beide Fassungen vor einer klanglichen Entscheidung hören.
- Bei **4 und 5 Bit** bleibt Feedback 2. Ordnung eine gute feste Wahl, wenn primär das Modell zählt. Ordnung 3 senkt den gewichteten Fehler gegenüber dem internen Profil um 2,66 und 2,81 dB, mit 1,13 und 1,18 dB weniger SNR. Gegen Ordnung 2 steigt der Modellwert leicht.
- Bei **6 Bit** spart Ordnung 3 gegenüber der Variante ohne separates Shaping 2,60 dB gewichteten Fehler, kostet aber 1,84 dB SNR und erhöht den Modellwert um 0,048. Auch für die Hybridformate die Messgrößen getrennt betrachten. Bei 5/3 bringt die neue Vorausschau mit Ordnung 2 im Mittel keinen Vorteil.

Die beiden Titel sind Entwicklungsdaten. Ein zusätzlicher Titel, ein verdeckter Hörvergleich und eine menschliche Bewertung der Wiedergabe stehen aus. Die Ergebnisse belegen keine Transparenz gegenüber der MP3-Quelle.

## Vergleich der Vorausschau bei identischem Filter

Je zwei Titel und drei Kanalvarianten je symmetrischer Bitbreite, je zwei Fälle pro Hybrid. Gemessen wird V29 mit Prognose minus [V28 mit Feedback 2. Ordnung](all-modes-v28-feedback2.csv). Für SNR ist ein positiver Wert günstig, für gewichteten RMS-Fehler und Modellwert ein negativer. Die Spalte Zeit vergleicht die Summen der seriell gemessenen Mediane auf den Kurzausschnitten. Der Modellwert ist die interne Bewertung mit 32 Bändern.

| Bit | Δ SNR in dB | Δ gewichteter Fehler in dB | Δ Modell | Fehler kleiner | Zeit relativ zu V28 |
| --- | ---: | ---: | ---: | ---: | ---: |
| 2 | −0,0489 | −0,0907 | −0,0257 | 6/6 | 1,153× |
| 3 | −0,0253 | −0,0900 | −0,0155 | 6/6 | 1,231× |
| 4 | 0,0000 | 0,0000 | 0,0000 | 0/6 | 1,043× |
| 5 | 0,0000 | 0,0000 | 0,0000 | 0/6 | 1,028× |
| 6 | 0,0000 | 0,0000 | 0,0000 | 0/6 | 1,026× |
| 3/2 | −0,0232 | −0,0922 | −0,0305 | 2/2 | 1,111× |
| 4/2 | −0,0190 | −0,0441 | −0,0109 | 2/2 | 1,100× |
| 5/3 | −0,0171 | 0,0003 | 0,0052 | 1/2 | 1,101× |
| Alle | −0,0156 | −0,0377 | −0,0089 | 17/36 | 1,100× |

In allen zwölf symmetrischen 2- und 3-Bit-Volltests sinken sowohl der gewichtete Fehler als auch der Modellwert. Der gewichtete Gewinn liegt bei 0,064 bis 0,113 dB. Die Prognose benötigt bei 2 Bit 15,3 % und bei 3 Bit 23,1 % mehr Zeit. Bei beiden überschreitet sie damit das vorgesehene Standardbudget von 10 %. Die Qualitätsziele für diese Bitbreiten sind noch offen.

### Was im Encoder geschieht

Der erste simulierte Code verändert Prädiktor, Schrittindex und Zielfehler. Die zweite Prognose benutzt genau diesen neuen Fehler und die vorherige Historie. Rangfolgen dürfen sich ändern, echte Suchzustände nur durch die Übernahme eines Codes. Für 2 und 3 Bit betreffen die Änderungen die erweiterten Suchprofile einschließlich der entsprechenden M/S-Kanäle. Die bisherige Viererschau an 2-Bit-Einsätzen bleibt verfügbar. Die eigenen Prognosen der 4-, 5- und 6-Bit-Suche bleiben gleich.

Die adaptive Mischung berechnet je Kanal eine geglättete Kurve über 128 Samples. Der feste Anteil verwendet 0,55 und −0,12. Bei Stille wird die Rückführung abgesenkt, bei plötzlichen Einsätzen auf 45 % begrenzt. Deshalb ist auch die Mischung mit 0 % dynamischem Anteil ein eigener Versuch. Prognose und Nachsuche lesen dieselbe Kurve an der ursprünglichen Position.

Die festen Filter höherer Ordnung sichern ihre gesamte Restfehlerhistorie je Pfad und am Beginn jedes 256er-Blocks. Der Betrag der Koeffizienten summiert sich auf höchstens 0,90. Die Korrektur ist auf die aktuelle Schrittweite und 4.096 Einheiten begrenzt. Ungültige Koeffizienten führen zum Abbruch mit Hinweis auf Ordnung 2. Die Ordnungen 3, 4, 6 und 8 sind einzeln wählbare Experimente und nehmen an der Automatik nicht teil.

## Alle festen Profile auf vollständigen Titeln

Jede Zeile enthält 36 unabhängig dekodierte Dateien. Referenz ist V29 mit Feedback 2. Ordnung und eingeschalteter Prognose. Die Spalte „Übernommen“ zählt Abschnitte nach der Prüfung des gesamten Ergebnisses gegen den jeweiligen schnellen Durchlauf. Die Zeiten der parallel gerechneten Volltests stehen in den verlinkten CSV-Dateien und dienen nur der Dokumentation.

| Profil | Δ SNR in dB | Δ gewichteter Fehler in dB | Δ Modell | Fehler kleiner | Übernommen |
| --- | ---: | ---: | ---: | ---: | ---: |
| [Internes Profil](v29-04-0-full.csv) | 0,8975 | 1,1932 | −0,0212 | 8/36 | 1731 |
| [Feedback 1](v29-04-1-full.csv) | 0,2762 | 0,7531 | 0,0868 | 0/36 | 1965 |
| [Feedback 2](v29-04-2-full.csv) | 0,0000 | 0,0000 | 0,0000 | 0/36 | 1476 |
| [Mischung 50 %](v29-04-256-full.csv) | 0,3296 | 0,5996 | 0,0759 | 0/36 | 2248 |
| [Dynamisch](v29-04-512-full.csv) | 0,5007 | 1,3961 | 0,1916 | 0/36 | 2360 |
| [FFT](v29-04-1024-full.csv) | 0,6853 | 1,9306 | 0,2929 | 0/36 | 2532 |
| [16 Bänder](v29-04-2048-full.csv) | 0,2875 | 3,3958 | 0,4723 | 0/36 | 1421 |
| [Feedback 3](v29-04-3-full.csv) | −0,0748 | −0,5250 | 0,0035 | 36/36 | 1311 |
| [Feedback 4](v29-04-4-full.csv) | −0,0916 | −0,4940 | 0,0270 | 36/36 | 822 |
| [Feedback 6](v29-04-6-full.csv) | −0,0939 | −0,4674 | 0,0294 | 36/36 | 771 |
| [Feedback 8](v29-04-8-full.csv) | −0,0880 | −0,4502 | 0,0300 | 36/36 | 641 |

Unter den geprüften festen Ordnungen 3, 4, 6 und 8 hat Ordnung 3 im Mittel den niedrigsten gewichteten Fehler und den niedrigsten Modellwert. Gegen V28 mit Ordnung 2 verbessert Ordnung 3 den gewichteten Fehler über alle 36 Fälle im Mittel um 0,563 dB. Bei den Ordnungen 4, 6 und 8 sind es 0,532, 0,505 und 0,488 dB. Damit begründen die längeren Filter auf diesen Titeln keinen Wechsel der Voreinstellung.

## Welche Automatik wählt welches Profil?

Alle Automatiken vergleichen pro Kanalaufteilung mit dem eigenen Ausgangsprofil. Die erweiterte Liste enthält Aus, Feedback 1 und 2, die adaptive Mischung, Dynamisch, FFT und 16 Bänder. Die bisherige Liste enthält Aus und die letzten drei. **Shaping immer aktiv** erlaubt das Ausgangsprofil ausschließlich als Messreferenz. Bei Verletzung aller harten Grenzen erscheint eine Ablehnung ohne neue Datei. Ein fest gewähltes Profil umgeht den Profilvergleich. Die Prüfungen der Nachsuche bleiben aktiv. Post-Gewichtung pausiert wie bisher die adaptive Suche, die Oberfläche zeigt die reguläre Suche an.

[Auswahl je Titel und Format](v29-selection.csv) mit sechs Regeln, nachgerechnet aus den vollständigen Einzelkodierungen. Die SNR-Grenze steigt nur bei symmetrischen 4 und 5 Bit mit besserem Modellwert. Der Rang ist Modellwert plus Faktor mal SNR-Verlust. Bei erzwungenem Shaping hat eine zulässige Variante ohne SNR-Warnung Vorrang. Mehr Clips, übermäßige Spitzen, zu starke Verschlechterungen beim segmentalen SNR, beim schlechtesten Prozent oder vor Einsätzen und ungültige Messwerte bleiben Ausschlussgründe.

| Liste | SNR-Grenze 4/5 | Faktor | Intern | FB 1 | FB 2 | Mischung | FFT | Abgelehnt |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| Bisher | 1,00 | 0,080 | 36 | 0 | 0 | 0 | 0 | 0 |
| Erweitert | 1,00 | 0,080 | 31 | 4 | 0 | 1 | 0 | 0 |
| Erweitert | 1,25 | 0,080 | 30 | 3 | 3 | 0 | 0 | 0 |
| Erweitert | 1,50 | 0,080 | 30 | 3 | 3 | 0 | 0 | 0 |
| Erweitert | 1,25 | 0,025 | 25 | 5 | 4 | 2 | 0 | 0 |
| Immer aktiv | 1,25 | 0,025 | 0 | 5 | 13 | 6 | 1 | 11 |

Dynamisch und 16 Bänder gewinnen hier nie. Die Lockerung auf 1,50 dB ändert gegenüber 1,25 dB keine Auswahl. Die aktive Automatik findet bei 25 von 36 vollständigen Kodierungen ein zulässiges Profil. Die elf Ablehnungen betreffen vier 3-Bit-Fälle, fünf 6-Bit-Fälle sowie je einmal 3/2 und 5/3.

### Die zwölf Fälle mit 4 und 5 Bit

Alle zwölf überschreiten mit Feedback 2. Ordnung die alte Grenze um 0,048 bis 0,155 dB. Der Modellwert sinkt in allen zwölf. Die Tabelle zeigt das Ergebnis der erweiterten Automatik mit 1,25 dB und Faktor 0,025. Wenn Ordnung 2 alle Grenzen besteht und ein anderes Profil gewinnt, entscheidet der niedrigere Rang.

| Titel | Format | SNR-Verlust Ordnung 2 | Auswahl | Entscheidung zu Ordnung 2 |
| --- | --- | ---: | --- | --- |
| Kakao bei Lotte | 4Mono | 1,097 dB | Feedback 1 | Spitzenfehler |
| Kakao bei Lotte | 4LR | 1,073 dB | Feedback 1 | Spitzenfehler |
| Kakao bei Lotte | 4MS | 1,048 dB | Feedback 1 | Spitzenfehler |
| Kakao bei Lotte | 5Mono | 1,147 dB | Feedback 2 | gewählt |
| Kakao bei Lotte | 5LR | 1,155 dB | Feedback 1 | Vorgeräusch |
| Kakao bei Lotte | 5MS | 1,114 dB | Mischung 50 % | Spitzenfehler, Vorgeräusch |
| Satt und stolz | 4Mono | 1,073 dB | Feedback 2 | gewählt |
| Satt und stolz | 4LR | 1,067 dB | Mischung 50 % | Vorgeräusch |
| Satt und stolz | 4MS | 1,055 dB | Feedback 2 | gewählt |
| Satt und stolz | 5Mono | 1,111 dB | Feedback 1 | Vorgeräusch |
| Satt und stolz | 5LR | 1,142 dB | Internes Profil | Vorgeräusch |
| Satt und stolz | 5MS | 1,102 dB | Internes Profil | Vorgeräusch |

Der [echte Automatiktest](v29-auto.csv) läuft für beide Titel ab Frame 449.621 über 8.192 Frames mit festem Layout. Er vergleicht Kandidaten und Einzeldateien byteweise. Die bisherige Automatik wählt 35-mal das Ausgangsprofil und einmal Dynamisch. Die erweiterte Automatik wählt 25-mal das Ausgangsprofil und elfmal aktives Shaping. Mit der Vorgabe „immer aktiv“ entstehen 24 Dateien und zwölf Ablehnungen. Die Zeiten dieses Funktionstests schließen die unabhängige Prüfung ein.

Ein [separater Versuch](v29-weak.csv) kombiniert bei 2 und 3 Bit die interne Gewichtung mit sehr schwacher Rückführung und verwendet bei den anderen Bitbreiten dieselbe schwache Rückführung. Bei den zwölf abgelehnten Ausschnitten bestehen vier adaptive, sechs mit zwölf Pfaden und neun mit 24 Pfaden die Schutzprüfungen. Auch bei 24 Pfaden scheitern 5 Mono, 6 Mono und 6 M/S von „Kakao bei Lotte“ an Spitzenfehlern. Diese Variante bleibt im Testskript. Für einen Einsatz als zusätzliches Profil fehlen Volltests.

## Änderungs- und Prüfprotokoll

1. [Erste Prognose](v29-01-feedback2.csv) · 108 Paare, pro Kodierung 51,13 → 60,78 ms im Mittel der Mediane, +18,88 %. [Erster Volltest](v29-01-full.csv) mit 36 Ergebnissen.
2. [Berechnung direkt in der Suchschleife](v29-02-inline.csv) · 52,33 → 56,19 ms, +7,36 %. Alle 108 Kandidaten sind bytegleich zum ersten Versuch.
3. [Filtervergleich](v29-03-filters.csv) · 1.080 einzelne Kurztests. In der Reihenfolge der Varianten stehen Feedback 2, fünf Mischungen mit 0/25/50/75/100 % dynamischem Anteil und die Ordnungen 3/4/6/8. Von 0 bis 100 % steigt der mittlere gewichtete Fehler von −42,28 auf −41,42 dBFS, der SNR von 30,84 auf 31,15 dB. Kein pauschaler Vorteil durch stärkere Dynamik.
4. [Endstand](v29-04-release.csv) · 51,29 → 56,41 ms im Mittel der Mediane, 9,98 % mehr Zeit. Alle 108 Prognoseergebnisse sowie alle 36 Volltests mit Ordnung 2 stimmen byteweise mit dem ersten Versuch überein. Zeitunterschiede mit unverändertem Datenstrom sind kein Qualitätsgewinn.

Alle Versuche verwenden die beiden lokalen MP3s „Kakao bei Lotte“ und „Satt und stolz“ mit je 1.357.056 Frames bei 44,1 kHz. Chrome dekodiert das Quellmaterial. Node führt den JavaScript-Worker lokal aus. Die drei kurzen Ausschnitte starten bei Frame 0, 449.621 und 899.242. Bei den Zeitpaaren nach vier Aufwärmläufen für das erste Format und einem pro weiterem Fall folgen je vier Messungen in wechselnder Reihenfolge. Gemessen wird der Worker einschließlich Analyse und Nachsuche, ohne MP3-Import, Browsertransfer oder externe Dekoderprüfung. RSS erfasst den ganzen Prozess einschließlich paralleler Aufgaben. Der schnellste und langsamste Lauf werden bei der Medianbildung nicht berücksichtigt. Die Filtervorauswahl misst nur einmal nach dem Aufwärmen. Die JSON-Dateien neben den CSVs enthalten die jeweiligen Prüfsummen. Frühere Zwischenstände sind als Messungen dokumentiert, das aktuelle Skript verwendet beim erneuten Kodieren den jeweils vorhandenen Worker.

- [Paarprüfung](v29-pairs.cjs) · 8.900 vollständige Ausgangsfälle, 426.801 kontrollierte Codepaare einschließlich der eingeschränkten Suche. In 844 Fällen liegt deren Minimum über dem vollständigen Minimum. Die begrenzte Vorauswahl bleibt eine Näherung.
- [Kompatibilität](v29-compat.csv) · 252 Fälle aus V28 mit deaktivierter Neuerung erneut kodiert und byteweise verglichen. Weitere 108 synthetische Vergleiche. Das ADPX-Format und der Decoder bleiben unverändert.
- [Grenzfälle](v29-safety.cjs) · 768 Prüfungen einschließlich Stille, Impuls, Sättigung, Paketenden, Kanalbeziehungen und Abtastraten. [Anschlüsse](v29-joins.cjs) · unabhängige Wiederholung ab Sample null für zehn aktive Filter inklusive höherer Ordnungen und M/S.
- [Browser](v24-ui.cjs) · Einzelprofile, Automatik mit bis zu 21 Varianten, Abbruch, Vergleich, Download und JSON. Der Browser prüft die Bedienung und korrekte Dateien, die Hörpräferenz bleibt offen.

## Prüfung und Wiederholung

Aus dem Ordner `Projects/ADPCM_Decoder` genügt für die archivierten Werte `node tests/v29-results.cjs`. Für neue Audioläufe müssen Playwright und Chrome verfügbar sein und die beiden lokalen Quelldateien vorliegen. Neue Läufe schreiben die benannten Protokolle neu. Der abschließende Zeitvergleich läuft allein.

```powershell
node tests/v29-pairs.cjs
node tests/v29-safety.cjs
node tests/v29-joins.cjs
node tests/v29-compat.cjs
node tests/v29-auto.cjs
node tests/v29-weak.cjs
$env:ADPX_VERSION="29"
node tests/v24-ui.cjs
node tests/v29-bench.cjs 03-filters
$env:ADPX_JOBS="6"
foreach ($id in @(2,0,256,3,1,512,1024,2048,4,6,8)) {
    node tests/v29-bench.cjs "04-$id-full"
    if ($LASTEXITCODE) { throw "Fehler bei Profil $id" }
}
node tests/v29-bench.cjs 04-release
node tests/v29-results.cjs --write
node tests/v29-results.cjs
```
