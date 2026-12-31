# ADPX Studio V32b · Bandbreite und einzelne Spitzen

[Encoder öffnen](../Encoder_V32b.html) · [Masterplan E23 und E24](Masterplan_V29_V40.md#v32) · [V32 mit Wavelets](Quality_V32_Wavelets.md) · [Alle Gruppen und Formate](v32b-summary.csv)

## Empfehlung

**Die volle Bandbreite beibehalten und Spitzen unverändert lassen.** Bei 2 Bit senken 14 kHz den gewichteten Fehler in allen sechs Vollvergleichen um 0,018 bis 0,063 dB. Gleichzeitig sinkt der Signal-Rausch-Abstand (SNR) im Mittel um 0,207 dB und beide internen Hörmodelle bewerten die Rekonstruktion schlechter. Bei 3 Bit ergibt sich ebenfalls kein belastbarer Grund für eine automatische Begrenzung. Die beiden Titel reichen nicht für eine allgemeine Aussage über die Hörbarkeit.

Die [neue HTML-Datei](../Encoder_V32b.html) enthält alle Funktionen lokal. ADPX-Header, Datenrate, Kanäle, Abtastrate, Decoder und die bisherige Auswahl des Noise Shapings bleiben erhalten. Die beiden Versuche sind anfangs ausgeschaltet. [V32](../Encoder_V32.html) bleibt als Vergleich verfügbar.

## Bedienung

1. Wie bisher Format und Shaping wählen. Für die Versuche muss die V31-Messung aktiv sein.
2. Unter **Bandbreite** die adaptive Variante einschalten oder bei 2 Bit gezielt 14 kHz testen. Für 6 Bit bleibt die volle Bandbreite erhalten.
3. Unter **Einzelne Spitzen** Absenken, Verteilen oder beide Versuche wählen. Jeder Versuch beginnt mit demselben Original. Ein Vergleich mit beiden Spitzenverfahren und adaptiver Bandbreite kostet bis zu drei weitere Kodierungen.
4. Im Bericht steht, welche Ausgabe übernommen wurde und weshalb andere Varianten ausscheiden. Das JSON enthält die einzelnen Modellwerte, die Anzahl behandelter Samples, die Filterwechsel und die Messwerte für Spitzen. Die interne Nachsuche arbeitet bei einem Versuch auf dem vorbereiteten Signal. Die Endbewertung vergleicht wieder mit der unveränderten Quelle.

Zuerst ermittelt V32 den besten zulässigen Stream. Die Zusatzläufe übernehmen dessen Kanalaufteilung, Bitbreiten und Shaping. Sie werden getrennt geprüft. Bei unverändertem PCM oder einem Überlauf des Eingangsfilters entfällt der jeweilige Kodierlauf. In der Laborreihe wird auch eine begrenzte Variante mit Überlauf vermessen, um ihre Wirkung sichtbar zu machen.

Für die Übernahme muss ADPX-31.1 einen niedrigeren Wert ergeben. SNR, V28-Modell, Spitzenfehler, Clipping, Spektralfehler und Höhenfehler bei Einsätzen dürfen sich nicht verschlechtern. Der Fehler im schlechtesten Prozent darf höchstens um 0,05 dB steigen, das Vorgeräusch bei erkannten Einsätzen höchstens um 0,1 dB. Für erkannte Spitzen gelten zusätzlich die unten beschriebenen lokalen Prüfungen. Die bisherigen Profilgrenzen gelten weiter. Sind mehrere Varianten zulässig, gewinnt die mit dem niedrigsten V31-Wert. Der [separat gewichtete RMS-Fehler](weighted24.cjs) bleibt eine unabhängige Kontrolle und fließt nicht in diese Auswahl ein.

## Messaufbau

„Kakao bei Lotte“ und „Satt und stolz“ wurden lokal mit Chrome in je 1.357.056 Frames bei 44,1 kHz dekodiert. Alle 18 Modi wurden geprüft. Das sind 2 bis 6 Bit jeweils als Mono, L/R und M/S sowie 3/2, 4/2 und 5/3 M/S. Die Referenz verwendet die adaptive Suche mit gezielter Nachsuche, vier Anschlüssen, 16 Samples Rückgriff, variabler Vorausschau und Pfadvielfalt. Feedback zweiter Ordnung mit Shaping in der Vorausschau bleibt aktiv. Die zusätzliche Wavelet-Suche und die automatische Layoutwahl waren für die Musikmessungen aus.

Die Standardausschnitte haben je 8.192 Frames ab 0, 449.621 und 899.242. Bei den Versuchen zur Schrittweite und zu Spitzen kommt pro Titel ein Ausschnitt um das stärkste Sample beider Kanäle hinzu. Dieser Ausschnitt ist absichtlich auf Spitzen konzentriert. Bei Vergleichen zählen die Paare gleich viel. Die Unterschiede sind immer Versuch minus Referenz. Negative Werte bedeuten bei Fehlermaßen und Modellen eine Verbesserung, beim SNR eine Verschlechterung. Die Größenordnung des V31-Modells ist nicht in dB angegeben.

[Schrittweite](v32b-steps.csv) · [Spitzen](v32b-peaks.csv) · [Frequenzraster](v32b-grid.csv) · [Vollständige Titel vor Auswahl](v32b-full.csv) · [Auswahl des Encoders](v32b-release.csv) · [Serielle Zeitmessung](v32b-timing.csv)

## Vorbereitung der Schrittweite

Zuerst wurde nur die variable Tiefe aus V30 aus- und eingeschaltet. Die normale Vorausschau blieb in beiden Fällen aktiv. Von 144 Paaren ändern sich 72. Mit variabler Tiefe sinkt der gewichtete Fehler im Mittel um 0,0185 dB. Bei 2 Bit sind es 0,0541 dB, bei 3 Bit 0,0243 dB. Im Mittel der 15 Ausschnitte mit erkannten Spitzen bei 2 Bit sinkt der absolute Höhenfehler um 144 PCM-Einheiten. Zugleich nimmt die mittlere Abweichung des Spitzenzeitpunkts um 0,055 Samples zu. Die vorhandene Option bleibt für alle folgenden Vergleiche eingeschaltet.

## E23 · Bandbreite

Ein symmetrischer Tiefpass mit 161 Koeffizienten und Blackman-Fenster verarbeitet die Quelle um den jeweiligen Samplezeitpunkt. An den Rändern wird gespiegelt. Für den Übergangsbereich bleibt oberhalb der Grenzfrequenz ein Abstand von mindestens 3/160 der Abtastrate zur Nyquist-Frequenz. Bei 44,1 kHz sind das knapp 827 Hz. Die Filtermitte erzeugt keinen Zeitversatz. Bei einem isolierten Impuls kann dennoch Energie vor dem Ereignis auftreten.

Die Automatik untersucht alle 512 Samples ein Hann-Fenster von 1.024 Samples. Ab der Grenzfrequenz abzüglich des Übergangsbereichs dürfen je nach Bitbreite höchstens 0,25 %, 0,10 %, 0,04 % oder 0,015 % der Fensterenergie liegen. Der Kanal mit dem höheren Bandbreitenbedarf entscheidet für beide Kanäle. Die Umschaltung erfolgt mit einer halben Kosinuswelle über 512 Samples. Bei zu wenig Signal in beiden Kanälen oder fehlender geeigneter Grenzfrequenz bleibt die volle Bandbreite erhalten.

### Kurzvergleich vor der Schutzprüfung

Mittlere Änderung des gewichteten Fehlers in dB über je 18 Ausschnitte bei symmetrischen Formaten und sechs bei Hybridformaten. Ein Strich bezeichnet eine nicht getestete Kombination.

| Format | 8 kHz | 10 kHz | 12 kHz | 14 kHz | 16 kHz | 18 kHz | 20 kHz | Adaptiv | Vorsichtig |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| 2 | +2,571 | +0,492 | −0,201 | −0,151 | −0,042 | −0,025 | – | +0,030 | −0,087 |
| 3 | – | – | +0,345 | −0,008 | −0,033 | +0,007 | +0,029 | −0,025 | 0,000 |
| 4 | – | – | – | – | −0,053 | +0,076 | −0,004 | +0,007 | +0,014 |
| 5 | – | – | – | – | – | −0,039 | +0,021 | +0,013 | +0,021 |
| 6 | – | – | – | – | – | – | – | 0,000 | 0,000 |
| 3/2 | +6,489 | +1,607 | +0,088 | −0,237 | −0,074 | −0,012 | – | +0,656 | −0,056 |
| 4/2 | +9,881 | +3,503 | +0,548 | −0,031 | −0,026 | +0,066 | – | +1,648 | +0,066 |
| 5/3 | – | – | +2,318 | +0,161 | +0,081 | −0,027 | +0,038 | +0,353 | +0,038 |

Die erste Automatik nutzt das gesamte Raster des Kanals mit weniger Bits. Im Mittel aller 108 Paare steigt der gewichtete Fehler um 0,152 dB. Vor allem bei 4/2 M/S verliert die Mitte zu viel Bandbreite. Deshalb setzt der zweite Versuch eine Untergrenze nach dem Kanal mit mehr Bits. Die Untergrenzen für 2/3/4/5 Bit sind 14/16/18/20 kHz. Damit ändert sich der gewichtete Fehler über die 108 Paare um −0,006 dB. Nur diese vorsichtigere Variante (`careful`) ist im Browser als „Adaptiv testen“ verfügbar.

### Vollständige Titel vor der Schutzprüfung

| Versuch | Paare | Gewichteter Fehler niedriger | Δ gewichteter Fehler | Δ SNR | Δ V31 |
| --- | ---: | ---: | ---: | ---: | ---: |
| Adaptiv, alle Formate | 36 | 16 | −0,0019 dB | −0,0388 dB | +0,1264 |
| Davon 2 Bit | 6 | 6 | −0,0133 dB | −0,0666 dB | +0,2279 |
| Davon 3 Bit | 6 | 3 | +0,0058 dB | −0,0871 dB | +0,2745 |
| Feste 14 kHz bei 2 Bit | 6 | 6 | −0,0406 dB | −0,2073 dB | +0,5851 |
| Spitzen absenken | 36 | 15 | +0,0016 dB | +0,0003 dB | +0,0026 |
| Spitzen verteilen | 36 | 15 | +0,0014 dB | −0,0030 dB | +0,0025 |

Bei „Satt und stolz“ erzeugt die adaptive Filterung in elf Stereoformaten je einen Überlauf vor der Kodierung. Das betrifft auch die 14-kHz-Versuche für 2 Bit L/R und M/S. Die Laborwerte enthalten diese Fälle. In der Browserfassung verhindert bereits dieser eine Überlauf die Übernahme.

## E24 · Einzelne Spitzen

Der Test sucht lokale Maxima ab einem Betrag von 23.000. Die Amplitude muss den Effektivwert der umliegenden Samples um mehr als den Faktor 1,3 übersteigen. Zwischen zwei Marken liegen mindestens fünf Samples. Für die beiden Titel ergeben sich 146 bzw. 191 Marken in Mono und 293 bzw. 430 in Stereo. Alle Prüfungen verwenden dieselben Positionen und denselben Kanal wie die jeweilige Referenz.

Absenken entfernt 5 % des Anteils über 23.000, begrenzt auf 1,5 % der Spitze. Verteilen verschiebt denselben Betrag auf die direkten Nachbarn und erhält die vorzeichenbehaftete Summe. Wenn dabei ein Nachbar die ursprüngliche Spitze erreichen oder übersteigen würde, entfällt der Eingriff. Beide Kanäle verwenden denselben relativen Eingriff. Es gibt keine pauschale Kompression.

Die Messung erfasst den absoluten Höhenfehler und die Lage des höchsten Betrags innerhalb von ±2 Samples. Für das gleiche Fenster wird der absolute Energiefehler in dB ermittelt. Hinzu kommen die Zahl verschobener Maxima und der mittlere quadratische Fehler in den 2 ms vor der Marke. Bei der Auswahl dürfen diese Mittelwerte und die Zahl verschobener Maxima nicht steigen. Das ist keine Garantie für jede einzelne Spitze.

| Messpunkt | Höhenfehler in PCM-Einheiten | Energiefehler in dB | Zeitfehler in Samples | Fehler vor der Spitze in PCM² |
| --- | ---: | ---: | ---: | ---: |
| Absenken vor Kodierung gegen Quelle | 98,06 | 0,00865 | 0,05139 | 53,00 |
| Verteilen vor Kodierung gegen Quelle | 92,88 | 0,00074 | 0,06462 | 128,22 |
| Absenken nach Dekodierung, Δ gegen V32 | +6,98 | +0,00194 | +0,02715 | −20,70 |
| Verteilen nach Dekodierung, Δ gegen V32 | +5,01 | +0,00003 | +0,03476 | +177,07 |

Bei 2 Bit sinkt der Höhenfehler nach Dekodierung im Mittel um 20,89 bzw. 11,21 PCM-Einheiten. Gleichzeitig nimmt der Zeitfehler um 0,0164 bzw. 0,0092 Samples zu. Die mittlere Verbesserung der Spitzenhöhe allein rechtfertigt den Eingriff nicht.

## Auswahl und Laufzeit

In den [78 Vollausgaben](v32b-release.csv) waren 36 unverarbeitete Referenzen, 36 Ausgaben mit allen drei Versuchen und sechs getrennte Prüfungen für feste 14 kHz enthalten. **Kein Eingriff bestand auf einem vollständigen Titel alle Schutzprüfungen.** Alle 42 Ausgaben mit aktivierter Zusatzsuche blieben bytegleich mit den jeweiligen Referenzen. Die Spalten `careful`, `trim`, `spread` und `fixed` nennen je Datei die Ablehnungsgründe.

Für den [seriellen Vergleich](v32b-timing.csv) lief V32b einmal ohne Vorverarbeitung und einmal mit adaptiver Bandbreite und beiden Spitzenversuchen. Nach vier Aufwärmdurchläufen für das erste Paar und einem für jedes weitere Paar folgten vier Messungen in wechselnder Reihenfolge. Die Zeiten sind die Mittelwerte der Paarmediane über 108 Ausschnitte. Sie umfassen Kodierung, Nachsuche und Auswahl. Import und unabhängige Dekodierprüfung sind separat protokolliert. Die parallelen Volltests dienen der Qualitätsprüfung. Die Spalte `rss_mib` misst den Speicher des gesamten Node-Prozesses einschließlich der jeweils aktiven Worker.

| Format | Ohne Versuche | Mit Versuchen | Zeitfaktor | Geänderte Ausschnitte |
| --- | ---: | ---: | ---: | ---: |
| 2 Bit | 83,84 ms | 266,87 ms | 3,18× | 0 von 18 |
| 3 Bit | 114,68 ms | 361,46 ms | 3,15× | 1 von 18 |
| 4 Bit | 52,50 ms | 172,53 ms | 3,29× | 0 von 18 |
| 5 Bit | 64,90 ms | 208,03 ms | 3,21× | 0 von 18 |
| 6 Bit | 90,40 ms | 187,91 ms | 2,08× | 1 von 18 |
| 3/2 M/S | 119,33 ms | 378,27 ms | 3,17× | 1 von 6 |
| 4/2 M/S | 85,52 ms | 271,48 ms | 3,17× | 0 von 6 |
| 5/3 M/S | 100,17 ms | 323,77 ms | 3,23× | 0 von 6 |
| Alle | 84,66 ms | 253,55 ms | 2,99× | 3 von 108 |

In der Serienmessung wurden insgesamt 198 zusätzliche Kandidaten pro Durchgang kodiert. Bei 6 Bit bleibt die Bandbreite unverändert, auch wenn der Test die Automatik anfordert. Die drei übernommenen Varianten betreffen „Satt und stolz“.

| Format und Startframe | Verfahren | Δ gewichteter Fehler | Δ SNR | Δ V31 |
| --- | --- | ---: | ---: | ---: |
| 3 Bit Mono, 0 | Adaptiv | −0,0216 dB | +0,0083 dB | −0,0290 |
| 3/2 M/S, 0 | Adaptiv | +0,0149 dB | +0,0248 dB | −0,1345 |
| 6 Bit Mono, 899.242 | Absenken | −0,4782 dB | +0,2145 dB | −0,1327 |

Der gewichtete Fehler sinkt im Mittel über alle 108 Paare um 0,0045 dB. Der einzelne 6-Bit-Ausschnitt bestimmt fast den ganzen Mittelwert. Beim Hybridformat weicht die unabhängige Kontrolle von der Entscheidung beider interner Modelle ab. Ein Ausschnitt hat andere Startzustände und andere Suchgrenzen als der vollständige Titel. Seine Auswahl lässt sich nicht ohne erneute Prüfung auf die ganze Datei übertragen.

[Vergleich mit V28 und dem schnellen ersten Durchlauf](v32b-history.csv) · Bei den historischen V28-Messungen stimmen Titel, Modus, Länge und Dateigröße überein. Es liegen dafür keine PCM-Prüfsummen vor. Gegenüber [V28 mit Feedback zweiter Ordnung](all-modes-v28-feedback2.csv) beträgt die mittlere Abweichung des gewichteten Fehlers bei 2 Bit −0,176 dB und bei 3 Bit −0,399 dB. Diese Unterschiede stammen aus den früheren Suchverbesserungen. Ein zusätzlicher Klanggewinn durch V32b ist für die beiden vollständigen Titel nicht belegt.

## Prüfung und Reproduktion

Der [separate JavaScript-Decoder](verify-adpx.cjs) prüft Header, Länge, Füllbits und jedes rekonstruierte Sample. Die Kontrollen wurden anhand der Prüfsummen von PCM und ADPX den vorhandenen [V32-Ausschnitten](v32-screen.csv) und [Vollfassungen](v32-off-full.csv) zugeordnet. Die archivierten CSV-Dateien enthalten je nach Versuch die Laufzeiten, Prüfsummen und Fehlergrößen. `input_*` bewertet das vorbereitete PCM direkt gegen die Quelle, die entsprechenden Spalten ohne Präfix die ADPX-Rekonstruktion gegen dieselbe Quelle. Bei nicht erkannten Spitzen bleiben die zugehörigen Mittelwerte leer.

- [Signaltests](v32b-signals.csv) mit 16, 22,05, 32, 44,1 und 48 kHz. 1.980 Prüfungen mit konstantem Pegel, 22 Impulsversuche und zehn kombinierte Worker-Fälle bestanden. Der isolierte Impuls liegt bei allen Filtern am selben Sample. Mit 14 kHz bei 44,1 kHz sinkt seine Höhe von 32.767 auf 20.804. Der Fehler vor der Spitze beträgt 1.374.798 PCM². Das veranschaulicht die zeitliche Ausbreitung bei einem symmetrischen Filter.
- [Drei zusätzliche Kontrollsignale](v32b-signals.json) wurden gezielt für die Übernahme eines Versuchs gewählt. Für jedes davon wurde die ausgewählte Datei mit einer separaten V32-Kodierung des vorbereiteten PCM verglichen. Alle drei waren bytegleich. Die Fehler und der SNR der übernommenen Datei wurden unabhängig gegen das Original nachgerechnet. Diese synthetischen Kontrollen gehen nicht in die Musikstatistik ein.
- [786 weitere Grenzfälle](v29-safety.cjs) mit kurzen und unvollständigen Paketen, Stille, Sättigung, Stereo und Profilwechseln bestanden.
- [Browsertest](v32b-ui.json) mit synthetischem Signal, Umschalten der Versuche, Rückkehr zur vorherigen Ausgabe, A/B- und ABX-Bedienung sowie JSON-Export bestanden. Eine subjektive Hörprüfung mit unbekannten Titeln bleibt offen.

Aus `Projects/ADPCM_Decoder` lassen sich der Build, die technischen Tests und die archivierten Werte mit Node.js ohne Audiodateien prüfen.

```powershell
node tests/v32b-build.cjs
node tests/v32b-signals.cjs
node tests/v29-safety.cjs 32b
foreach ($stage in "steps","peaks","grid","full") { node tests/v32b-lab.cjs $stage --check }
foreach ($stage in "release","timing") { node tests/v32b-bench.cjs $stage --check }
node tests/v32b-results.cjs
```

Neue Messungen benötigen Chrome und Playwright, für die Musikversuche außerdem die beiden lokalen MP3s. Die Zeitmessung separat ohne parallele Messläufe starten. Nach neuen Laborläufen die abhängigen Auswertungen ebenfalls neu erzeugen.

```powershell
node tests/v32b-build.cjs --write
node tests/v32b-signals.cjs --write
$env:ADPX_VERSION="32b"
node tests/v24-ui.cjs
$env:ADPX_JOBS="7"
foreach ($stage in "steps","peaks","grid","full") { node tests/v32b-lab.cjs $stage }
node tests/v32b-bench.cjs release
node tests/v32b-bench.cjs timing
node tests/v32b-results.cjs --write
node tests/v32b-results.cjs
```
