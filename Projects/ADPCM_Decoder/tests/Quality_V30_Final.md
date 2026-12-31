# ADPX Studio V30 · Adaptive Suche bei 2 und 3 Bit

[Encoder öffnen](../Encoder_V30.html) · [Masterplan](Masterplan_V29_V40.md#v30) · [Erster Versuch](Quality_V30.md) · [Fenstersuche V30b](Quality_V30b.md) · [Vergleiche je Titel und Format](v30-adaptive-deltas.csv) · [Gruppenauswertung](v30-adaptive-summary.csv)

## Empfehlung für den Hörvergleich

Bei **3 Bit** ist der Effekt am größten. Die Kombination aus **Pfadvielfalt** und **variabler Vorausschau** senkt bei Feedback 2. Ordnung den gewichteten Fehler gegenüber V30b im Mittel um **0,295 dB**. Bei **2 Bit** sind es **0,085 dB**. Beide Verfahren sind einzeln zuschaltbar und bleiben beim Öffnen aus. Die Messung umfasst zwei Titel. Wie gut man den Unterschied hört und ob andere Musik davon profitiert, ist offen.

1. **Schnell + gezielt · adaptiv** und **Gezielte Nachsuche** wählen. Die Stereo-Automatik für einen festen Formatvergleich ausschalten.
2. **Feedback 2. Ordnung** und **Shaping in der Vorausschau** einschalten. **Anschlüsse je Abschnitt** auf **4** und **Nachsuche um Fehlerstellen** auf **16 Samples zurück** stellen.
3. Einmal mit beiden neuen Optionen aus kodieren. Dann **Pfadvielfalt** und **Variable Vorausschau** einschalten, nochmals kodieren und die gleiche Passage im A/B-Vergleich hören. **Messprotokoll als JSON** enthält die tatsächlich genutzten Einstellungen und die Verteilung der Suchtiefen.

Die neuen Optionen wirken bei adaptiver Suche auf die 2- und 3-Bit-Kanäle einschließlich der Hybridformate. Klassische Profile und die reguläre Suche bei Post-Gewichtung bleiben beim bisherigen Verfahren. Die Pfadvielfalt ist für Kandidaten ohne separates Noise Shaping gesperrt. Die variable Vorausschau bleibt dort verfügbar. Bei aktivem Shaping setzt sie die Vorausschau mit Shaping voraus.

## Vergleich der vollständigen Titel

[Kakao bei Lotte und Satt und stolz, V30](v30-19-release-full.csv) gegen [V30b](v30-06-16-full.csv). Je Titel 1.357.056 Frames bei 44,1 kHz. Die fünf symmetrischen Bitbreiten umfassen Mono, L/R und M/S. Die drei Hybridformate verwenden M/S. Alle Differenzen sind V30 minus Referenz. Ein höherer SNR und kleinere Werte für den [gewichteten RMS-Fehler](weighted24.cjs) und das interne 32-Band-Modell sind günstiger. Jede Datei zählt gleich. Der Modellwert erlaubt keine Aussage über einen normierten Hörtest.

| Bit | Paare | Δ SNR in dB | Δ gewichtet in dB | Δ Modell | Geringerer Fehler | Gleiche Bytes |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| 2 | 6 | +0,0481 | −0,0845 | −0,0516 | 6 | 0 |
| 3 | 6 | +0,0553 | −0,2948 | −0,0920 | 6 | 0 |
| 4 | 6 | 0,0000 | 0,0000 | 0,0000 | 0 | 6 |
| 5 | 6 | 0,0000 | 0,0000 | 0,0000 | 0 | 6 |
| 6 | 6 | 0,0000 | 0,0000 | 0,0000 | 0 | 6 |
| 3/2 | 2 | +0,0409 | −0,2472 | −0,0779 | 2 | 0 |
| 4/2 | 2 | +0,0142 | −0,0542 | −0,0061 | 2 | 0 |
| 5/3 | 2 | +0,0280 | −0,1718 | −0,0316 | 2 | 0 |
| Alle | 36 | +0,0218 | −0,0895 | −0,0304 | 18 | 18 |

Alle 18 geänderten Dateien verbessern sich bei diesen drei Messgrößen. Alle 36 behalten ihre Größe. Die stärkste Einzelverbesserung beim gewichteten Fehler beträgt 0,332 dB für „Kakao bei Lotte“ in 3 Bit M/S. Die Anzahl der M/S-Clips bleibt für jede Datei gleich, insgesamt drei. Der Decoder und das Dateiformat bleiben unverändert.

**Einschränkungen.** Bei neun Dateien steigt die maximale absolute Sampleabweichung, am stärksten bei „Kakao bei Lotte“ in 2 Bit L/R um 2.590 PCM-Einheiten. Bei sechs Dateien steigt der Fehler vor Einsätzen. Das Maximum von +0,146 dB und der größte Anstieg im schlechtesten Prozent von +0,039 dB betreffen „Satt und stolz“ in 4/2 M/S. Die neuen Suchoptionen ändern bereits den ersten Durchlauf. Die Schutzregeln für die spätere Nachsuche gelten jeweils gegen diesen eigenen Durchlauf. Sie garantieren daher keine gleichbleibenden Spitzen zwischen Versionen.

**Eigene Nachsuche.** Von 19.778 geprüften Abschnitten haben 14.684 keinen Anschluss. Bei weiteren 1.071 scheitern alle Anschlüsse an den nachfolgenden Prüfungen. Von 6.113 Filterprüfungen scheitern 274 an den Feedbackkosten und 1.816 an der Shaping-Prüfung. Aus 4.023 Vorschlägen bleiben nach dem Vergleich der ganzen Datei 3.209 Änderungen übrig. 814 werden zurückgenommen. Bei V30b waren es 3.633 übernommene Vorschläge. Der erste Durchlauf erreicht hier bereits bessere Modellwerte. Gegen den eigenen schnellen Durchlauf steigt der SNR im Mittel um 0,0154 dB und der Modellwert sinkt um 0,0051.

### Vergleich mit älteren Profilen

[Historische Vergleiche](v30-adaptive-history.csv) anhand der archivierten Messwerte für Titel, Format, Framezahl und Größe. Die alten Tabellen enthalten noch keine Prüfsumme des Quell-PCM. Die Spalten zeigen die Differenz des gewichteten Fehlers in dB gegenüber [V28 mit Feedback 2](all-modes-v28-feedback2.csv), [V28 mit 16 Bändern](all-modes-v28-final.csv) und [V27 mit interner Gewichtung](all-modes-v27-final.csv), der früheren Referenz ohne separates Shaping.

| Bit | V30 − V28 Feedback 2 | V30 − V28 mit 16 Bändern | V30 − V27 intern |
| --- | ---: | ---: | ---: |
| 2 | −0,1761 | −2,6736 | −0,3886 |
| 3 | −0,3991 | −3,3470 | −0,0010 |
| 4 | −0,0021 | −3,4403 | −2,1062 |
| 5 | −0,0090 | −3,8853 | −2,2740 |
| 6 | −0,0315 | −4,2160 | −2,0891 |
| 3/2 | −0,3510 | −3,1276 | −0,0939 |
| 4/2 | −0,1014 | −2,9592 | −1,2717 |
| 5/3 | −0,2021 | −3,5453 | −1,3657 |

Bei 3 Bit ist der gewichtete Fehler damit im Mittel fast gleich wie bei der früheren internen Gewichtung. Der Gewinn gegenüber Feedback 2 allein reicht nicht aus, um auf eine hörbare Überlegenheit gegenüber allen bisherigen Profilen zu schließen. Die Forschungsziele E44 bleiben offen.

**Welches Profil zuerst hören?** Beim Vergleich von [Lauf 19](v30-19-release-full.csv) mit [Lauf 17](v30-17-release-full.csv) hat bei 2 Bit Feedback 2 in allen sechs Fällen den niedrigeren gewichteten Fehler, im Mittel um 0,374 dB. Bei 3 Bit liegt die interne Gewichtung in allen sechs Fällen um durchschnittlich 0,079 dB vorn. Der Modellwert zeigt jeweils in dieselbe Richtung. Die Läufe unterscheiden sich auch bei der Rücksprunglänge und der Pfadvielfalt. Das Ergebnis gilt für diese Kombinationen.

## Laufzeit

[Serieller Kurztest](v30-14-timing.csv) · [Konfiguration](v30-14-timing.json). Drei Ausschnitte je Titel und Format mit je 8.192 Frames ab 0, 449.621 und 899.242. Das erste Paar je Titel wird viermal aufgewärmt, die übrigen einmal. Für jede Einstellung vier Messungen in wechselnder Reihenfolge. Die Tabelle zeigt das Mittel der Fallmediane in Millisekunden. Der Aufschlag vergleicht beide Optionen zusammen mit V30b. Import und unabhängige Dekodierung werden separat erfasst. Parallele Volltests dienen der Qualitätsprüfung.

| Bit | V30b in ms | Nur Vielfalt | Nur Vorausschau | Beide | Aufschlag |
| --- | ---: | ---: | ---: | ---: | ---: |
| 2 | 57,49 | 72,75 | 65,08 | 77,09 | +34,10 % |
| 3 | 73,61 | 99,47 | 84,90 | 102,01 | +38,58 % |
| 4 | 40,71 | 44,29 | 42,97 | 42,92 | +5,41 % |
| 5 | 50,94 | 54,99 | 53,68 | 53,81 | +5,64 % |
| 6 | 75,34 | 80,52 | 79,63 | 79,72 | +5,81 % |
| 3/2 | 79,21 | 103,04 | 88,44 | 106,43 | +34,36 % |
| 4/2 | 60,69 | 71,74 | 64,31 | 71,77 | +18,25 % |
| 5/3 | 72,58 | 89,29 | 81,97 | 89,56 | +23,39 % |
| Alle | 61,49 | 73,34 | 67,42 | 74,13 | +20,57 % |

Auch bei den unveränderten Ausgaben mit 4, 5 und 6 Bit brauchte die neue Fassung in dieser Messung rund 5 bis 6 % mehr Zeit. Die Unterschiede können daher nicht allein dem zusätzlichen Vorausrechnen zugeschrieben werden.

## Änderungen und verworfene Varianten

In den Kurztests mit einem aufgewärmten Durchlauf schwankt die Zeit stärker. Die CSV-Dateien enthalten je Versuch Laufzeit und Qualitätswerte, die gleichnamigen JSON-Dateien enthalten Konfiguration, Quell- und Worker-Prüfsummen. Der letzte Schritt vergleicht die veröffentlichte Fassung mit dem Versuchsstand.

| Lauf | Versuch | Ergebnis und Entscheidung |
| --- | --- | --- |
| [10](v30-10-states.csv) | V30b, beide Optionen aus, nur identische bzw. auch ähnliche Zustände zusammenfassen | Ausgeschaltet 108 identische Ausgaben. Nur identische Zustände erhöhen bei 2 Bit den gewichteten Fehler um 0,046 dB. Ähnliche Zustände mitberücksichtigen. |
| [11](v30-11-depth.csv) | Variable Tiefe allein oder mit beiden Varianten der Pfadauswahl | Im Kurztest steigt der gewichtete Fehler bei 3 Bit mit variabler Tiefe allein um 0,116 dB, in Kombination sinkt er um 0,154 dB. Beide Optionen einzeln im Volltest prüfen. |
| [12](v30-12-internal.csv) | Interne Gewichtung ohne separates Shaping | Bei 3 Bit mit Pfadvielfalt +0,519 dB, mit beiden Optionen +0,394 dB, mit variabler Tiefe allein −0,083 dB. |
| [13a](v30-13-states-full.csv) / [13b](v30-13-depth-full.csv) / [13c](v30-13-both-full.csv) | Feedback 2, fester Rücksprung um 16 Samples | Pfadvielfalt allein senkt den gewichteten Fehler bei 2 und 3 Bit um 0,068 und 0,229 dB. Variable Tiefe allein erreicht 0,025 und 0,083 dB. Die Kombination gewinnt am meisten. |
| [13d](v30-13-order3-full.csv) | Feedback 3, adaptiver Rücksprung | Gegen [V30b mit Feedback 3](v30-06-3-full.csv) im Mittel −0,091 dB, bei 3 Bit −0,303 dB. |
| [13e](v30-13-internal-full.csv) | Interne Gewichtung, adaptiver Rücksprung | Gegen [V30b intern](v30-06-0-full.csv) im Mittel +0,027 dB, bei 3 Bit +0,110 dB und insgesamt ein zusätzlicher Clip. Pfadvielfalt für solche Kandidaten ausschalten, auch in der Automatik. |
| [14](v30-14-timing.csv) | Kontrollierte Laufzeitmessung | Alle vier Varianten liefern die erwarteten Bytes, auch bei Wiederholungen in wechselnder Reihenfolge. |
| [15](v30-15-spacing.csv) / [16](v30-16-spacing-full.csv) | Toleranz mit Faktor 1, 1,5, 2,5 und 4, Faktor 4 nochmals auf den ganzen Titeln | Gegen 13c bei 3 Bit weitere −0,094 dB, bei 2 Bit +0,022 dB und zwei zusätzliche Clips. Faktor 4 bleibt im Testskript. |
| [17](v30-17-release-full.csv) / [18](v30-18-neutral.csv) | Interne Gewichtung mit Sperre | Der gewichtete Fehler sinkt im Mittel um 0,022 dB und bei 3 Bit um 0,078 dB. Alle 18 betroffenen Dateien gewinnen bei Fehler und Modellwert. Der SNR fällt in sechs Fällen leicht. Keine zusätzlichen Clips. Alle 108 Kurzausgaben stimmen mit der variablen Tiefe allein überein. |
| [19](v30-19-release-full.csv) | Feedback 2 in der veröffentlichten Fassung | Alle 36 vollständigen Ausgaben stimmen bytegenau mit Lauf 13c überein. |

## Wie die Suche entscheidet

**E11.** Je 128 Samples sucht der Encoder den größten relativen Sprung ab 192 PCM-Einheiten. Er teilt den Betrag der Differenz durch 64 plus den zuvor geglätteten Differenzbetrag. Die Glättung übernimmt pro Sample 1/32 der Änderung. Ab den Verhältnissen 1,8 / 2,4 / 3 / 4 / 6 / 10 prüft er 4 / 6 / 8 / 12 / 16 / 32 Folgesamples. Am Anfang verkürzt er die Tiefe bei Bedarf. Der markierte Punkt liegt vor dem Sprung. Nur bei freier Kapazität gehen bis zu doppelt so viele Kandidaten in die zusätzliche Bewertung ein. Für die Rangfolge addiert der Encoder das 0,92-Fache der geschätzten Folgekosten. Die Simulation verändert weder die tatsächlichen Kosten noch den Filterzustand.

Eine vollständige, schrittweise günstig gewählte Fortsetzung gibt eine obere Kostengrenze vor. Alle weiteren Summanden sind nichtnegativ. Ein Teilpfad, der diese Grenze schon erreicht, kann den bekannten Wert nicht unterbieten. Die zusätzliche Begrenzung auf vier Pfade ist eine Näherung. Die [synthetische Prüfung](v30-forecast.csv) umfasst 3.234 Startzustände, zwei Bitbreiten und elf Profile. In 1.155 kurzen Fällen mit bis zu 4.096 möglichen Fortsetzungen stimmt die Suche ohne Breitenlimit mit der unabhängigen vollständigen Rechnung überein. Vier Pfade erreichen in 997 Fällen das Minimum.

[Verteilung im Hauptvergleich](v30-19-release-full.csv) über die Suchläufe der betroffenen Kanäle. Die Zähler umfassen auch Nachsuchen. Sie beschreiben Entscheidungen innerhalb der Suche und zählen keine eindeutigen Positionen der Eingabedatei.

| Folgesamples | 2 | 4 | 6 | 8 | 12 | 16 | 32 |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| Entscheidungen | 40.196.169 | 47.105 | 116.037 | 117.574 | 15.378 | 570 | 29 |

**Pfadvielfalt.** Unterschiedliche Schrittindizes bleiben getrennt. Bei identischem rekonstruiertem Sample müssen auch die Fehlerhistorien bis zur verwendeten Filterordnung exakt übereinstimmen. Bei verschiedenen, sehr nahen Samplewerten darf die Suche Zustände mit ähnlichen Fehlerhistorien zusammenfassen. Die Toleranz hängt von Bitzahl, Profil und Schrittweite ab. Diese Annäherung spart Plätze für andere Fortsetzungen.

**Grenzfälle.** [Breitentest](v30-adaptive-parents.csv) für 255, 256, 257, 512 und 2.048 Pfade gegen eine Referenz mit 32-Bit-Elternindizes. Bis einschließlich 256 reichen 8 Bit, darüber werden 16 Bit verwendet. Bei 2.048 Pfaden wurde Index 2.047 erreicht. Eltern- und Codespur für 256 Samples benötigen dann zusammen 1.572.864 Byte pro Kanal. Diese Breiten sind Laborwerte. Die Bedienoberfläche bietet keinen neuen 2.048-Pfade-Modus.

**E13.** Der [unabhängige Nachspieltest](v30-adaptive-replay.csv) rekonstruiert ab Sample null. 221 Übernahmen bestanden, darunter 184 mit Anschluss innerhalb des Titels, 37 am Dateiende, 29 Überlappungen, 81 alternative Endpfade und 146 Verlängerungen. Die Fälle überschneiden sich. 246 Abschnittsgrenzen mussten aktualisiert werden. Der [Sicherheitstest](v29-safety.cjs) umfasst 786 Fälle. Im [Browser](v30-release-ui.json) wurden unter anderem Profilwechsel, A/B-Funktionen, die kombinierte Automatik mit 21 Kandidaten und der JSON-Export geprüft. Eine technische A/B-Prüfung ersetzt keinen Hörvergleich.

## Reproduktion

Im Ordner `Projects/ADPCM_Decoder` prüft `node tests/v30-adaptive-results.cjs` die gespeicherten Tabellen, Prüfsummen, Zähler und Quervergleiche ohne Musikdateien. `30b` bezeichnet den [vorigen Versuch](../experiments/Encoder_V30b.html), `30c` den Versuch ohne Sperre für neutrale Kandidaten und `30r` die [veröffentlichte Fassung](../Encoder_V30.html). [adpx-bench.cjs](adpx-bench.cjs) bildet den Versuchsstand durch Entfernen dieser einen Sperre im Speicher nach. Der [frühere UI-Lauf](v30-adaptive-ui.json) bleibt als historisches Protokoll erhalten.

Für neue Messungen werden Node.js, Playwright, Chrome und die beiden lokalen MP3s benötigt. Die Befehle überschreiben die jeweiligen Protokolle. Vor den folgenden Schritten müssen die [V30b-Referenzen](Quality_V30b.md#reproduktion) vorliegen.

```powershell
node tests/v29-safety.cjs 30r
node tests/v30-forecast.cjs
node tests/v30-search.cjs 30c
node tests/v30-replay.cjs 30c
$env:ADPX_VERSION="30"
node tests/v24-ui.cjs
$env:ADPX_JOBS="6"
foreach ($stage in @("10-states","11-depth","12-internal","13-states-full","13-depth-full","13-both-full","13-order3-full","13-internal-full","14-timing","17-release-full","18-neutral","19-release-full")) {
    node tests/v30-adaptive.cjs $stage
    if ($LASTEXITCODE) { throw "Fehler in $stage" }
}
$env:ADPX_JOBS="4"
node tests/v30-spacing.cjs 15-spacing
node tests/v30-spacing.cjs 16-spacing-full
node tests/v30-adaptive-results.cjs --write
node tests/v30-adaptive-results.cjs
```

Die [V31-Diagnose](Quality_V31.md) untersucht die Zeit- und Frequenzauflösung der Fehleranalyse und vergleicht Vorgeräusche, Einsätze und Nachlauf an denselben Ausgaben.
