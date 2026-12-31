# ADPX V31 · Impulse und Bass in der Fehleranalyse

[Masterplan](Masterplan_V29_V40.md#v31) · [V30 und Testeinstellungen](Quality_V30_Final.md) · [FFT-Vergleich](v31-resolution.csv) · [Einsatztests](v31-attacks.csv) · [Vollständige Titel](v31-probe.csv) · [Vergleiche je Titel und Format](v31-probe-deltas.csv)

**Fortsetzung** · Der [V31-Bericht zu E18 und E20](Quality_V31_Final.md) beschreibt das fertige Modell, die Browserfassung und den Vergleich der automatischen Auswahl. Dieser Bericht hält die vorangegangene Diagnose fest.

**Zwischenstand** · Die neue JavaScript-Analyse arbeitet getrennt vom [Encoder V30](../Encoder_V30.html). Für die Versuche bleiben dessen Kandidatenwahl, Noise Shaping und bisherige Qualitätswerte unverändert. Die neuen Gewichte sind Versuchswerte. Ein normierter Hörtest und eine Kalibrierung an unabhängigen Titeln stehen aus.

## E16 · Zeitliche und spektrale Auflösung

Der [FFT-Test](v31-resolution.cjs) vergleicht sechs Fensterlängen und drei Bandzahlen bei fünf Abtastraten. Er verwendet die FFT aus V30. Alle Fenster sind um dasselbe Sample zentriert. Die Differenz von Quelle und Rekonstruktion wird mit einem periodischen Hann-Fenster gewichtet. Am Dateirand zählt nur der gültige Teil zur Fensternormierung. Bei einem reellen Signal gehen die gespiegelten Frequenzen doppelt in die Energiebilanz ein, Gleichanteil und Nyquist jeweils einfach.

Alle 90 Kombinationen bestehen den Vergleich von Zeit- und Frequenzenergie mit einer absoluten Fehlerschranke von 10⁻¹⁰ in den normierten Tests. Identische Eingaben ergeben null. Weitere Prüfungen betreffen Gleichanteil, Nyquist, Impuls, Dateiränder, Fensterbreite und Symmetrie.

### Beispiel bei 44,1 kHz und 48 Bändern

| Samples | Belegte Bänder | Breite bei halber Leistung in ms | Impulsanteil 5 ms zuvor | Abstand 110 zu 165 Hz | µs je Fenster |
| ---: | ---: | ---: | ---: | ---: | ---: |
| 128 | 31 | 1,057 | 0,000 % | 0,0607 | 5,24 |
| 256 | 39 | 2,113 | 0,000 % | 0,1719 | 10,11 |
| 512 | 46 | 4,227 | 0,206 % | 0,4529 | 11,51 |
| 1024 | 48 | 8,453 | 36,791 % | 0,7104 | 22,61 |
| 2048 | 48 | 16,907 | 79,105 % | 0,7740 | 88,14 |
| 4096 | 48 | 33,814 | 94,389 % | 0,7060 | 184,86 |

**Impulsanteil** beschreibt, wie stark ein einzelner Impuls bereits in ein früher zentriertes Analysefenster hineinreicht, relativ zum Fenster direkt auf dem Impuls. Dadurch kann eine lange FFT ein Vorgeräusch vortäuschen. Die Zeitfenster zur Messung von Vorgeräuschen werden deshalb direkt im PCM getrennt.

**Abstand** ist die halbe Summe der absoluten Differenzen zwischen zwei auf Eins normierten Bandenergieverteilungen. Verglichen werden getrennte Sinustöne mit jeweils vier Anfangsphasen. Null bedeutet identische Verteilungen, eins vollständig getrennte Verteilungen. Bei 4.096 Samples und 44,1 kHz ergibt der Test für 32, 48 und 64 Bänder die Werte 0,369, 0,706 und 0,998. Das Ergebnis hängt auch von den Bandgrenzen ab. Es misst keine menschliche Hörschwelle.

### Wahl der beiden Fenster

Für die Diagnose werden die verfügbaren Zweierpotenzen gewählt, die auf einer logarithmischen Skala am nächsten an 6 und 80 ms liegen. Das kurze Fenster hat 32, das lange 64 Bänder. Die Bandgrenzen folgen der Frequenzabbildung aus V30. Für den Höhen- und Bassvergleich wird die jeweils nächste Grenze zu 4 kHz bzw. 200 Hz verwendet.

| Hz | Kurz in Samples | Lang in Samples | Höhen ab Hz | Bass unter Hz | Tonabstand lang |
| ---: | ---: | ---: | ---: | ---: | ---: |
| 16000 | 128 | 1024 | 3882,1 | 187,7 | 0,9866 |
| 22050 | 128 | 2048 | 3980,5 | 206,7 | 0,9999 |
| 32000 | 256 | 2048 | 4057,0 | 189,4 | 0,9866 |
| 44100 | 256 | 4096 | 3825,0 | 205,2 | 0,9981 |
| 48000 | 256 | 4096 | 4024,6 | 209,5 | 0,9908 |

## E17 · Fehler vor, beim und nach dem Einsatz

Der [Einsatztest](v31-attacks.cjs) übernimmt den Detektor aus V30. Er bestimmt die Position ausschließlich aus dem Original. Dazu sucht er in ansteigenden 2-ms-Abschnitten nach dem ersten Sample über der lokalen Schwelle. Die Rekonstruktion kann die Messstelle nicht verschieben. Die Dauern werden je Abtastrate in ganze Samples umgerechnet.

| Phase | Bereich relativ zum Beginn | Faktor für die Fehlerenergie |
| --- | --- | --- |
| Vorher | −5 ms bis vor 0 ms | 2 |
| Einsatz | 0 ms bis vor 4 ms | 1 |
| Nachher | 4 ms bis vor 24 ms | Von mindestens 0,25 zurück gegen 1 |

Bei aufeinanderfolgenden Einsätzen erhält der Einsatz selbst Vorrang, dann das Vorfenster und zuletzt der Nachlauf. Die Fenster überlappen sich nicht. Am Dateirand werden sie abgeschnitten. Fehlende Messbereiche bleiben unbewertet. Zusätzlich wird die größte Änderung des absoluten Spitzenwerts während eines Einsatzes ausgegeben.

Die Abschwächung direkt nach einem Einsatz beträgt bis zu 75 % und klingt mit einer Zeitkonstante von 6 ms exponentiell ab. Die Stärke wächst linear mit dem RMS-Pegel der ersten 4 ms bis 4.096 PCM-Einheiten. Die gewichtete Summe wird durch die Zahl der erfassten Samples geteilt. Die drei Phasen werden zusätzlich ohne Gewichtung ausgewiesen. Dieses einfache Modell für die zeitliche Maskierung ist eine zu prüfende Annahme.

**80 synthetische Fälle** mit bekanntem Zeitpunkt prüfen die Zuordnung an den Grenzen, steigende Fehlerpegel sowie Erhöhung und Absenkung der Spitze. Zusätzliche Tests prüfen fehlende Einsätze, beide Dateiränder, eng benachbarte Einsätze und Stereo. Bei 44,1 kHz erzeugt derselbe Fehler von 512 PCM-Einheiten vor dem Einsatz eine gewichtete mittlere Fehlerenergie von 409,92, beim Einsatz 204,96 und direkt danach 51,24. Nach weiteren 6 bzw. 18 ms sind es 148,41 bzw. 197,28. Diese Reihenfolge prüft die Umsetzung der gewählten Gewichte.

## Messung an beiden vollständigen Titeln

Der [Vergleich](v31-probe.cjs) nutzt die Einstellungen der Läufe [V30b](v30-06-16-full.json) und [V30](v30-19-release-full.json) mit Feedback 2. Ordnung. Die Messung prüft die Prüfsummen von PCM und ADPX, die unabhängige Dekodierung und die Anzahl der vom V30-Detektor erkannten Einsätze. 36 Paare ergeben 54 verschiedene Streams. Die 18 bytegleichen Paare benötigen nur eine Analyse je Paar.

Die Tabelle zeigt V30 minus V30b in dB. Kleinere Fehlerwerte sind günstiger. Die Spalten **Vor**, **Einsatz** und **Nach** messen ausschließlich ihre jeweiligen Zeitfenster. **Gewichtet** verwendet die oben definierten Zeitgewichte. **Höhen** und **Bass** messen den Fehler im kurzen bzw. langen FFT-Fenster mit Mittelpunkt auf dem Einsatz. Überlappungen der FFT-Fenster sind möglich.

| Bit | Paare | Vor | Einsatz | Nach | Gewichtet | Höhen | Bass |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| 2 | 6 | −0,047 | −0,140 | −0,053 | −0,072 | −0,211 | +0,263 |
| 3 | 6 | −0,060 | −0,124 | −0,078 | −0,081 | −0,182 | −0,041 |
| 4 | 6 | 0,000 | 0,000 | 0,000 | 0,000 | 0,000 | 0,000 |
| 5 | 6 | 0,000 | 0,000 | 0,000 | 0,000 | 0,000 | 0,000 |
| 6 | 6 | 0,000 | 0,000 | 0,000 | 0,000 | 0,000 | 0,000 |
| 3/2 | 2 | −0,044 | −0,173 | −0,059 | −0,081 | −0,203 | −0,052 |
| 4/2 | 2 | +0,074 | −0,034 | −0,029 | +0,004 | +0,059 | +0,106 |
| 5/3 | 2 | +0,002 | −0,073 | 0,000 | −0,010 | −0,072 | +0,190 |
| Alle | 36 | −0,016 | −0,059 | −0,027 | −0,030 | −0,078 | +0,051 |

**17 von 18 veränderten Dateien** haben eine geringere zeitlich gewichtete Fehlerenergie. Die Ausnahme ist „Kakao bei Lotte“ in 4/2 M/S mit +0,015 dB. Bei der Messung vor dem Einsatz gewinnen 13 von 18. V30 wertet die letzten 2 ms vor dem Einsatz aus, der neue Versuch bis zu 5 ms. Deshalb können Anzahl und Reihenfolge der auffälligen Fälle von den [V30-Werten](Quality_V30_Final.md) abweichen.

| Titel | Format | Anstieg vor dem Einsatz in dB |
| --- | --- | ---: |
| Kakao bei Lotte | 4/2 M/S | +0,1118 |
| Kakao bei Lotte | 3/2 M/S | +0,0469 |
| Satt und stolz | 4/2 M/S | +0,0369 |
| Satt und stolz | 5/3 M/S | +0,0127 |
| Kakao bei Lotte | 3 Bit L/R | +0,0007 |

**Bass gesondert prüfen.** Bei 2 Bit steigt der Fehler unter rund 205 Hz in fünf von sechs Dateien, im Mittel um 0,263 dB. Bei 3 Bit sinkt er im Mittel um 0,041 dB. Die Streuung ist groß. „Satt und stolz“ in 3 Bit L/R liegt um 0,6285 dB höher, „Kakao bei Lotte“ in 3 Bit M/S um 0,6081 dB niedriger. Diese Werte betreffen lange Fenster um die Einsätze. Sie messen weder den Basspegel des ganzen Titels noch die Hörbarkeit der Unterschiede.

Die Analyse einschließlich PCM-Umwandlung benötigte im parallelen Test im Mittel 463 ms pro eindeutigem Stream. Für die spätere Auswahl sollten die Versuche bei 2 Bit die Bassfehler und bei 4/2 M/S die Vorgeräusche beider Titel zusätzlich zum bisherigen Gesamtwert verfolgen. Eine automatische Ablehnung allein anhand der neuen Messwerte wäre verfrüht.

## Prüfungen und Reproduktion

Die drei Prüfungen mit `--check` laufen lokal in `Projects/ADPCM_Decoder` ohne Titel und Browser. Die beiden ersten berechnen die Testsignale erneut, die dritte prüft die gespeicherten Vollmessungen und ihre Zuordnung zu den Vorgängern.

```powershell
node tests/v31-resolution.cjs --check
node tests/v31-attacks.cjs --check
node tests/v31-probe.cjs --check
```

Ohne `--check` werden die Messprotokolle neu erzeugt. Die [FFT-Zeit](v31-resolution.json) ist der Median von fünf Durchläufen mit je 16 Fenstern, die [Einsatzzeit](v31-attacks.json) der Median von fünf Durchläufen mit je vier vollständigen Diagnosen. Die [Vollmessung](v31-probe.json) mit sechs parallelen Jobs benötigt Playwright, Chrome und die beiden lokalen MP3s. Sie protokolliert Import, Kodierung, Prüfung und Analyse inklusive PCM-Umwandlung getrennt. Für Geschwindigkeitsvergleiche des Encoders gilt weiterhin die [serielle V30-Messung](v30-14-timing.csv).

**Offen** bleiben insbesondere die Prüfung tonaler Fehler bei gleicher Gesamtenergie (E18), die Kalibrierung und gemeinsame Bewertung (E20) sowie die Hörvergleiche. Erst danach lässt sich entscheiden, welche Teile bei der Auswahl der Pfade helfen.
