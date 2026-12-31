# ADPX Studio V31 · Tonstörungen und gemeinsame Bewertung

[Encoder V31 öffnen](../Encoder_V31.html) · [Masterplan](Masterplan_V29_V40.md#v31) · [E16 und E17](Quality_V31.md) · [Referenz V30](Quality_V30_Final.md) · [Zusammenfassung](v31-summary.csv)

## Was sich beim Kodieren ändert

V31 analysiert den vollständig rekonstruierten Kandidaten. Der [bisherige Encoder](../Encoder_V30.html) bleibt verfügbar. ADPX-Dateiaufbau, Decoder und die Berechnung des alten Modellwerts bleiben gleich. Die beiden neuen Bewertungen sind nur mit Werten derselben Modellversion vergleichbar. **Kleinere Werte sind günstiger.** Die Punktzahl kann über 100 liegen und ist weder eine Hörnote noch eine Dezibelangabe.

Unter **Qualitätsmodell** gibt es drei Einstellungen.

| Einstellung | Verhalten |
| --- | --- |
| **V31 messen · wie V30 wählen** | Voreinstellung. Jeder Kandidat bekommt zusätzlich den neuen Wert. Die bisherige Entscheidung bleibt erhalten. |
| **V31 für Automatik · Versuch** | Bei automatischem Shaping oder Stereoformat wählt der neue Wert unter den zulässigen Kandidaten. Bei festem Profil und Format wird nur gemessen. |
| **Nur V30** | Bisherige Bewertung und Auswahl ohne zusätzliche Analyse. |

Für den Vergleich zuerst das gewünschte Format und eine Shaping-Automatik wählen. Den ersten Durchlauf mit der Voreinstellung kodieren. Für den zweiten Durchlauf nur das Qualitätsmodell auf **V31 für Automatik · Versuch** ändern. Im Verlauf die beiden Ausgaben pegelangepasst vergleichen. Im JSON-Protokoll stehen für jeden Kandidaten die bisherigen Werte, die V31-Rohwerte, effektiven Gewichte, Punkte, Laufzeiten, Zulässigkeit und Auswahl. Zusätzlich zeigt die Oberfläche die Einzelbeiträge des Gewinners.

Die vorhandenen Schutzgrenzen gelten auch im Versuch. Ein Kandidat ohne SNR-Warnung hat Vorrang. Bei erzwungenem Shaping kann die neutrale Referenz nicht gewinnen. Der V31-Wert ersetzt nur die Rangfolge innerhalb der zulässigen Gruppe. Die eigentliche Pfadsuche und gezielte Nachsuche benutzen weiterhin ihre bisherigen Kosten. Der neue Wert wird für dieselbe Ausgabe nur einmal nach der Rekonstruktion berechnet.

## E18 · Stabile Töne und periodische Fehler

Der [Analysator](v31-model.cjs) untersucht den tatsächlichen PCM-Fehler je Kanal. Er wählt die nächste Zweierpotenz zu 40 ms, begrenzt auf 256 bis 4.096 Samples. Das Hann-Fenster wandert in halben Fensterlängen. Die Energie wird auch an den Rändern auf die gültigen Fensteranteile bezogen.

- **Konzentration** misst den Energieanteil der stärksten lokalen Spektrallinie und ihrer beiden Nachbarwerte. Gleichanteil wird bei der Liniensuche ausgelassen.
- **Stabilität** bewertet eine Linie, die im vorigen Fenster höchstens einen FFT-Wert entfernt lag. Es zählt der kleinere der beiden Energieanteile.
- **Periodizität** sucht lokale Maxima der normierten zirkulären Autokorrelation bis zu einem Viertel der Fensterlänge. Die Auswertung beginnt bei einer Verzögerung von mindestens zwei Samples und mindestens 0,2 ms. Erst Werte über 0,35 gehen anteilig ein.

Die tonale Fehlerenergie verwendet 40 % Konzentration, 25 % Stabilität und 35 % Periodizität. Die Beiträge werden mit der Fehlerenergie des jeweiligen Fensters gewichtet. Die angezeigte Frequenz ist die Mitte des stärksten FFT-Werts bei mindestens 15 % Konzentration. Sie ist eine Ortungshilfe. Die Analyse kann auch Fehler an bereits im Signal vorhandenen Tönen erfassen.

### Fehler gleicher Energie

Je Abtastrate wurden Fehler mit rund 256 PCM-Einheiten RMS auf dieselbe synthetische Stereovorlage addiert. Die vier strukturierten Fälle sind ein 997-Hz-Ton, ein Pfeifton bei 4.777 Hz, vier Harmonische ab 320 Hz und eine wiederholte Folge aus 41 Pseudozufallswerten. Der RMS-Unterschied gegenüber dem Rauschen bleibt jeweils unter 0,1 PCM-Einheiten.

**Der Tonanteil liegt in allen 20 Vergleichen mehr als viermal so hoch wie bei breitbandigem Rauschen.** Die Tabelle zeigt den gesamten Modellwert mit allen verfügbaren Anteilen.

| Abtastrate | Rauschen | 997 Hz | 4.777 Hz | Harmonische | Folge |
| ---: | ---: | ---: | ---: | ---: | ---: |
| 16000 | 45,26 | 40,79 | 43,74 | 47,04 | 49,72 |
| 22050 | 43,47 | 40,74 | 42,78 | 46,39 | 48,84 |
| 32000 | 42,07 | 40,43 | 43,35 | 46,96 | 47,50 |
| 44100 | 40,23 | 40,68 | 43,30 | 47,63 | 45,27 |
| 48000 | 39,89 | 42,66 | 43,36 | 47,98 | 45,49 |

Der Gesamtwert liegt in 15 von 20 Fällen über dem des Rauschens. Bei 16 und 22,05 kHz liegen beide Einzeltöne darunter, bei 32 kHz der 997-Hz-Ton. Breitbandiges Rauschen kann gleichzeitig in mehr Maskierungsbändern auffallen. Das erklärt einen Teil des Unterschieds. Eine allgemeine Rangfolge der Hörbarkeit ist mit diesen Tests nicht belegt.

## E20 · ADPX-31.1

Die [Kalibrierung](v31-calibrate.cjs) nutzt eine feste 320-ms-Stereovorlage mit einem Einsatz, Tönen und deterministischem Rauschen bei 44,1 kHz. Für den Tonanteil dient die Version mit 997-Hz-Fehler als Bezug, für die anderen Anteile die mit Rauschen. Beide haben einen Fehlerpegel von rund 256 PCM-Einheiten RMS. Die Musikbeispiele gehen nicht in die Kalibrierung ein.

| Anteil | Gewicht | Rohwert |
| --- | ---: | --- |
| Maskierung | 30 % | Bisheriger über die Bänder gemittelter logarithmischer Fehler relativ zur geschätzten Maskierung |
| Töne und Periodik | 20 % | Tonale Fehlerenergie aus E18 |
| Einsätze | 15 % | Gewichtete Fehlerenergie vor, während und nach Einsätzen aus [E17](Quality_V31.md) |
| Frequenzgewichtung | 15 % | Fehlerenergie mit einer breiten Empfindlichkeitskurve mit Übergängen bei 500 und 7.500 Hz |
| Stereobild | 10 % | Summe der quadrierten Abweichungen für Pegel, Phase und Kohärenz, jeweils geteilt vor dem Quadrieren durch 6 dB, 45° und 0,25 |
| Schlechteste Abschnitte | 5 % | Lineares Fehlermaskierungsverhältnis im schlechtesten Prozent der bisherigen Fenster |
| SNR-Strafe | 5 % | Fehlerenergie geteilt durch Signalenergie |

Für jeden vorhandenen Rohwert `x` liefert `50 × log10(1 + 9 × x / Bezugswert)` bei null Fehler null Punkte und beim eigenen Bezugswert 50 Punkte. Die [festen Bezugswerte](v31-cases.json) gelten für die gesamte Version. Fehlende Messgrößen werden ausgelassen und die übrigen Gewichte auf 100 % normiert. Das betrifft insbesondere Mono, vollständige Stille und fehlende Einsätze. Die [unabhängige frequenzgewichtete RMS-Kontrolle](weighted24.cjs) bleibt außerhalb des Modells. Die Bass- und Höhenmessungen aus E16 bleiben separate Diagnosen.

Die [100 synthetischen Fälle](v31-cases.csv) prüfen unter anderem identische Ein- und Ausgabe, sieben zunehmende Rauschpegel, einen Fehler kurz vor und direkt auf dem Einsatz, Kanaltausch, Dekorrelation, Mono und Stille. Der Browser-Worker und die getrennte JS-Rechnung ergeben dieselben Werte. Die Kalibrierung schafft eine gemeinsame Skala für diese Testsignale. Sie ist keine Anpassung an Hörurteile.

## Ergebnisse auf beiden Titeln

Die [Vollmessung](v31-score.csv) berechnet die [18 Formate beider Titel](v31-score-deltas.csv) für die Einstellungen aus V30b und V30 unter derselben neuen Modellversion. Je Titel wurden 1.357.056 Frames bei 44,1 kHz ausgewertet. Für 36 Vergleichspaare gibt es 54 verschiedene ADPX-Streams. Alle stimmen mit den archivierten Bytes, dem unabhängig dekodierten PCM und den bisherigen Modellwerten überein. E17 sowie die Höhen- und Basswerte stimmen mit der [vorherigen Diagnose](v31-probe.csv) überein.

Die Tabelle zeigt V30 minus V30b in V31-Punkten. Die drei Einzelspalten sind ausgewählte Beiträge zum Gesamtwert. Die Differenzen beschreiben die bereits in V30 geänderten Suchpfade. Das reine Messen in V31 verändert die Audiodaten nicht.

| Bit | Paare | Gesamt | Töne | Einsätze | Frequenz | Besser | Schlechter |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| 2 | 6 | −0,2084 | −0,0054 | −0,0527 | −0,0561 | 6 | 0 |
| 3 | 6 | −0,4057 | −0,0004 | −0,0556 | −0,1365 | 6 | 0 |
| 4 | 6 | 0,0000 | 0,0000 | 0,0000 | 0,0000 | 0 | 0 |
| 5 | 6 | 0,0000 | 0,0000 | 0,0000 | 0,0000 | 0 | 0 |
| 6 | 6 | 0,0000 | 0,0000 | 0,0000 | 0,0000 | 0 | 0 |
| 3/2 | 2 | −0,3511 | +0,0038 | −0,0551 | −0,1158 | 2 | 0 |
| 4/2 | 2 | −0,0603 | −0,0006 | +0,0025 | −0,0233 | 2 | 0 |
| 5/3 | 2 | −0,1121 | +0,0004 | −0,0045 | −0,0445 | 2 | 0 |
| Alle | 36 | −0,1314 | −0,0008 | −0,0212 | −0,0423 | 18 | 0 |

Bei allen 18 geänderten Dateien sinkt der neue Gesamtwert. Die 18 übrigen Dateien sind bytegleich. Bei 3 Bit erklärt die Tonstörung nur einen sehr kleinen Teil des Unterschieds. Auch das [Bassproblem bei 2 Bit und die Vorgeräusche bei 4/2](Quality_V31.md) bleiben als eigene Prüfpunkte bestehen. Die Vollmessung mit sechs parallelen Jobs benötigte für die Zusatzanalyse im Mittel 1.027 ms je unterschiedlichem Stream einschließlich PCM-Umwandlung. Für den Laufzeitvergleich zählt die serielle Messung.

## Laufzeit und Auswahl

[Serieller Vergleich](v31-timing.csv) mit festem Feedback 2, beiden V30-Suchoptionen, vier Anschlüssen und 16 Samples Rücksprung. Für jeden Titel drei Ausschnitte von 8.192 Frames ab 0, 449.621 und 899.242, je 18 Formate. Vier aufgewärmte Messungen pro Variante mit wechselnder Reihenfolge. Die Tabelle zeigt das Mittel der Fallmediane. Die V31-Voreinstellung ergibt in allen 108 Paaren dieselben Bytes wie V30.

Der getrennte [Auswahlversuch](v31-choice.csv) verwendet die gleichen Ausschnitte, ein festes Format und die Automatik mit sieben Profilen einschließlich der internen Gewichtung. Er vergleicht die bisherige mit der neuen Auswahl. Alle Kandidaten durchlaufen dieselben Schutzprüfungen. Für jedes Paar werden die Werte sämtlicher Kandidaten auf Übereinstimmung geprüft. Für die Qualitätsdifferenzen der gewählten Ausgaben gilt V31-Auswahl minus bisherige Auswahl. Negative Fehlerdifferenzen sind günstig. Die Zeitspalten gehören ausschließlich zum seriellen Vergleich.

| Bit | V30 in ms | V31 in ms | Mehrzeit | Geänderte Ausgaben | Δ unabhängiger Fehler in dB | Δ SNR in dB |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| 2 | 74,49 | 79,10 | +6,18 % | 7 / 18 | −0,0045 | −0,0023 |
| 3 | 104,80 | 107,84 | +2,90 % | 3 / 18 | +0,0701 | −0,0078 |
| 4 | 45,14 | 51,49 | +14,06 % | 4 / 18 | −0,1729 | −0,0826 |
| 5 | 54,71 | 59,24 | +8,27 % | 7 / 18 | +0,1188 | +0,0955 |
| 6 | 79,62 | 86,18 | +8,23 % | 0 / 18 | 0,0000 | 0,0000 |
| 3/2 | 106,59 | 113,46 | +6,44 % | 1 / 6 | +0,0563 | +0,0287 |
| 4/2 | 72,11 | 77,12 | +6,94 % | 3 / 6 | −0,0054 | −0,0501 |
| 5/3 | 90,94 | 94,74 | +4,19 % | 1 / 6 | −0,1073 | −0,0463 |
| Alle | 74,78 | 79,82 | +6,75 % | 26 / 108 | −0,0012 | −0,0033 |

**Entscheidung.** In 26 von 108 Ausschnitten wechselt das Profil. Der eigene V31-Wert sinkt in allen 26 Fällen. Die unabhängige Fehlerkontrolle gewinnt 13-mal und verliert 13-mal. Im Mittel beträgt die Differenz über alle Ausschnitte nur −0,0012 dB. Der bisherige Modellwert steigt in 25 der 26 Fälle. Die Clipzahl bleibt für jedes Paar gleich, der maximale Samplefehler steigt bei elf Paaren.

Die Spannweite ist besonders bei 5 Bit relevant. Ab Frame 449.621 sinkt der gewichtete Fehler von „Satt und stolz“ in M/S um 2,034 dB und steigt bei „Kakao bei Lotte“ in L/R um 2,276 dB. Am Anfang von „Kakao bei Lotte“ steigt bei 5 Bit L/R die bisherige Vorgeräuschmessung gegenüber der alten Auswahl um 3,98 dB auf −65,91 dBFS. Die Schutzgrenzen prüfen gegen die neutrale Referenz des jeweiligen Formats. Sie garantieren deshalb keinen gleichbleibenden Vorgeräuschwert gegenüber einem anderen Shaping-Profil.

Der Versuch hat keine hinreichende Grundlage für einen Wechsel der Voreinstellung geliefert. Die Auswahldifferenzen wurden an Ausschnitten geprüft. Bei den vollständigen Titeln wurde die Bewertung fester Profile verglichen, keine vollständige Suche über alle sieben Profile. Die Versuche mit beiden Titeln erlauben keine allgemeine Aussage über die Hörbarkeit.

## Prüfungen und Reproduktion

Im Verzeichnis `Projects/ADPCM_Decoder` prüfen diese Befehle das HTML, die Kalibrierung, die synthetischen Fälle und die archivierten Messungen ohne lokale Musikdateien.

```powershell
node tests/v31-build.cjs
node tests/v31-calibrate.cjs
node tests/v31-cases.cjs --check
node tests/v31-score.cjs --check
node tests/v31-results.cjs
```

Der [Builder](v31-build.cjs) setzt die eigenständige HTML-Datei aus V30 und den JS-Quellen für die Analyse zusammen. Zum Öffnen reicht ein Browser. Für neue Messungen die beiden lokalen MP3s, Node.js, Playwright und Chrome bereitstellen. Die folgenden Befehle schreiben die jeweiligen Protokolle neu.

```powershell
node tests/v31-build.cjs --write
node tests/v31-cases.cjs
node tests/v29-safety.cjs 31
$env:ADPX_VERSION="31"
node tests/v24-ui.cjs
$env:ADPX_JOBS="6"
node tests/v31-score.cjs
node tests/v31-bench.cjs choice
node tests/v31-bench.cjs timing
node tests/v31-results.cjs --write
node tests/v31-results.cjs
```

Der [Browsertest](v31-ui.json) prüft unter anderem die 21 Kandidaten der kombinierten Automatik, alle drei Modelloptionen, erzwungenes Shaping, JSON-Export und A/B-Funktionen. Der [Sicherheitstest](v29-safety.cjs) umfasst 786 Fälle. Verdeckte Hörtests und unabhängige Titel stehen noch aus. Die schnelle Näherung für die Pfadsuche bleibt offen, bis sich die Vorteile der Bewertung bei der Auswahl bestätigen.
