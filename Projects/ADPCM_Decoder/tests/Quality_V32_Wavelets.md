# ADPX Studio V32 · Wavelet-Nachsuche für 2 und 3 Bit

[Encoder V32 öffnen](../Encoder_V32.html) · [Masterplan](Masterplan_V29_V40.md#v32) · [Erster Haar-Versuch](Quality_V32.md) · [V31](Quality_V31_Final.md) · [Messwerte je Ausgabe](v32-deltas.csv) · [Gruppenauswertung](v32-summary.csv)

## Was sich für die Kodierung ändert

Die **Wavelet-Nachsuche** ist ein abschaltbarer Zusatz für die 2- und 3-Bit-Kanäle einschließlich 3/2, 4/2 und 5/3 M/S. Sie nutzt die Fehler der bereits kodierten Datei, um eine weitere Suche an kurzen, auffälligen Stellen zu starten. Das Original-PCM, das ADPX-Format und der Decoder bleiben unverändert.

**Empfehlung.** Für den normalen Einsatz die bisherige Suche verwenden. Bei 3 Bit senkt die Zusatzsuche den unabhängigen gewichteten RMS-Fehler im Mittel nur um 0,00227 dB mit Coiflet 1 und 0,00246 dB mit Haar. Bei 2 Bit steigt er im Mittel mit beiden Filtern geringfügig. Ein Hörvorteil wurde bisher nicht nachgewiesen. Beim Öffnen bleibt die Option aus.

1. **Schnell + gezielt · adaptiv** wählen, **Gezielte Nachsuche** und die Messung mit V31 aktiv lassen. Die klassischen 2- und 3-Bit-Profile sind ausgenommen.
2. Für den gemessenen Vergleich **Feedback 2. Ordnung**, **Shaping in der Vorausschau**, **Pfadvielfalt**, **Variable Vorausschau**, vier Anschlüsse und **16 Samples zurück** einstellen. Die Stereo-Automatik war ausgeschaltet.
3. Zuerst **Aus · wie V31** kodieren. Danach bei identischen Einstellungen **Coiflet 1** oder **Haar** wählen. Im Ergebnis und Verlauf ist zu sehen, ob die bisherige Ausgabe beibehalten wurde. Das JSON enthält pro Kandidat die Fensterzahl, Dauer, übernommenen Vorschläge und den Grund für die Entscheidung.

**Nur V30** deaktiviert die Zusatzsuche, weil die Sicherheitsprüfung das V31-Modell benötigt. Bei aktivierter Stereo- oder Shaping-Automatik werden die Schutzregeln je Kandidat geprüft. Die zusätzliche Suche kann daher auch die Auswahl zwischen Profilen ändern.

## E21 · Auswahl des Filters

Der [Vergleich](v32-compare.cjs) umfasst 225 Kombinationen. Bei fünf Abtastraten wurden jeweils die FFT und vier Verfahren mit elf Filterkennungen geprüft. Die [Testsignale und Kriterien](Quality_V32.md) folgen der zweiten Haar-Messung mit 256 Kalibrierblöcken je Verfahren und Rate. Für jede Methode gibt es insgesamt 640 Störungen und 320 Kontrollblöcke. Der FFT-Kontrolllauf stimmt bei allen fünf Abtastraten mit den archivierten Messwerten überein.

Die [JS-Filterbank](v32-wavelets.cjs) verwendet die Kennungen und mathematischen Filterwerte aus den [PyWavelets-Koeffiziententabellen](https://github.com/PyWavelets/pywt/blob/main/pywt/_extensions/c/wavelets_coeffs.template.h) und die dortige [Zuordnung der Analyse- und Synthesefilter](https://github.com/PyWavelets/pywt/blob/main/pywt/_extensions/c/wavelets.c). Die Faltung ist als vorwärts laufendes Skalarprodukt geschrieben. Die Coiflet-Werte sind auf die Tiefpasssumme √2 skaliert. Bei Biorthogonalität unterscheiden sich Analyse- und Synthesefilter. Es ist keine Python-Installation erforderlich.

**Daubechies.** D4, D6 und D8 können die Filterlänge bezeichnen. Dafür stehen hier db2, db3 und db4. Die Kennungen db4, db6 und db8 entsprechen 8, 12 und 16 Koeffizienten. Haar ist db1.

| Filter | DWT | SWT | Wavelet-Pakete | FFT + SWT | Fehlalarme FFT + SWT | Geänderte Treffer FFT + SWT | µs FFT + SWT |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| db1 | 489 | 508 | 510 | 530 | 16 | 6 | 666,26 |
| db2 | 472 | 495 | 456 | 520 | 17 | 4 | 698,72 |
| db3 | 468 | 492 | 429 | 512 | 16 | 1 | 736,99 |
| db4 | 460 | 467 | 407 | 502 | 19 | 5 | 777,80 |
| db6 | 441 | 469 | 369 | 505 | 15 | 0 | 862,24 |
| db8 | 434 | 451 | 317 | 488 | 16 | 3 | 950,95 |
| sym4 | 467 | 485 | 461 | 515 | 17 | 5 | 780,80 |
| sym6 | 460 | 475 | 455 | 507 | 17 | 2 | 908,44 |
| coif1 | 469 | 508 | 479 | 524 | 12 | 2 | 737,54 |
| coif2 | 470 | 492 | 437 | 519 | 16 | 1 | 862,67 |
| bior2.2 | 498 | 495 | 400 | 528 | 21 | 1 | 736,72 |

Die vier Verfahrensspalten zeigen Treffer von 640. Die letzten Spalten zeigen Fehlalarme von 320, Änderungen der Entscheidung bei Verschiebung um ein Sample und die mittlere Zeit pro 4.096 Samples. Die [Rohdaten](v32-comparison.csv) enthalten zusätzlich Speicherbedarf der typisierten Puffer, Einzelergebnisse für Impulse und kurze Störungen, Schwellen und die Empfindlichkeit gegenüber Verschiebungen. Bei der Laufzeitmessung der Kombination wird die FFT neu berechnet. Der Vergleich benutzt den Median von fünf Durchläufen mit jeweils acht Blöcken pro Abtastrate. Die generische Implementierung benötigt andere Laufzeiten als der zuerst direkt für Haar geschriebene Versuch.

**Filterentscheidung.** FFT allein erkennt 493 Störungen bei 20 Fehlalarmen. Mit Haar kommt die Kombination auf 530 bei 16 Fehlalarmen. Mit Coiflet 1 sind es 524 bei 12 Fehlalarmen. Beide SWT-Varianten allein erreichen 508 Treffer. Die SWT allein ändert bei keiner Filterfamilie die Entscheidung nach einer Verschiebung um ein Sample. Die Unterschiede zwischen Haar und Coiflet reichen nicht für eine allgemeine Rangfolge. Beide kommen in den Kodiertest.

## Wie die Nachsuche arbeitet

1. Der Encoder erzeugt zunächst die vollständige Ausgabe wie V31. Bei eingeschalteter Option sichert er vor der regulären Nachsuche die veränderlichen Codes und Fehlerhistorien. Wird die reguläre Nachsuche verworfen, stellt er diese Daten vor dem Zusatzversuch wieder her.
2. Für geeignete Kanäle wird der Fehler zwischen Eingabe und rekonstruiertem Kanal in zwei stationäre Detailstufen zerlegt. Am Anfang und Ende wird die Quelle symmetrisch fortgesetzt. Die Filter werden über ihren Energieschwerpunkt zeitlich ausgerichtet. Bei M/S bleiben Mitte und Seite getrennt. Die Bewertung des gesamten Streams erfolgt auf dem zurückgerechneten L/R-Signal.
3. Die bisherige FFT-Risikobewertung und lokale Fehlerstärke bestimmen die Ausgangsreihenfolge. Zusätzlich zählt der Anteil der Detailenergie am Fehler. Übersteuerungen behalten Vorrang. Der Encoder prüft weitere 6 % der 256-Sample-Blöcke pro geeignetem Kanal mit 16 Pfaden, vier Anschlüssen und 16 Samples Vorlauf. Die Detailenergie beeinflusst auch die Wahl der Zielposition. Nach überlappenden Änderungen wird der aktuelle Ausschnitt mit Filterumgebung neu berechnet. Im synthetischen Test wird das geometrische Mittel von FFT und SWT untersucht. Die Kodierung nutzt die schon vorhandene FFT-Bewertung und einen zusätzlichen Faktor je Block.
4. Eine Übernahme erfordert einen exakten Anschluss einschließlich aller verwendeten Filterzustände oder das Dateiende. Danach prüft der Encoder die komplette Rekonstruktion gegen die bisherige Ausgabe und den ersten Durchlauf. Der bisherige Modellwert muss sinken. SNR, Spitzenfehler und Clips dürfen sich nicht verschlechtern. Die bisherigen Grenzen für das schlechteste Prozent und das Vorgeräusch bleiben erhalten.
5. Zusätzlich muss der neue Modellwert ADPX-31.1 gegenüber der bisherigen Ausgabe sinken. Bei erkannten Einsätzen dürfen Bassfehler und 5-ms-Vorgeräusch jeweils um höchstens 0,05 dB steigen. Das [unabhängige frequenzgewichtete Fehlersignal](weighted24.cjs) wird erst im Test ausgewertet. Es kann sich trotz der Schutzprüfungen verschlechtern.

Der [Nachspieltest](v32-replay.csv) rekonstruiert die Zustände für jede Änderung von Sample null an. Alle 96 Vorschläge bestanden. 60 endeten vor dem Dateiende, 36 am Ende. Es gab drei Überlappungen und 48 veränderte Abschnittsgrenzen. Der Test verwendet für die Überlappungen absichtlich ein größeres Suchbudget als die Browserfassung. Außerdem bestanden 786 Fälle im [Sicherheitstest](v29-safety.cjs) und die [Browserprüfung](v32-ui.json) mit Auswahl beider Filter, Rückkehr zur vorherigen Ausgabe, A/B-Funktionen und JSON-Export.

## Messung an den vollständigen Titeln

„Kakao bei Lotte“ und „Satt und stolz“ mit jeweils 1.357.056 Frames bei 44,1 kHz. Bei jeweils 18 Formaten wurden die [unveränderte Auswahl](v32-off-full.csv), [Coiflet 1](v32-coif1-full.csv) und [Haar](v32-db1-full.csv) geprüft. Das sind 108 vollständige Kodierungen. Bei abgeschalteter Nachsuche stimmen die Bytes aller 36 Ausgaben mit V31 überein. Alle Streams wurden unabhängig dekodiert. Die Dateigrößen bleiben gleich.

Die Differenzen gelten jeweils gegenüber derselben V31-Ausgabe. Bei SNR ist ein höherer Wert günstiger, beim gewichteten Fehler und den Modellpunkten ein niedrigerer. Die Spalten **besser** und **schlechter** beziehen sich nur auf den unabhängigen gewichteten RMS-Fehler. Bei symmetrischen 4, 5 und 6 Bit bleiben alle 18 Ausgaben mit beiden Filtern bytegleich. Die Gesamtzeilen schließen sie ein.

| Filter | Bit | Paare | Geändert | Besser | Schlechter | Δ Fehler in dB | Δ SNR in dB | Δ ADPX-31.1 | Übernommene Fenster |
| --- | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| Coiflet 1 | 2 | 6 | 1 | 0 | 1 | +0,000166 | +0,000075 | −0,000106 | 1 |
| Coiflet 1 | 3 | 6 | 6 | 6 | 0 | −0,002271 | +0,000617 | −0,004324 | 115 |
| Coiflet 1 | 3/2 | 2 | 2 | 2 | 0 | −0,001856 | +0,000778 | −0,003268 | 26 |
| Coiflet 1 | 4/2 | 2 | 2 | 1 | 1 | −0,000145 | +0,000093 | −0,000963 | 4 |
| Coiflet 1 | 5/3 | 2 | 2 | 2 | 0 | −0,002023 | +0,000994 | −0,003629 | 44 |
| Coiflet 1 | Alle | 36 | 13 | 11 | 2 | −0,000574 | +0,000219 | −0,001175 | 190 |
| Haar | 2 | 6 | 4 | 3 | 1 | +0,000083 | +0,000153 | −0,001369 | 40 |
| Haar | 3 | 6 | 5 | 5 | 0 | −0,002457 | +0,000674 | −0,005706 | 87 |
| Haar | 3/2 | 2 | 2 | 2 | 0 | −0,001747 | +0,000945 | −0,004034 | 29 |
| Haar | 4/2 | 2 | 1 | 1 | 0 | −0,000166 | +0,000073 | −0,000884 | 1 |
| Haar | 5/3 | 2 | 2 | 2 | 0 | −0,002103 | +0,001142 | −0,003370 | 48 |
| Haar | Alle | 36 | 14 | 13 | 1 | −0,000619 | +0,000258 | −0,001640 | 205 |

Für jeden Filter wurden 8.932 zusätzliche Fenster geprüft. Bei Coiflet 1 bleiben von 242 lokalen Vorschlägen nach der Gesamtprüfung 190 in 13 Dateien erhalten. Bei Haar sind es 205 von 271 Vorschlägen in 14 Dateien. In beiden Durchläufen wurde zweimal nach Ablehnung der normalen Nachsuche der ursprüngliche Zustand wiederhergestellt. Nach überlappenden Eingriffen waren bei Coiflet 50 und bei Haar 49 erneute Detailanalysen nötig.

Am stärksten verbessert sich „Kakao bei Lotte“ in 3 Bit Mono mit Haar um 0,00418 dB. Die größte Verschlechterung zeigt „Satt und stolz“ in 2 Bit Mono mit Coiflet 1 um 0,00099 dB. Der Effekt fällt im Verhältnis zur zusätzlichen Rechenzeit gering aus. Eine pauschale Aktivierung ist mit diesen zwei Titeln nicht begründet.

## Laufzeit und Kurztests

Der [Kurztest](v32-screen.csv) vergleicht V31, V32 ohne Zusatzsuche, Coiflet und Haar. Pro Titel und Format gibt es drei Ausschnitte mit je 8.192 Frames ab Frame 0, 449.621 und 899.242. Bei 108 Vergleichen waren alle Dateien mit ausgeschalteter Nachsuche bytegleich. Coiflet veränderte zwei Ausgaben und Haar drei.

Die [serielle Zeitmessung](v32-timing.csv) wiederholt jede der drei Varianten viermal in wechselnder Reihenfolge. Die erste Kombination je Titel wurde viermal aufgewärmt, jede weitere einmal. Die Tabelle zeigt das Mittel der Fallmediane in Millisekunden. Import und unabhängige Prüfung liegen außerhalb der gemessenen Kodierzeit.

| Bit | V31 in ms | Coiflet in ms | Mehrzeit | Haar in ms | Mehrzeit |
| --- | ---: | ---: | ---: | ---: | ---: |
| 2 | 79,69 | 96,86 | +21,55 % | 97,74 | +22,65 % |
| 3 | 106,90 | 131,42 | +22,93 % | 133,24 | +24,63 % |
| 4 | 48,57 | 49,54 | +1,98 % | 48,33 | −0,50 % |
| 5 | 59,37 | 59,17 | −0,35 % | 58,87 | −0,84 % |
| 6 | 83,77 | 84,79 | +1,23 % | 84,05 | +0,34 % |
| 3/2 | 112,01 | 136,36 | +21,74 % | 137,25 | +22,53 % |
| 4/2 | 77,49 | 88,65 | +14,40 % | 88,69 | +14,46 % |
| 5/3 | 94,26 | 109,74 | +16,43 % | 110,06 | +16,76 % |
| Alle | 78,82 | 88,89 | +12,79 % | 89,04 | +12,97 % |

## E07 und E22 · Vorverarbeitung bleibt im Versuch

**Unveränderte Rücktransformation.** Der [Identitätstest](v32-roundtrip.csv) prüft 11 Filter, 14 Längen von 1 bis 4.097 Samples und sechs Signale einschließlich beider Grenzen. Drei Stufen verwenden einen gespiegelten Rand von acht Filterlängen und eine auf volle Achterblöcke erweiterte Arbeitskopie. Der Schutzrand wird nach der Rücktransformation entfernt. Alle 924 Fälle liefern nach Rundung exakt die ursprünglichen Ganzzahlwerte. Kein Testimpuls wurde verschoben. Die größte Abweichung vor der Rundung betrug 9,814e-8 PCM-Einheiten.

**Abschwächung schwacher Koeffizienten.** Das [Versuchsskript](v32-soften.cjs) bearbeitet nur die erste Detailstufe von Coiflet 1 auf einer getrennten Kopie. Je 32 Koeffizienten wird die lokale Energie geschätzt. Sehr leise Gruppen, starke Einzelspitzen und stark korrelierte Nachbarn werden ausgelassen. Unterhalb von 4 % der mittleren Koeffizientenenergie wird der Betrag gleitend um bis zu 25 % gesenkt. Das ist eine lokale Näherung für Maskierung. Sie kann hörbare Details treffen.

Bei Stille und einzelnen Impulsen einschließlich der Ränder bleibt die Eingabe unverändert. Beim 6-kHz-Ton ändern sich 1.977 von 8.192 Samples um bis zu 54 PCM-Einheiten, beim harmonischen Test 1.095 um bis zu neun. Für die [108 Musikvergleiche](v32-soften.csv) werden das vorverarbeitete PCM und beide fertigen ADPX-Ausgaben immer gegen die unverarbeitete Quelle gemessen. Die Tabelle enthält den unabhängigen Fehler der fertigen Kodierung mit Vorverarbeitung minus den der regulären Kodierung. Zeitangaben für diesen Vorversuch stammen aus einem einzelnen aufgewärmten Paar mit wechselnder Reihenfolge. Sie sind keine kontrollierte Beschleunigungsmessung.

| Bit | Paare | Besser | Schlechter | Δ Fehler in dB | Δ SNR in dB | Δ ADPX-31.1 |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| 2 | 18 | 12 | 6 | −0,01671 | −0,00573 | +0,01297 |
| 3 | 18 | 8 | 10 | +0,04761 | +0,01204 | −0,02790 |
| 4 | 18 | 6 | 12 | +0,02047 | −0,01869 | +0,05591 |
| 5 | 18 | 7 | 11 | +0,06250 | +0,01856 | +0,02298 |
| 6 | 18 | 5 | 13 | +0,01186 | −0,01538 | −0,03999 |
| 3/2 | 6 | 4 | 2 | +0,01757 | −0,01730 | +0,00829 |
| 4/2 | 6 | 3 | 3 | +0,00379 | −0,04476 | −0,05474 |
| 5/3 | 6 | 2 | 4 | +0,09889 | +0,02464 | +0,14768 |
| Alle | 108 | 47 | 61 | +0,02764 | −0,00361 | +0,00962 |

Die Vorverarbeitung allein hatte im Mittel einen gewichteten Fehler von −86,43 dBFS und erzeugte keine zusätzlichen PCM-Clips. Trotzdem änderten sich alle 108 kodierten Dateien. Der gewichtete Fehler stieg in 61 Fällen. Bei 2 Bit fiel er leicht, während sich das V31-Modell verschlechterte. Bei 3 Bit ergab sich die umgekehrte Reihenfolge. Deshalb bleibt die Vorverarbeitung außerhalb des Encoders. Ein direkter Qualitätsgewinn der Wavelet-Filterung ist nicht belegt.

## Reproduktion

Aus dem Ordner `Projects/ADPCM_Decoder` lassen sich die HTML-Datei und die gespeicherten Vergleiche ohne Musikdateien prüfen. Der zweite Befehl erzeugt die synthetischen Signale erneut.

```powershell
node tests/v32-build.cjs
node tests/v32-compare.cjs --check
node tests/v32-soften.cjs --check
node tests/v32-results.cjs
```

Die folgenden Befehle erzeugen neue Protokolle mit Node.js, Playwright, Chrome und den beiden lokalen MP3s. Die [V31-Referenzen](Quality_V31_Final.md) und die früheren Diagnoseprotokolle müssen vorliegen.

```powershell
node tests/v32-compare.cjs
node tests/v32-build.cjs --write
node tests/v30-replay.cjs 32
node tests/v29-safety.cjs 32
$env:ADPX_VERSION="32"
node tests/v24-ui.cjs
node tests/v32-bench.cjs screen
node tests/v32-soften.cjs
$env:ADPX_JOBS="6"
node tests/v32-bench.cjs coif1-full
node tests/v32-bench.cjs db1-full
$env:ADPX_JOBS="5"
node tests/v32-bench.cjs off-full
node tests/v32-bench.cjs timing
node tests/v32-results.cjs --write
node tests/v32-results.cjs
```

**Fortsetzung** · [V32b](Quality_V32b.md) dokumentiert die Bandbreitenversuche E23 und die Behandlung extremer Spitzen E24. Unabhängige Hörvergleiche sind noch offen. Die Auswertung gilt für die beiden vorhandenen Titel und die genannten Einstellungen.
