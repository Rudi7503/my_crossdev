# ADPX Studio – Masterplan V29 bis V40

**Stand** · Alle 45 Entscheidungen sind bestätigt. [V32](../Encoder_V32.html) ergänzt die [V31-Bewertung](Quality_V31_Final.md) um eine optionale Wavelet-Nachsuche. Die [V32-Messungen](Quality_V32_Wavelets.md) zeigen geringe Änderungen bei 3 Bit und keinen verlässlichen Vorteil bei 2 Bit. [V32b](../Encoder_V32b.html) ergänzt abschaltbare Versuche für Bandbreite und einzelne Spitzen. Der [Vergleich in 18 Formaten](Quality_V32b.md) spricht dafür, die volle Bandbreite und unveränderte Spitzen als Standard beizubehalten. [V33](Quality_V33.md) vergleicht Stereoformate, Pfadpaare und Eingriffe in die Stereobreite. [V34](../Encoder_V34.html) parallelisiert unabhängige Kandidaten und ergänzt optional WebAssembly und SIMD für die M/S-Umrechnung. [Messwerte und Grenzen](Quality_V34.md). Die Kennungen E01–E45 beziehen sich auf die Entscheidungsrunden. Offene Kästchen kennzeichnen ausstehende Arbeiten, keine offenen Grundsatzfragen.

**Ziel** · Die wahrgenommene Qualität bei gleicher Dateigröße verbessern, besonders bei 2 und 3 Bit. Zuerst wird die Suche verbessert. Danach folgen Wahrnehmungsmodell, Signalverarbeitung, Beschleunigung, Lernen und Bedienung. Der vorhandene Player muss die Dateien ohne Änderung dekodieren können.

**Ausgangspunkt für V29** · V28 reproduzieren. Dann in der normalen Zweischritt-Vorausschau die Fehlerrückführung für 2 und 3 Bit korrekt weiterführen. Den Effekt bei sonst unveränderten Parametern messen. Erst danach die Shaping-Koeffizienten ändern.

[Messplan](#messplan) · [V29](#v29) · [V30](#v30) · [V31](#v31) · [V32](#v32) · [V33](#v33) · [V34](#v34) · [V35](#v35) · [V36](#v36) · [V37](#v37) · [V38](#v38) · [V39](#v39) · [V40](#v40) · [Freigabe](#freigabe)

## Reihenfolge und Abhängigkeiten

**E45** · Jede Version liefert eine eigene lokal ausführbare HTML-Datei, Tests, Messdaten und einen kurzen Qualitätsbericht. Die letzte freigegebene Version bleibt nutzbar. Ein gescheiterter Versuch wird dokumentiert. Die nächste Version baut auf der besten geprüften Variante auf.

| Version | Schwerpunkt | Baut fachlich auf | Entscheidender Nachweis |
| --- | --- | --- | --- |
| [V29](#v29) | Vorausschau und Noise Shaping | V28 | Richtige Fehlerhistorie, belastbarer Profilvergleich |
| [V30](#v30) | Adaptive Pfadsuche und Nachoptimierung | V29 | Mehr wirksame Korrekturen bei exaktem Anschluss |
| [V31](#v31) | Psychoakustik mit mehreren Auflösungen | V29, V30 | Modell erkennt gezielt eingebrachte Störungen |
| [V32](#v32) | Wavelets und optionale Vorverarbeitung | V31 | Gewinn gegen das unveränderte Original |
| [V33](#v33) | Stereo und Hybridformate | V30–V32 | Qualität von L/R und Stereobild bleibt kontrollierbar |
| [V34](#v34) | Worker, WebAssembly, SIMD | Geprüfte JS-Kerne bis V33 | Korrekte Ergebnisse und messbare Zeitersparnis |
| [V35](#v35) | WebGPU und automatische Gerätewahl | V34 | Nettozeit einschließlich Transfers, Rückfall bei Geräteverlust |
| [V36](#v36) | Parametersuche und evolutionäre Optimierung | V29–V33, Auftragsverwaltung aus V34 | Bester vollständiger Stream bleibt jederzeit erhalten |
| [V37](#v37) | Lokales Lernen und Hörprofile | V31, V36, bestehendes A/B | Vergleich mit einfachen Regeln auf unabhängigen Titeln |
| [V38](#v38) | Bedienung, Analyse und Hörstudio | V31, V34–V37 | Bedien- und Blindtests, Matrix aller Formate |
| [V39](#v39) | Stapel, Speicherbudget und Abtastraten | V34, V36, V38 | Exakte Dateigrößen, zulässige Wiedergaberaten |
| [V40](#v40) | Integration und stabile Veröffentlichung | Alle freigegebenen Stufen | Gesamttest, Hörprotokoll und dokumentierte Grenzen |

**Entscheidungen nach Themen** · E01–05 Ziele und Formate, E06–10 Architektur, E11–15 Suche, E16–20 Psychoakustik, E21–25 Wavelets und Vorverarbeitung, E26–30 Optimierung und Lernen, E31–35 Rechenleistung, E36–40 Bedienung, E41–45 Sammlung und Abnahme.

Der [frühere V29-Entwurf](Plan_V29.md) enthält Detailversuche und die Werte des Vorversuchs. Dieser Masterplan bestimmt den Versionsumfang. Die dortige erweiterte Nachsuche gehört zu V30, der Mehrfach-Hörvergleich zu V38. Bereits vorhandene Funktionen bleiben durchgehend nutzbar.

## Technische Leitlinien

- **E01 · Klang vor SNR.** Ein begründeter SNR-Verlust ist zulässig, wenn Hörvergleiche und Kontrollwerte für die Alternative sprechen. SNR, Fehlerpegel und subjektive Präferenz bleiben einzeln sichtbar. Eine Modellverbesserung allein gilt nicht als bestätigter Hörgewinn.
- **E05 · Kompatibilität.** Header mit 21 Byte, LSB-Reihenfolge der Codes, 15-Byte-Pakete, Tabellen, Sättigung und Rundung beibehalten. Pro Datei gelten ein fixes Format und eine Abtastrate. Keine Zusatzinformationen für den Decoder, keine neuen Wiedergabefilter, kein 3/3/2. [Player](../ADPCM_Decoder.c) und Assembler bleiben unverändert.
- **E06 · Mehrere Durchläufe.** PCM dekodieren und als Referenz erhalten → analysieren → schnell mit gewähltem Shaping kodieren → rekonstruieren → auffällige Stellen bestimmen → gezielt neu suchen → gesamte Datei prüfen → bis zur Abbruchbedingung wiederholen. Die beste geprüfte Gesamtausgabe bleibt unverändert verfügbar, bis ein besserer Kandidat alle Prüfungen besteht.
- **E08 · Mehrere Kandidaten.** Ab V29 Profile getrennt vergleichen, ab V30 Abschnitte mit exaktem Zustandsanschluss kombinieren, ab V36 auch Suchparameter variieren. Master und Extrem dürfen viele vollständige Varianten prüfen. Nur die besten Daten im Speicher halten, alle Entscheidungen protokollieren.
- **E04 · Eigene Strategie je Format.** Alle 18 Modi prüfen. Die fünf symmetrischen Bitbreiten laufen jeweils als Mono, Stereo L/R und Stereo M/S. Dazu kommen drei asymmetrische M/S-Modi. Bei M/S steht die Mitte zuerst.

| Formatgruppe | Schwerpunkt | Besondere Kontrolle |
| --- | --- | --- |
| 2 Bit | Vorausschau, Vorbereitung der Schrittweite | Vorgeräusche, Stille und harte Impulse |
| 3 Bit | Pfadvielfalt, gewichtete Fehlerhistorie | Gegen das bisherige Klangprofil testen |
| 4 Bit | Adaptive Fehlerrückführung | SNR-Verlust gegen gewichteten Gewinn abwägen |
| 5 Bit | Feine Störungen und Ausklänge | Zischlaute, Becken und leise Passagen |
| 6 Bit | Annäherung an wahrgenommene Transparenz | Verdeckter Vergleich mit der Quelle |
| 3/2, 4/2, 5/3 M/S | Gemeinsame Bewertung von Mitte und Seite | Clipping, Stereobreite, Phase, Monoverträglichkeit |

### Rechenbudget

**E02** und **E12** · Die Zeitfaktoren beziehen sich für den Vergleich auf V28 adaptiv mit demselben Ausschnitt, Format und vergleichbarem Profil auf demselben PC. Bei Automatik zusätzlich deren gesamte Laufzeit einschließlich verworfener Kandidaten ausweisen. Die Pfadzahlen sind Versuchslimits für schwierige Stellen. Der Standard braucht diese Breite nicht durchgehend.

| Stufe | Zeitbudget | Maximal gleichzeitig verfolgte Pfade je Kanal | Vorgehen |
| --- | ---: | ---: | --- |
| Schnell | Möglichst kurz | 16 | Ein Durchlauf, Shaping verfügbar |
| Standard | Bis 1,10× | 64 | Schneller Start und gezielte Korrekturen |
| Qualität | Bis 3× | 128 | Größere Suche an Problemstellen |
| Master | Bis 20× | 512 | Mehrere Kandidaten und lokale Optimierung |
| Extrem | Kein festes Zeitlimit | 2.048 | Frei begrenzbare Suche mit Pause und Abbruch |

Vor dem Start Kosten abschätzen und tatsächliche Überschreitungen melden. Bei engem Budget zuerst Kandidatenzahl oder Durchläufe reduzieren. Ein explizit gewähltes Shaping bleibt aktiv. Bei Extrem gelten Benutzerabbruch, optionales Zeitlimit und ein einstellbarer Stopp nach ausbleibender Verbesserung. Speicherverbrauch begrenzen und die wirksame Pfadzahl ausweisen.

## Messplan

### Ausgangswerte und Ziele

Die [V28-Messungen](Quality_V28.md) umfassen „Kakao bei Lotte“ und „Satt und stolz“ mit je 1.357.056 Frames bei 44,1 kHz. Verglichen mit V27 adaptiv ohne separates Shaping senkte Feedback 2. Ordnung bei 4 und 5 Bit den gewichteten Fehler um 2,10 und 2,26 dB. Bei 3 Bit stieg er um 0,40 dB. Die adaptive Nachsuche mit Feedback 2. Ordnung allein brachte im Mittel nur 0,0044 dB weniger gewichteten Fehler gegenüber dem schnellen V28-Durchlauf. Das begründet die Reihenfolge der Versuche.

**E44** · Angestrebte zusätzliche Reduktion des gewichteten RMS-Fehlers gegenüber V28. Das sind Forschungsziele, keine zugesagten Gewinne oder Hörbarkeitsschwellen.

| 2 Bit | 3 Bit | 4 Bit | 5 Bit | 6 Bit | Hybrid |
| ---: | ---: | ---: | ---: | ---: | ---: |
| 1–3 dB | 1,5–3 dB | 1–2 dB | 0,5–1,5 dB | 0,5–1 dB | 1–2 dB |

Vor der Parameterabstimmung pro Format die V28-Referenz und Einstellungen festhalten. Drei Vergleiche getrennt führen. Erstens gegen die letzte akzeptierte Variante mit nur einer geänderten Einstellung, zweitens gegen V28 einschließlich der stärksten bekannten V28-Klangvariante und drittens gegen den eigenen schnellen Durchlauf. Für neue Profile die nächstliegende feste Referenz angeben. Formatwechsel, Downmix und Abtastratenwechsel gesondert kennzeichnen.

### Prüfungen nach jeder Änderung

| Prüfschritt | Umfang und Durchführung | Was im Log steht |
| --- | --- | --- |
| 1. Korrektheit | Jeden erzeugten Teststream mit [separatem JS-Decoder](verify-adpx.cjs) prüfen. Unveränderte Pfade zusätzlich byteweise vergleichen. | Header, Länge, Füllbits, Differenz zum rekonstruierten PCM gleich null, Wiederholbarkeit |
| 2. Kurzvergleich | Beide Titel, 18 Formate, je 8.192 Frames ab Frame 0, 449.621 und 899.242. Pro Einstellung 108 Paare. | Zeiten, Qualitätswerte, beste und schlechteste Abschnitte je Titel und Format |
| 3. Grenzfälle | Stille, minimale Pegel, Impuls, Sweep, feste Sinustöne, Sättigung, gleiche und gegenphasige Kanäle, ein stummer Kanal. Längen vor, auf und nach Paket- und 256-Frame-Grenzen. | Störton, Vorgeräusch, Clipping, erster abweichender Zustand, letzter Teilblock |
| 4. Vollvergleich | Für jede zu übernehmende Encoderänderung beide vollständigen Titel in allen 18 Formaten je betroffener Konfiguration. 36 Paare pro Einstellung. | Gesamtwerte, Extremfälle, Dateigröße, Annahme oder Ablehnung mit Grund |
| 5. Profile und Bedienung | Die [252 V28-Profilfälle](v28-profiles.csv) erhalten und neue Optionen ergänzen. Kombinierte Automatiken, Profilwechsel, Abbruch, Download und JSON prüfen. | Angeforderte und tatsächlich aktive Einstellungen, Rangfolge, Fallbacks und Browserfehler |

**Laufzeit.** Erstes Paar viermal aufwärmen, danach vor jedem Fall mindestens einmal. Vier serielle Messungen je Variante in wechselnder Reihenfolge, Median der beiden mittleren Werte. Auf demselben PC und mit demselben dekodierten Quell-PCM messen. Import und unabhängige Prüfung getrennt ausweisen. Analyse, Kodierung, Nachsuche, Vorauswahl, Transfers, Gesamtlaufzeit und Echtzeitfaktor dokumentieren. Parallele Volltests liefern Qualitätsdaten. Beschleunigung erst im seriell kontrollierten Vergleich bewerten.

**Qualität.** SNR, segmentalen SNR, Tiefpass-SNR, [gewichteten RMS-Fehler](weighted24.cjs), Rausch-Maskierungs-Verhältnis, Modellwert, schlechtestes Prozent, Fehler vor und bei Einsätzen, periodische Fehler, Spitzenabweichung, Clips und Stereoabweichungen erfassen. Bei SNR ist höher besser, bei Fehler und Modellwert niedriger. Deltas als Kandidat minus Referenz angeben. Mittelwert, schlechtesten Fall und Zahl der Gewinne getrennt je Format ausgeben. Das interne Modell ist kein normierter MOS- oder PEAQ-Wert.

**Protokoll.** Pro Versuch eine eigene CSV und eine JSON-Datei unter `tests/` mit Version, Versuch, Code-Stand, Browser, Backend, Prüfsummen von PCM und Konfiguration, Start, Länge, Zufallsstartwert, Profil, Laufzeit, Speicherbedarf, Qualitätswerten, Referenz und Entscheidung. Beispiel für den ersten Versuch ist `v29-01-feedback2.csv`. Auch negative Ergebnisse dokumentieren. Reine UI-Änderungen mit einem Vorher-nachher-Vergleich der Audioausgabe absichern. Keine lokalen Musikdateien, Pfade, nutzerbezogenen Hörprofile oder Wiederaufnahmedaten veröffentlichen.

**Wann übernehmen?** Bei falscher Rekonstruktion, defektem Zustand, falscher Größe oder unbemerktem Profilwechsel wird die Variante verworfen. Bei widersprüchlichen Qualitätsmaßen bleibt sie bis zum Hörvergleich eine auswählbare Testoption. Auch kleinere belegte Gewinne unterhalb der E44-Ziele sind wertvoll. Höhere Kosten können eine Zuordnung zu Qualität, Master oder Extrem begründen. Zusätzliche unbekannte Titel für die unabhängige Prüfung reservieren. Mit den zwei vorhandenen Titeln lässt sich keine allgemeine Überlegenheit belegen.

## V29

### Rückgekoppelte Vorausschau und Noise Shaping

**Ergebnis** · [V29 mit Messbericht](Quality_V29.md) und [Vergleich aller 18 Formate](v29-summary.csv). Der Hörvergleich steht aus. Die Vorausschau und die Versuchsfilter sind wählbar. Die Voreinstellungen bleiben unverändert.

**Start** · [V28](../Encoder_V28.html) als Referenz unverändert lassen. Kandidaten in `experiments/` getrennt testen. Die vorhandenen [Profiltests](v28-profiles.cjs), [Zeitmessungen](v27-timing.cjs) und [Volltests](v24-full.cjs) versionsfähig erweitern. Mit deaktivierten Neuerungen muss der Vergleich gegen V28 bytegleich sein.

- [x] **29.1** · Den [Vorversuch](Plan_V29.md#vorversuch-zur-vorausschau) bei Feedback 2. Ordnung reproduzieren. In `search()` für jeden möglichen ersten Folgecode PCM, Index und Zielfehler fortschreiben. Daraus das zweite Ziel mit den Koeffizienten 0,55 und −0,12 berechnen. Echte Pfadzustände unverändert lassen und Prognosekosten nur zur Rangfolge verwenden. Vorbild ist die rekursive Suche in [ADPCM-XQ](https://github.com/dbry/adpcm-xq/blob/master/adpcm-lib.c).
- [x] **29.2** · Eine unabhängige vollständige Rechnung über 16 Codepaare bei 2 Bit und 64 bei 3 Bit aufbauen. Jeden besuchten Pfad gegen diese Rechnung prüfen. Den Verlust durch eingeschränkte Vorauswahl getrennt messen. Anschließend dynamische Gewichte, zweite Verzögerung und FFT-Maske aus der ursprünglichen Zeitposition übernehmen. Andere Bitbreiten einzeln untersuchen.
- [x] **E09** · Einen festen Anteil mit einem signalabhängigen Anteil mischen. Zunächst 0, 25, 50, 75 und 100 % dynamischen Anteil vergleichen. Gewichte pro Kanal glätten, bei Stille und plötzlichen Einsätzen vorsichtig absenken. Dieselbe Gewichtskurve bei Hauptsuche, Vorschau und Nachsuche verwenden. Die [DAFx-Arbeit über ADPCM und Fehlerrückführung](https://dafx.de/paper-archive/2008/papers/dafx08_40.pdf) liefert den Forschungsansatz.
- [x] **E19** · Ordnungen 1 und 2 als Kontrolle, danach 3 und 4, schließlich 6 und 8 in Master und Extrem testen. Alle benötigten Restfehler im Pfad und an der Blockgrenze sichern. Zunächst konservative Koeffizientenbegrenzung, Impuls- und Dauertontests, Überlauf- und Schwingungserkennung einsetzen. Bei instabilem Profil die Variante verwerfen und ein geprüftes aktives Profil anbieten. Die tatsächlich verwendete Ordnung im Log ausweisen.
- [x] **E03** · Feste Profilwahl, bestehende Automatik einschließlich „Aus“ und neue „Automatik mit Shaping“ getrennt anbieten. Letztere darf nur aktive Profile ausgeben. Beide Feedback-Profile in den Vergleich aufnehmen. Die neutrale Fassung bleibt interne Messreferenz. Erst Kandidatenliste, dann SNR-Grenze, danach Rangformel einzeln testen. Für 4 und 5 Bit die bisherige 1-dB-Grenze gegen 1,25 und 1,5 dB vergleichen. Keine pauschale Lockerung für 6 Bit. Scheitern alle aktiven Kandidaten an harten Prüfungen, den Grund anzeigen und keinen ungültigen Stream freigeben.

**Abnahme** · In den [36 Volltests mit Feedback 2. Ordnung](all-modes-v28-feedback2.csv) fällt der SNR für alle zwölf 4- und 5-Bit-Fälle gegenüber der [neutralen Referenz](all-modes-v27-final.csv) um mehr als 1 dB. Für jeden dieser Fälle muss das neue Protokoll zeigen, welcher Kandidat gewinnt und warum. Bei 3 Bit bleibt die interne Klanggewichtung Pflichtvergleich. Die Option mit garantiert aktivem Shaping muss auch in Kombination mit Stereo-Automatik aktiv bleiben. Bei Post-Gewichtung den bisherigen Rückfall auf die reguläre Suche kenntlich machen.

## V30

### Adaptive Trellis-Suche und gezielte Nachoptimierung

**Technischer Stand** · [V30](../Encoder_V30.html) verbindet [Anschlusssuche](Quality_V30.md), [Fenstersuche](Quality_V30b.md) und die [adaptive Vorausschau mit Pfadvielfalt](Quality_V30_Final.md). Die neuen Optionen bleiben bis zum Hörvergleich ausgeschaltet. Die Breiten bis 2.048 Pfade wurden im Labor geprüft. Das Bedienfeld für die Zeitbudgets kommt später. [Einzelvergleiche](v30-adaptive-deltas.csv) · [Serielle Laufzeiten](v30-14-timing.csv).

- [x] **E11** · Je nach Schwierigkeit 2, 4, 6, 8, 12, 16 und bis zu 32 Folgesamples betrachten. Zuerst gute Pfade finden. Nur mit nachweisbarer Kostenschranke endgültig verwerfen, ansonsten die besten Pfade innerhalb des Budgets weiterverfolgen. Die begrenzte Suche als Näherung kennzeichnen. Kurze Folgen gegen vollständige Suche prüfen.
- [x] **Verschiedene Pfade erhalten** · Gleiche PCM-Werte mit unterschiedlichen Schrittindizes oder Fehlerhistorien können unterschiedliche Fortsetzungen haben. Den verfügbaren Platz nach E12 auf unterschiedliche Zustände verteilen. Bei mehr als 256 Pfaden ausreichend breite Elternindizes verwenden. Grenzfälle 255, 256, 257, 512 und 2.048 sowie Speicherverbrauch testen.
- [x] **E13** · Bei Problemstellen 16, 32, 64, 128 oder 256 Samples zurückgehen. Zunächst zwei und vier mögliche Anschlüsse desselben Pfads prüfen, danach mehrere Endpfade und überlappende Fenster. Nachlauf bei Bedarf bis zum nächsten exakten Anschluss verlängern. Bei erschöpftem Budget ohne gültigen Anschluss die alte Fassung behalten.
- [x] **Wiederholung** · Änderungen mit identischer Eingangsposition vollständig nachspielen. PCM, Index und weiterverwendete Filterwerte müssen am nächsten unveränderten Block exakt passen. Am Dateiende entfällt nur der Anschluss. Überlappungen zusammenfassen oder nach Übernahme betroffene Zustände neu bilden. Bei M/S den aktuellen Partnerkanal berücksichtigen. [Opus SILK](https://github.com/xiph/opus/blob/main/silk/NSQ_del_dec.c) dient als Beispiel für die verzögerte Pfadentscheidung.

**Abnahme** · Den [Anschlusstest](v28-joins.cjs) für alle Fehlerhistorien und Überlappungen erweitern. Unabhängig ab Sample null nachrechnen. Die Nachsuche innerhalb desselben Profils behält zunächst die V28-Schutzregeln. Modellwert besser, SNR mindestens gleich, keine höheren Spitzen oder zusätzlichen Clips. Schlechtestes Prozent höchstens +0,05 dB, Vorgeräusch höchstens +0,1 dB. Eine spätere klangorientierte Alternative separat und verdeckt testen. Protokollieren, wie viele Abschnitte keinen Kandidaten, keinen Anschluss, höhere Filterkosten oder eine Ablehnung im Dateivergleich hatten.

## V31

### Psychoakustik und gemeinsame Bewertung

**Technischer Stand** · [ADPX Studio V31](../Encoder_V31.html) verbindet [FFT- und Einsatzanalyse](Quality_V31.md) mit der [Bewertung rekonstruierter Kandidaten](Quality_V31_Final.md). Die Auswahl nach ADPX-31.1 bleibt ein zuschaltbarer Versuch. Im Vergleich der Shaping-Profile ist der unabhängige gewichtete Fehler in 13 Ausschnitten niedriger und in 13 höher. [Serielle Messung](v31-timing.csv) · [Vollständige Titel](v31-score-deltas.csv).

- [x] **E16** · FFT-Fenster mit 128, 256, 512, 1.024, 2.048 und 4.096 Samples sowie 32, 48 und 64 Bändern vergleichen. Kurze Fenster für Einsätze, lange für Bass und stationäre Töne. Die zeitlichen Mittelpunkte ausrichten und die Auswertung an die tatsächliche Abtastrate anpassen.
- [x] **E17** · Vor, während und nach einem Einsatz getrennt bewerten. Vorgeräusche stark gewichten, den eigentlichen Impuls erhalten und nach dem Einsatz die zulässige Maskierung kontrolliert abklingen lassen. Die Zeitfenster in Millisekunden definieren und je Abtastrate in Samples umrechnen.
- [x] **E18 · Messung** · Periodische Fehlermuster, stabile Pfeiftöne und Harmonische gegen breitbandige Fehler gleicher Energie testen. Vollständig rekonstruierte Kandidaten vergleichen. [100 synthetische Fälle](v31-cases.csv).
- [ ] **E18 · Pfadsuche** · Eine kostengünstige Näherung erst nach Prüfung der widersprüchlichen Profilvergleiche und der Hörbarkeit in die Pfadauswahl einbauen.
- [x] **E20** · Ein versioniertes ADPX-Modell aufbauen. Die Einzelmaße anhand fester Testsignale auf eine vergleichbare Skala bringen. Fehlende Größen auslassen und die verbleibenden Gewichte auf 100 % normieren. Vergleichswerte aus V28 mit unveränderter alter Bewertungsfunktion weiterführen.

| Anteil | Startgewicht |
| --- | ---: |
| Rauschen oberhalb der Maskierungsschwelle | 30 % |
| Tonale und harmonische Störungen | 20 % |
| Transienten und Vorgeräusche | 15 % |
| Frequenzgewichteter Fehler | 15 % |
| Räumliche Abweichungen | 10 % |
| Schlechteste Abschnitte | 5 % |
| SNR als normierte Fehlerstrafe | 5 % |

**Abnahme** · Identität, schrittweise zunehmendes Rauschen, Einzelton, künstliches Vorgeräusch, Kanaltausch und Dekorrelation testen. Für die unabhängige Kontrolle den bisherigen RMS-Vergleich außerhalb der Optimierung behalten. Wenn derselbe Wert in die neue Zielfunktion eingeht, ihn als Optimierungsgröße kennzeichnen und zusätzliche unabhängige Prüfungen sowie verdeckte Hörvergleiche einsetzen. Scores unterschiedlicher Modellversionen nur nach Neuberechnung beider Seiten vergleichen.

## V32

### Wavelets und optionale Signalvorverarbeitung

**Wavelets** · Nach dem [Haar-Versuch](Quality_V32.md) wurden [elf Filter](v32-comparison.csv), [924 Rücktransformationen](v32-roundtrip.csv) und [beide Titel in allen Formaten](v32-deltas.csv) geprüft. Die [Nachsuche](../Encoder_V32.html) lässt sich zuschalten. Die [Vorverarbeitung](v32-soften.csv) bleibt nach gemischten Ergebnissen im Testskript. [Bericht und Reproduktion](Quality_V32_Wavelets.md).

**Bandbreite und Spitzen** · [V32b](../Encoder_V32b.html) prüft Vorverarbeitung separat gegen die bisherige Ausgabe. [606 Bandbreitenversuche](v32b-grid.csv), [Schrittweite](v32b-steps.csv), [Spitzenversuche](v32b-peaks.csv), [Vollvergleiche vor Auswahl](v32b-full.csv) und [nach Auswahl](v32b-release.csv) sind dokumentiert. [Messwerte und Grenzen](Quality_V32b.md).

- [x] **E21** · Erst die reine Fehleranalyse testen. FFT allein gegen DWT, stationäre Wavelet-Transformation (SWT), Wavelet-Pakete und Kombinationen vergleichen. Haar, Daubechies 4/6/8, Symlets, Coiflets und biorthogonale Filter mit eindeutiger Filterkennung prüfen. Messgrößen sind Treffer bei Einsätzen, Fehlalarme, Empfindlichkeit gegenüber einer Verschiebung um ein Sample, Zeit und Speicher. Grundlagen liefern [adaptive Wavelet-Pakete für Audio](https://www.sciencedirect.com/science/article/abs/pii/S0165168402004899) und die [SWT-Dokumentation](https://pywavelets.readthedocs.io/en/stable/ref/swt-stationary-wavelet-transform.html). Die Umsetzung erfolgt lokal im Encoder.
- [x] **E07** · Original-PCM unverändert halten. Jede Vorverarbeitung separat abschaltbar machen und als eigenen Kandidaten gegen die unverarbeitete Kodierung antreten lassen. Für die Qualitätsprüfung immer dieselbe ursprüngliche Quelle, Kanalzahl und Zeitachse verwenden.
- [x] **E22** · Hin- und Rücktransformation zunächst ohne Veränderung prüfen. Randbehandlung, Laufzeitversatz und Pegel dokumentieren. Danach ausschließlich ausgewählte schwache, maskierte Koeffizienten graduell abschwächen. Auf verlorene Obertöne, Vor- und Nachschwingen kontrollieren.
- [x] **E23** · Die volle Bandbreite bleibt Vergleichskandidat. Bei 44,1 kHz für 2 Bit 8/10/12/14/16/18 kHz, für 3 Bit 12/14/16/18/20 kHz, für 4 Bit 16/18/20 kHz und für 5 Bit 18/20 kHz testen. Für 6 Bit volle Bandbreite bevorzugen. Nur realisierbare Grenzfrequenzen unterhalb der halben Abtastrate mit ausreichendem Übergangsband zulassen. Änderungen weich überblenden.
- [x] **E24** · Extreme Spitzen mit und ohne minimale Abschwächung oder Umverteilung über wenige Samples vergleichen. Zuerst die Vorbereitung der Schrittweite aus V30 testen. Lokale Energie, Impulshöhe, Zeitpunkt und Vorgeräusch kontrollieren. Keine pauschale Dynamikkompression.

**Abnahme** · Reine Analyse muss bei ausgeschalteter Steuerung die ADPX-Bytes unverändert lassen. Die Wirkung jedes Eingriffs getrennt für vorverarbeitetes PCM und endgültige ADPX-Rekonstruktion gegen das Original ausweisen. Bei Detailverlust bleibt die unveränderte Variante verfügbar.

## V33

### Gemeinsame Stereo- und Hybridoptimierung

[Versuche und Empfehlung](Quality_V33.md) · [Formatvergleich](v33-layouts.csv) · [Messwerte](v33-summary.csv). Die zusätzlichen Pfade brachten über vollständige Titel keinen stabilen Vorteil. Die Eingriffe ins Seitensignal blieben nach dem Kurztest im Labor.

- [x] **E14** · Mehrere M/S-Pfadpaare im zurückgerechneten L/R-Signal bewerten. Erst mit wenigen Partnerpfaden starten und die Paarzahl nur an auffälligen Stellen erhöhen. Unterschiedliche Bitbreiten der Mitte und Seite bei Prognose, Shaping und Pfadbudget berücksichtigen.
- [x] **E25** · Als eigene Kandidaten tiefe Frequenzen stärker in der Mitte bündeln, maskierte Seitenanteile vorsichtig absenken und hochfrequente Seitenbänder getrennt behandeln. Stereobreite zeitlich glätten. Den unveränderten Stereokandidaten stets mitführen.
- [x] **Formatwahl** · Bei gleicher Nutzbitrate 3/3 L/R oder M/S gegen 4/2 M/S sowie 4/4 gegen 5/3 M/S messen. 3/2 mit fünf Bit pro Stereoframe separat behandeln. Eine feste Formatwahl darf die Automatik nicht überschreiben.

**Abnahme** · Neben L/R-Fehler, Clipping und Kanalbalance auch Phasenlage, Kohärenz, Monosumme und Seitenenergie bei identischen, gegenphasigen und einseitigen Kanälen kontrollieren. Eine bessere Monosumme bei kollabierendem Stereobild reicht nicht aus.

## V34

### Mehrkernbetrieb, WebAssembly und SIMD

**Erster Stand** · [V34](../Encoder_V34.html) ist offline nutzbar. [Pool und Messprotokoll](Quality_V34.md) sowie [Vergleich nach Workerzahl](v34-pool.json). E10 ist für vollständige Kandidaten einschließlich ihrer Analyse umgesetzt. Nachsuchfenster innerhalb eines einzelnen Kandidaten bleiben seriell. E31 und E32 sind für die M/S-Transformation umgesetzt. Sättigung, Kosten und einfache Filter sind separat im Labor getestet.

- [ ] **E10** · Einen gemeinsamen Pool von Web Workern einrichten. Standardmäßig einen verfügbaren logischen Kern für die Bedienung freihalten, mindestens einen Rechenworker vorsehen und die Obergrenze einstellbar machen. Die tatsächliche Zahl anhand von Speicher und Messungen wählen. Unabhängige Kandidaten, Analysen und konfliktfreie Fenster parallelisieren. Eine fortlaufende Prädiktorkette nur mit geprüftem Startzustand aufteilen.
- [ ] **E31** · JavaScript als vollständige Referenz und Rückfall behalten. Rechenkerne für Übergangstabellen, Kosten, Filter und Transformationen einzeln in [WebAssembly](https://webassembly.org/) erproben. Module samt versionsgleichem Quellcode reproduzierbar bauen und in die jeweilige HTML-Datei einbetten.
- [ ] **E32** · Mit [128-Bit-SIMD](https://github.com/WebAssembly/simd/blob/main/proposals/simd/SIMD.md) unabhängige Kandidaten und Messfenster gemeinsam auswerten. Vorzeichen, breite Akkumulatoren, Sättigung und nicht vollständig gefüllte Vektoren prüfen.
- [x] **Auftragsverwaltung** · Jeder Auftrag erhält Kennung, Konfiguration, Speicherbudget und Abbruchsignal. Nach Dateiwechsel veraltete Ergebnisse ignorieren. Normale Worker-Nachrichten bleiben verfügbar, wenn gemeinsam nutzbarer Speicher fehlt. Die HTML-Datei muss auch ohne lokalen Server funktionieren.

**Abnahme** · Gleiche Eingaben und Startwerte bei verschiedener Workerzahl wiederholen. Integer-Kerne bitgenau gegen JS prüfen. Bei Fließkommaanalysen Toleranzen vorher definieren und knappe Entscheidungen in JS nachprüfen. Laufzeit samt Worker-Start und Datenkopien gegen JS messen.

## V35

### WebGPU, Gerätewahl und Zwischenstände

- [ ] **E33** · Über [WebGPU](https://www.w3.org/TR/webgpu/) und eingebettete [WGSL-Shader](https://www.w3.org/TR/WGSL/) unabhängige Filtervarianten, FFTs, Wavelets und Bewertungen in Gruppen rechnen. Die sequenzielle ADPCM-Zustandskette zunächst auf der CPU lassen. Bei fehlender Unterstützung, Geräteverlust oder ungültigen Ergebnissen auf den geprüften CPU-Pfad wechseln.
- [ ] **E34** · Beim ersten Start einen überspringbaren lokalen Benchmark mit festen Diagnosesignalen anbieten. JS einzeln und parallel, Wasm, SIMD und GPU pro Rechenkern vergleichen. Erst Korrektheit, dann Aufwärmen, Transfer, Berechnung und Rücklesen prüfen. Workerzahl und Gruppengröße speichern. Bei geänderter Umgebung neu prüfen. Manuelle Auswahl und Zurücksetzen ermöglichen.
- [ ] **E35** · Pause, Fortsetzung, Zeitlimit, Stillstandserkennung und Export des besten vollständigen Kandidaten anbieten. Zwischenstände enthalten Prüfsummen, Versionsstand, Einstellungen, Suchposition, Zufallszustand, Scores und die Angaben zum reproduzierbaren Wiederaufbau des Gewinners. Nach Neustart die Originaldatei erneut zuordnen und prüfen. Bei Abweichung keine Zustände vermischen.

**Abnahme** · Fehlende GPU, abgebrochene Berechnung, erschöpften Speicher, Browser-Neustart und ausgetauschte Quelldatei simulieren. Bei gleicher Konfiguration muss der rekonstruierte Zwischenstand zum gespeicherten Prüfwert passen. Bei nicht deterministischen Backends den Gewinner vor dem Speichern über den reproduzierbaren JS-Pfad sichern und dessen Prüfsumme ablegen. Lokale Speicherung getrennt vom Lernprofil verwalten. Wenn sie nicht verfügbar ist, einen herunterladbaren Wiederaufnahmestand anbieten. Die beste vollständige Ausgabe bleibt während der laufenden Sitzung exportierbar.

## V36

### Automatische Parametersuche und evolutionäre Optimierung

- [ ] **E26** · Zuerst feste Regeln und eine begrenzte Rastersuche messen. Bei gleichem Zeit- und Versuchsbudget [Differential Evolution](https://link.springer.com/article/10.1023/A:1008202821328), [Simulated Annealing](https://www.science.org/doi/10.1126/science.220.4598.671) und [bayessche Optimierung](https://papers.nips.cc/paper/2012/hash/05311655a15b75fab86956663e1819cd-Abstract.html) vergleichen. Parametergruppen getrennt abstimmen, dann die besten Kombinationen gemeinsam. Zulässige Bereiche aus V29–V33 verwenden.
- [ ] **E27** · Pro Titel repräsentative laute, leise, tonale und impulshaltige Stellen auswählen. Einstellungen aus messbaren Merkmalen ableiten, anschließend andere Stellen und die gesamte Datei prüfen. Innerhalb des Titels nur encoderinterne Parameter variieren. Profilübergänge glätten und Filterhistorien fortführen.
- [ ] **E15** · In Master und Extrem einzelne Codes oder kurze Codefolgen mutieren, die Umgebung mit V30 reparieren und vollständig nachspielen. Die laufende Suche darf vorübergehend schlechtere Zwischenlösungen untersuchen. Der beste gültige Gesamtstream bleibt davon getrennt. Zufallsstartwert, Generationen, Rechenzeit und letzte Verbesserung protokollieren.

**Abnahme** · Gleiche Kandidatenbudgets und gleiche Zeitbudgets getrennt vergleichen. Suchverlauf mit gespeichertem Startwert reproduzieren. Fortschritt als Qualitätsgewinn pro zusätzlicher Rechenzeit ausweisen. Ohne GPU muss die Suche mit kleineren Arbeitsgruppen weiter funktionieren.

## V37

### Lokales Lernen und persönliche Hörprofile

- [ ] **E28** · Gegen einfache Entscheidungsregeln zunächst ein kleines Netz mit 64 Eingangsmerkmalen und Schichten von 128, 64 und 32 Einheiten testen. Ausgaben schlagen Filter, Pfadzahl, Problemstellen und Wavelet-Einstellungen vor. Die tatsächliche Kodierung samt Qualitätsprüfung entscheidet. Training und Auswertung erfolgen lokal. Die beiden bisherigen Titel genügen für einen Funktionstest. Für Aussagen über neue Musik komplette unbekannte Titel zurückhalten.
- [ ] **E29** · Freiwillige lokale Lerndatenbank über [IndexedDB](https://www.w3.org/TR/IndexedDB-3/) mit versioniertem JSON-Import und -Export. Nur abgeleitete Merkmale, Verfahren, Parameter, Laufzeit, Ergebnis und Ablehnungsgrund speichern. Keine Audiodaten. Deaktivieren, Zurücksetzen und Löschen anbieten. Ohne Datenbank bleibt der neutrale Betrieb vollständig nutzbar.
- [ ] **E30** · Freiwillige verdeckte Präferenzen zunächst aus der vorhandenen A/B-Funktion sammeln. Persönliche Gewichtungen für Rauschen, Höhen, Impulse, Tonalität und Räumlichkeit getrennt vom neutralen Modell speichern. ABX-Antworten nicht als Klangpräferenz auslegen. V38 ergänzt Mehrfachbewertungen. Bei wenigen oder widersprüchlichen Bewertungen die Unsicherheit sichtbar machen.

**Abnahme** · Titelweise trennen, damit Ausschnitte derselben Aufnahme nicht gleichzeitig Training und unabhängigen Test bilden. Regeln, Netz und persönliche Gewichtung jeweils abschaltbar vergleichen. Kein lernendes Verfahren darf die Kompatibilitäts- oder Zustandsprüfung umgehen. Ohne belastbare Gegenprobe bleibt das Netz experimentell.

## V38

### Bedienung, Analyse und Hörstudio

- [ ] **E36** · „Einfach“ für Datei, Format, Qualitätsstufe und Start. „Experte“ für Shaping, Trellis, Vorverarbeitung und Hardware. „Labor“ für Parameterreihen, Einzelmessungen und Experimente. Letzte Ebene und Einstellungen lokal merken, neutrale Voreinstellung wiederherstellbar halten.
- [ ] **E37** · Original, Rekonstruktion, Differenz, Spektrogramm und psychoakustische Fehler auf einer gemeinsamen Zeitachse darstellen. Bis zum Sample zoomen, Bereiche markieren, zu Problemstellen springen und Code, Schrittindex, Filtergewichte sowie korrigierte Abschnitte einblenden.
- [ ] **E38** · Tasten 1–6 für Original, aktuelle Ausgabe, besten Kandidaten, pegelgeschützte Differenz, Wiedergabefilter und Vergleichskandidat. Synchron umschalten, markierte Bereiche wiederholen, langsamer abspielen und Mono, L/R, Mitte oder Seite abhören. A/B und ABX um eine zufällig angeordnete Mehrfachbewertung mit offener und versteckter Referenz, Anker und Skala 0–100 erweitern. An [webMUSHRA](https://www.audiolabs-erlangen.de/resources/webMUSHRA) und [ITU-R BS.1534](https://www.itu.int/rec/R-REC-BS.1534/en) orientieren. Einen internen Hörvergleich als solchen ausweisen.
- [ ] **E39** · Phase, Kandidaten, Annahmen, Ablehnungsgründe, Worker, GPU, Laufzeit und bisher besten Messwert live darstellen. Qualitätskurve über der Zeit. Bei offenem Extremmodus nur eine belastbare Restzeitschätzung zeigen, sonst seit der letzten Verbesserung verstrichene Zeit.
- [ ] **E40** · Eine Vergleichsmatrix über alle 18 Formate erzeugen. Größe, Bitrate, Zeit, Einzelmaße, Anhören und Export je Zeile. Beste Qualität unter einer Größengrenze, kleinste Datei über einer Mindestqualität und abflachende Qualitätskurve anzeigen. Nur nach vergleichbaren Kriterien sortieren. CSV, JSON und lokalen HTML-Bericht exportieren.

**Abnahme** · Im Browser Quellenwechsel, Zoom, Kanalzuordnung, synchrone Wiedergabe, Schleifengrenzen, Anonymisierung, Pegelschutz, Auflösung und Exporte testen. Während verdeckter Bewertungen dürfen Dateinamen, Grafiken, Reihenfolge und Messwerte keine Kandidaten verraten. Die Vergleichsmatrix muss dieselben Ergebnisse liefern wie die Einzelkodierungen.

## V39

### Musiksammlungen, Speicherbudget und Abtastraten

- [ ] **E41** · Mehrfachauswahl und Ordner mit Unterordnern einlesen, ersatzweise eine Dateiliste. Warteschlange priorisieren und auf denselben begrenzten Worker-Pool wie Einzelaufträge verteilen. Pro Titel Fortschritt und Zustand sichern. Fehler protokollieren und andere Titel fortsetzen. Namenskollisionen ohne Überschreiben auflösen. Sammlung als Einzeldateien oder optionales ZIP mit Gesamtbericht exportieren. Originale bleiben unverändert.
- [ ] **E42** · Für jeden Titel alle erlaubten Kombinationen aus Format, Kanalzahl und freigegebener Rate erfassen. Unzulässige oder unter der Mindestqualität liegende Kandidaten ausschließen. Bei gleicher oder schlechterer Qualität größere Varianten entfernen. Dann unter der gemeinsamen Bytegrenze genau eine Variante pro Titel wählen. Alternativ ein einheitliches Albumformat vorgeben. Kanalzahl nur mit entsprechender Einstellung ändern.
- [ ] **E43** · 48, 44,1, 32, 24 und 16 kHz sowie die Quellrate untersuchen. Vor dem Absenken der Abtastrate das Signal mit einem Anti-Aliasing-Filter bandbegrenzen. Nach der ADPX-Dekodierung zum Vergleich auf die Zeitachse der Quelle zurückrechnen und Filterverzögerung ausgleichen. Den verlorenen Hochtonbereich bei der Qualitätsbewertung mitzählen. Die neue Rate erst nach Kompatibilitätsprüfung für die automatische Ausgabe freigeben.

#### Budgetrechnung

Die Größe einer einzelnen Datei folgt aus [V28 `pack()`](../Encoder_V28.html#L1321) und der unabhängigen [Formatprüfung](verify-adpx.cjs). Für `N` tatsächlich exportierte Frames und `B` Nutzbits je Frame gilt

```text
B = Kanalbits bei Mono
B = linke + rechte Kanalbits oder Mitte + Seite bei Stereo
ADPX-Bytes = 21 + 15 × ceil(N × B / 120)
```

Beispiel für **eine Stunde bei 44,1 kHz** in einer einzelnen Datei mit 158.760.000 Frames. Das Budget von 100 MB entspricht 100.000.000 Byte.

| Stereoformat | Bit je Frame | ADPX-Bytes | Passt |
| --- | ---: | ---: | --- |
| 2/2 | 4 | 79.380.021 | Ja |
| 3/2 M/S | 5 | 99.225.021 | Ja |
| 3/3 oder 4/2 M/S | 6 | 119.070.021 | Nein |

Bei mehreren Titeln fallen Header und Aufrundung **je Datei** an. Ein ZIP hat eine eigene Größe. Die Oberfläche unterscheidet ADPX-Budget und Archivgröße sowie MB und MiB. Bei einer harten Archivgrenze auch das erzeugte Archiv messen. Wenn die Mindestqualität nicht ins Budget passt, den kleinsten erreichbaren Gesamtbedarf und die betroffenen Titel nennen. Keine stillen Auslassungen.

**Vorgeschlagene Berechnung** · Pro Titel alle Varianten entfernen, für die es bei gleichem oder geringerem Platzbedarf eine bessere Alternative gibt. Bei gleicher Qualität die kleinere Datei behalten. Die möglichen Gesamtsummen schrittweise um einen Titel erweitern und unterlegene Kombinationen streichen. Als Ausgangswert den nach Spieldauer gewichteten, normalisierten Qualitätsverlust minimieren. Für kleine Testalben mit vollständiger Aufzählung gegenprüfen. Die ausgewählten Titel vollständig kodieren, Mindestqualität und tatsächliche Bytes nachmessen, bei Abweichung die Auswahl neu berechnen.

#### Abtastraten und Wiedergabe

Der [Player](../ADPCM_Decoder.c#L424-L454) liest die Rate und bildet die Periode durch ganzzahlige Division von 3.546.895 durch die Rate. Eine rechnerisch passende Periode belegt noch keine korrekte Tonhöhe oder unterbrechungsfreie Wiedergabe. Die [Web-Audio-Spezifikation](https://www.w3.org/TR/webaudio/#dom-baseaudiocontext-decodeaudiodata) beschreibt die Anpassung an die Rate des Audiokontexts. Deshalb Quellrate, dekodierte PCM-Rate und Exportrate getrennt erfassen.

| Gewünschte Rate | Periode laut Player | Vorhandener Beleg |
| --- | ---: | --- |
| 48.000 Hz | 73 | [Historischer V4-Hörtest](AUDIO_COMPARE.md#L40-L64) auf Core 11350 mit 17 Modi, ohne 6-Bit-M/S |
| 44.100 Hz | 80 | [JS-Vollvergleich V28](Quality_V28.md) in 18 Modi |
| 32.000 Hz | 110 | Wiedergabefreigabe im Plan offen |
| 24.000 Hz | 147 | Wiedergabefreigabe im Plan offen |
| 22.050 Hz | 160 | [A6000, Core 12900](../../../68080-db/47-a6000-adpcm.md#L50) mit stiller 4-Bit-Stereodatei, nur Funktionsprüfung |
| 16.000 Hz | 221 | Wiedergabefreigabe im Plan offen |

**Kontrollgruppe mit 192 kbit/s Nutzdaten** · 2 Bit Stereo bei 48 kHz, 3 Bit bei 32 kHz, 4 Bit bei 24 kHz und 6 Bit bei 16 kHz. Bei allen vier Varianten sind es 192.000 Bit pro Sekunde. Dauer, Tonhöhe, Aliasing, vollständige Wiedergabe und letztes Paket prüfen. Die Tabelle dokumentiert den heutigen Belegstand. Bestehende V28-Exporte bleiben erreichbar. Neue Kombinationen bis zum Nachweis als Laborversuch kennzeichnen. Ein späterer Test am Zielgerät ist ein eigener Arbeitsschritt.

**Abnahme** · Eine Mischung aus kurzen und langen Dateien, gleichen Namen, beschädigten Eingaben, knappem Budget und unlösbarer Mindestqualität testen. Lauf unterbrechen, Quellen neu zuordnen und fortsetzen. Die Liste der fertigen Ausgaben muss genau zu den erfolgreich geprüften Auftragseinträgen passen.

## V40

### Integration und stabile Veröffentlichung

- [ ] Jede Neuerung einzeln abschalten und die wichtigsten Kombinationen erneut prüfen. Besonders Vorverarbeitung plus Noise Shaping, Stereo plus Nachsuche und Lernen plus Automatik untersuchen.
- [ ] Alle 18 Modi auf beiden Volltiteln in JS testen. Dieselben Daten über die verfügbaren beschleunigten Wege prüfen. Automatik, identische Kanäle, gemischte Bitbreiten, alternative Raten und Wiederaufnahme abdecken. Fehlende Hardware als ungetestet kennzeichnen.
- [ ] Pro Format eine konservative Standardwahl und die stärkste geprüfte Qualitätsoption dokumentieren. Ergebnis gegen V28, direkten Vorgänger und die eigene schnelle Fassung ausweisen. Größere Qualitätsgewinne mit den zugehörigen Kosten zeigen.
- [ ] Verdeckte Hörvergleiche auf den auffälligsten Stellen vorbereiten. Menschliche Präferenzen getrennt von automatischen Tests und objektiven Messungen berichten. Ohne Hörurteil keine Aussage zur wahrgenommenen Transparenz treffen.
- [ ] Lokalen Betrieb ohne Netz, Wasm, GPU, gespeicherte Einstellungen oder Trainingsdaten prüfen. Abbruch, Speicherknappheit und Wiederanlauf dürfen weder die Quelle noch bereits abgeschlossene Exporte beschädigen.
- [ ] Stabile Ein-Datei-Fassung, Tests, CSVs, Qualitätsbericht, Änderungsübersicht und bekannte Grenzen zusammen veröffentlichen. Erprobte frühere Fassungen bleiben verfügbar.

## Freigabe

### Fortschritt und Nachweise je Version

| Version | Implementiert | Formate und Qualität geprüft | Browser geprüft | Bericht und Veröffentlichung |
| --- | :---: | :---: | :---: | :---: |
| V29 | [✓ Encoder](../Encoder_V29.html) | [✓ 18 Formate](v29-summary.csv) | [✓ Browser](v24-ui.cjs) | [✓ Bericht](Quality_V29.md) |
| V30 | [✓ Encoder](../Encoder_V30.html) | [✓ 18 Formate](v30-adaptive-summary.csv) | [✓ Browser](v30-release-ui.json) | [✓ Bericht](Quality_V30_Final.md) |
| V31 | [✓ Encoder](../Encoder_V31.html) | [✓ 18 Formate](v31-summary.csv) | [✓ Browser](v31-ui.json) | [✓ Bericht](Quality_V31_Final.md) |
| V32 | [Encoder mit Wavelet-Nachsuche](../Encoder_V32.html) | [18 Formate](v32-summary.csv) | [Browser](v32-ui.json) | [E07, E21 und E22](Quality_V32_Wavelets.md) |
| V33 | ☐ | ☐ | ☐ | ☐ |
| V34 | ☐ | ☐ | ☐ | ☐ |
| V35 | ☐ | ☐ | ☐ | ☐ |
| V36 | ☐ | ☐ | ☐ | ☐ |
| V37 | ☐ | ☐ | ☐ | ☐ |
| V38 | ☐ | ☐ | ☐ | ☐ |
| V39 | ☐ | ☐ | ☐ | ☐ |
| V40 | ☐ | ☐ | ☐ | ☐ |

Die Tabelle wird nach jedem Meilenstein aktualisiert. Ein Feld erhält erst nach erfolgreicher Prüfung einen Verweis auf Bericht, Protokoll oder Commit. Offene Hörtests und ungetestete Beschleuniger werden ausdrücklich genannt. Die Projektdateien für eine Version heißen `Encoder_Vxx.html`, `tests/Quality_Vxx.md` und `tests/vxx-*.cjs` mit zugehörigen Messdaten. Nur geprüfte Projektdateien nach `origin/main` übertragen.

### Start mit V29

1. Gespeicherte Messdaten und V28-Regressionsprüfungen aus dem Verzeichnis `Projects/ADPCM_Decoder` ausführen. Für die Browserprüfung sind Playwright und Chrome erforderlich.
2. V29-Vergleich zunächst mit ausgeschalteten Änderungen durchführen. Testprogramme und Ausgabepfade so trennen, dass kein V28-Protokoll überschrieben wird.
3. Versuch 29.1 mit Feedback 2. Ordnung starten. Die 108 Kurzvergleiche und die Grenzfälle erfassen. Vor der Übernahme die unabhängige Pfadprüfung aus 29.2 und den Vollvergleich durchführen. Erst danach weitere Profile anpassen.

~~~powershell
node tests/v28-results.cjs
node tests/v27-check.cjs 28
node tests/v28-joins.cjs
$env:ADPX_VERSION="28"
node tests/v24-ui.cjs
~~~

Die Forschungshinweise in den einzelnen Versionen begründen die Versuche. Angaben zu Qualität und Geschwindigkeit stammen aus lokalen ADPX-Protokollen oder sind ausdrücklich als Planwerte gekennzeichnet.
