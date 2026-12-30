# ADPX Studio V29 – Entwicklungs- und Prüfplan

> **Früher Entwurf.** Der [bestätigte Masterplan V29–V40](Masterplan_V29_V40.md) legt die aktuelle Reihenfolge und die Abnahmekriterien fest. Die Detailversuche und Messwerte unten bleiben als Referenz erhalten. Die erweiterte Nachsuche ist für V30 und der Mehrfach-Hörvergleich für V38 vorgesehen.

**Stand** · Entwurf für die Umsetzung in JavaScript. [V28](../Encoder_V28.html) bleibt die unveränderte Referenz. Die Zahlen zu V29-Zielen sind Vorschläge für die Versuche. Eine V29-Fassung und ein Hörurteil stehen noch aus.

**Ziel** · Bei gleichem ADPX-Format weniger störendes Rauschen, weniger Vorgeräusche vor Einsätzen und ein stabiles Stereobild erreichen. Vorrang haben 2 und 3 Bit. Der schnelle Durchlauf mit gezielter Nachsuche soll mit Noise Shaping in allen 18 Formaten nutzbar bleiben.

**Erster Versuch** · Die normale Vorausschau über zwei Folgesamples mit Feedback 2. Ordnung in 2 und 3 Bit nachbilden. Erst den isolierten Effekt bestimmen, dann den Filter ändern. Der beste 3-Bit-Vergleich bleibt dabei das bisherige Klangprofil.

## 1. Was wir bereits wissen

Die [V28-Messungen](Quality_V28.md) betreffen zwei Titel mit je 1.357.056 Frames bei 44,1 kHz. Die Referenz ist das aus den MP3s dekodierte, auf 16 Bit gerundete PCM. Für Mono gilt derselbe gerundete L/R-Mittelwert. Die Ergebnisse erlauben Aussagen über diese Titel. Die ursprünglichen Studioaufnahmen liegen nicht vor.

| Befund | Konsequenz für V29 |
| --- | --- |
| Bei 2 Bit verbessert Feedback 2. Ordnung den gewichteten Fehler gegenüber V27 ohne separates Shaping um 0,21 dB. Der Modellwert steigt um 0,034. | Mit und ohne separates Shaping testen. Auf leise Stellen vor Einsätzen achten. |
| Bei 3 Bit verschlechtern sich der gewichtete Fehler um 0,40 dB und der Modellwert um 0,242. | Die bestehende interne Klanggewichtung als eigenen Kandidaten erhalten. |
| Bei 4 und 5 Bit sinkt der gewichtete Fehler um 2,10 und 2,26 dB. Auch der Modellwert sinkt. Der SNR fällt um 1,07 und 1,13 dB. | Die Automatik muss Feedback 2. Ordnung tatsächlich testen. Den Zielkonflikt zwischen SNR und Hörmodell sichtbar machen. |
| Bei 6 Bit sinkt der gewichtete Fehler um 2,06 dB, der SNR um 1,82 dB. Der Modellwert steigt leicht. | Den höheren SNR-Verlust gesondert untersuchen. Keine pauschale Empfehlung für alle hohen Bitbreiten. |
| Bei 16-Band-Shaping verschlechtern sich beide gewichteten Maße in allen 36 Volltests. | Als Vergleich und manuelle Option behalten. Die Zahl der Analysebänder allein ist kein Erfolgskriterium. |
| Mit Feedback 2. Ordnung spart V28 adaptiv gegenüber der regulären V27-Suche 29,1 % Zeit auf den Ausschnitten. Die Nachsuche allein senkt den gewichteten Fehler auf den Volltiteln im Mittel um 0,0044 dB. | Zeitgewinn schützen. Nachsuche an den schwierigsten Stellen prüfen und ihren Zusatznutzen getrennt messen. |

### Vorversuch zur Vorausschau

Im Arbeitsspeicher wurde ausschließlich die zweistufige Prognose der verbesserten 2- und 3-Bit-Suche mit den festen Feedback-Koeffizienten von V28 geändert. Beide Varianten hatten Feedback 2. Ordnung aktiviert. Drei Ausschnitte je Titel und alle betroffenen Kanalvarianten wurden verglichen. Reine 4-, 5- und 6-Bit-Formate dienten auf einem Ausschnitt je Titel als bytegleiche Kontrolle. Insgesamt wurden 72 Paare beziehungsweise 144 Streams dekodiert.

| Format | Paare | Δ gewichteter Fehler | Δ Modellwert | Δ Laufzeit | Paare mit geringerem gewichteten Fehler |
| --- | ---: | ---: | ---: | ---: | ---: |
| 2 Bit | 18 | −0,156 dB | −0,028 | +7,3 % | 17 |
| 3 Bit | 18 | −0,252 dB | +0,016 | +4,7 % | 13 |
| 3/2 M/S | 6 | −0,234 dB | ca. 0 | +0,4 % | 3 |
| 4/2 M/S | 6 | −0,090 dB | −0,020 | +4,3 % | 5 |
| 5/3 M/S | 6 | +0,039 dB | +0,029 | +4,5 % | 3 |

Die Werte sind aus den gerundeten Gruppenmitteln des temporären Versuchs berechnet. Es gibt dafür keine archivierten Einzelmessungen. Phase 1 wiederholt den Test mit vollständigem Log. Besonders 3 Bit und 5/3 brauchen einen Vergleich gegen das Klangprofil. Die Ergebnisse dieser Tabelle lassen sich wegen unterschiedlicher Referenzen und Ausschnitte nicht mit den V28-Volltests verrechnen.

## 2. Was gleich bleibt

- Eine lokal ausführbare `Encoder_V29.html` mit Browser-Worker, ohne Server oder zusätzliche Laufzeitabhängigkeiten. Node.js und Playwright dienen den automatisierten Tests. A6000 und V4 werden für diese Encoderarbeit nicht benötigt.
- ADPX-Header, Reihenfolge und Packung der Codes, 15-Byte-Pakete, Schritt- und Indextabellen, Rundung und Sättigung bleiben unverändert. Keine neuen Steuerbits, Kanalwechsel im Stream oder Filter im Decoder.
- **18 feste Formate** · 2, 3, 4, 5 und 6 Bit jeweils als Mono, L/R und M/S sowie 3/2, 4/2 und 5/3 als M/S. Hybridangaben nennen zuerst die Mitte und dann die Seite. Der entfernte 3/3/2-Modus bleibt entfernt.
- Bestehende feste Profile, Stereo-Automatik, schnelle Suche ohne Nachsuche, reguläre Suche und ABX bleiben erreichbar. Eine feste Shaping-Wahl gilt während der gesamten Kodierung. Aktive Post-Gewichtung behält zunächst den dokumentierten V28-Rückfall auf die reguläre Suche.
- V28-Voreinstellungen bleiben der Ausgangspunkt. Eine experimentelle Option bekommt erst nach der Auswertung einen Platz in der normalen Bedienoberfläche. Änderungen der Voreinstellungen werden separat entschieden.

## 3. Reihenfolge der Umsetzung

| Schritt | Änderung | Entscheidung vor dem nächsten Schritt |
| --- | --- | --- |
| 0 | Referenz, Testdaten und Messwerkzeuge festlegen | V28 reproduzierbar, alle 18 Formate separat dekodierbar |
| 1 | Rückführung im Vorausblick nachbilden | Gewinner je Bitbreite, Rückfälle und Zeitbedarf dokumentiert |
| 2 | Festen und signalabhängigen Filter kombinieren | Kandidaten auf beiden Titeln und künstlichen Signalen eingegrenzt |
| 3 | Shaping-Auswahl neu bewerten | Profilwahl für jeden Vergleich nachvollziehbar und reproduzierbar |
| 4 | Mehrere Anschlüsse bei der Nachsuche prüfen | Filterzustand exakt, Mehrwert gegenüber dem ersten Durchlauf belegt |
| 5 | Verdeckten Hörvergleich und Protokollierung erweitern | Bedienung getestet, Hörurteil getrennt erfasst |
| 6 | Kombination testen und freigeben | Nur erfolgreich geprüfte Änderungen veröffentlichen |

Jeder Schritt beginnt mit der letzten akzeptierten Fassung. Fehlgeschlagene Versuche bleiben mit ihren Messwerten dokumentiert. Sie gehen nicht automatisch in den nächsten Versuch ein. Ein V29-Testschalter pro Änderung ermöglicht das getrennte Ein- und Ausschalten.

### Schritt 0 – Referenz einfrieren

1. V28, Browser- und Node-Version, Betriebssystem, Quell- und PCM-Prüfsummen, Parameter und Startpositionen erfassen. Vorhandene CSVs schreibgeschützt als Vergleich behandeln. Neue Versuche in `experiments/` vorbereiten.
2. Die [V28-Auswertung](v28-results.cjs), [Regression](v27-check.cjs), [Anschlussprüfung](v28-joins.cjs) und [Browserprüfung](v24-ui.cjs) unverändert ausführen. Die neue Fassung mit ausgeschalteten Änderungen gegen V28 byteweise vergleichen.
3. Pro Titel und Format V28 mit Klangprofil, Feedback 2. Ordnung und bisheriger Automatik erfassen. Zusätzlich die schnelle Ausgabe vor der Nachsuche sichern. Die reguläre Suche mit zwölf Pfaden ist eine eigene Geschwindigkeitsreferenz.
4. Einen Ausschnitt pro Titel für die Entwicklung verwenden. Weitere Abschnitte mit Stille, Einsätzen, gehaltenen Tönen, Stimmen, Becken und breiter Stereoverteilung vor der Abstimmung markieren. Da beide Titel bereits zur Entwicklung dienten, einen später verfügbaren dritten Titel nur für die unabhängige Kontrolle verwenden. Bis dahin den begrenzten Testumfang ausweisen.

### Schritt 1 – Rückführung während der Vorausschau

**Ansatz.** [ADPCM-XQ](https://github.com/dbry/adpcm-xq/blob/master/adpcm-lib.c) führt die Fehlerhistorie beim Durchspielen alternativer Codes fort. In V28 nutzt der reguläre Zweischritt in `search()` bei aktivem Shaping für die Prognose noch rohe Folgesamples. Die optionale tiefe 2-Bit-Suche in `deep()` berücksichtigt die Rückführung bereits.

1. **1A** · Den Vorversuch zuerst für festes Feedback 2. Ordnung reproduzieren. Je Pfad mit rekonstruiertem Sample, neuem Schrittindex, aktuellem und vorherigem Zielfehler starten. Die Rückführung wie in `shapeTarget()` begrenzen. Aus dem ersten simulierten Code den Zustand für das zweite Folgesample bilden. Die Vorschau darf den echten Pfad nicht verändern.
2. **1B** · Erst danach die übrigen festen Profile einbeziehen. Die Originalposition der Gewichte, zweite Verzögerung und FFT-Maske einschließlich des vorherigen Rohfehlers übernehmen. Hauptsuche, tiefe Suche, Nachsuche und Kontrollwiedergabe müssen dieselbe Vorzeichen- und Sättigungslogik verwenden.
3. **1C** · Für 3 Bit die bisherigen drei Nachbarcodes gegen Nachbarn plus beide äußersten Stufen vergleichen. Für 2 Bit alle vier Stufen behalten. Vier Folgeschritte nur bei auffälligen Einsätzen separat prüfen. Bei 4–6 Bit erst in einem eigenen Versuch die bisherige Näherung um rückgekoppelte Ziele erweitern.
4. **Prüfung** · Kurze 2- und 3-Bit-Folgen über alle 16 beziehungsweise 64 Codepaare vollständig durchrechnen. Für jeden besuchten Pfad stimmen Ziel, Index, PCM, Restfehler und lokale Kosten mit einer unabhängigen Rechnung überein. Abweichungen zwischen eingeschränkter und vollständiger Kandidatenauswahl getrennt messen. Die Prognose beeinflusst die Rangfolge, sie darf beim Fortschreiben des Pfads keine Kosten doppelt zählen.

Ein längerer Block ist vorerst nachrangig. Bei [V26](Quality_V26.md) brachten 4.096 statt 256 Frames im 2-Bit-Versuch nur 0,020 dB SNR-Gewinn und einen leicht höheren gewichteten Fehler.

### Schritt 2 – Festes und signalabhängiges Noise Shaping

**Ansatz.** Die [DAFx-Arbeit zu ADPCM mit Fehlerrückführung](https://dafx.de/paper-archive/2008/papers/dafx08_40.pdf) kombiniert einen statischen und einen adaptiven Anteil. Für ADPX ist die folgende vereinfachte Variante ein eigener Versuch. Sie nutzt ausschließlich Informationen, die der Encoder bereits besitzt.

1. **2A** · Festes Feedback 2. Ordnung mit den V28-Werten `0,55` und `−0,12` starten. Je Bitbreite zuerst die gemeinsame Stärke variieren, danach den zweiten Koeffizienten. Für 2 und 3 Bit die interne Klanggewichtung separat messen. Zwei vollständige Fehlerfilter übereinander würden die Kosten schwer interpretierbar machen.
2. **2B** · Aus der vorhandenen Tiefen-/Höhenanalyse ein zweites Paar von Koeffizienten ableiten. Zunächst den dynamischen ersten Koeffizienten und null als zweiten nutzen. Pro Kanal die festen und dynamischen Paare mit Anteilen von 0, 25, 50, 75 und 100 % mischen. Die günstigsten zwei Varianten je Bitbreite weiterprüfen. Bei Hybridformaten die Koeffizienten nach der tatsächlichen Bitbreite von Mitte und Seite wählen.
3. **2C** · Änderungen der Gewichte zwischen Analysefenstern glätten. Bei Stille und plötzlichen Pegelsprüngen die Rückführung versuchsweise absenken und kontrolliert wieder anheben. Die bestehenden Grenzen für Rückführung und PCM erhalten. Als erste konservative Begrenzung die Summe der Beträge beider Koeffizienten auf 0,90 deckeln.
4. **Prüfung** · Stille, ausklingende Töne, einzelne Impulse, abrupte Wechsel und hohe Pegel prüfen. Auf dauerhafte periodische Fehler, Vorgeräusche, Schwingen und neue Clip-Ereignisse achten. Ein Filter mit verbessertem Mittelwert und auffällig schlechterem schlechtesten Prozent bleibt im Versuch.

Die unabhängige [gewichtete RMS-Messung](weighted24.cjs) bleibt außerhalb der laufenden Pfadsuche. Den zweiten Titel zur Gegenprobe verwenden und danach die Rollen der Titel vertauschen. Keine nach Dateinamen oder Titelposition gewählten Filter.

### Schritt 3 – Nachvollziehbare Shaping-Automatik

V28 prüft „Aus“, „Dynamisch“, „FFT“ und „16 Bänder“. Die beiden festen Feedback-Profile fehlen. Bei den zwölf vollständigen 4- und 5-Bit-Vergleichen liegt Feedback 2. Ordnung jeweils mehr als 1 dB unter dem SNR der neutralen Referenz. Die bisherige Grenze würde daher auch nach Aufnahme des Profils alle zwölf Fälle verwerfen. Grundlage sind [V27 ohne separates Shaping](all-modes-v27-final.csv) und [V28 mit Feedback 2. Ordnung](all-modes-v28-feedback2.csv).

- **3A · Kandidaten** – Zuerst beide Feedback-Profile mit unveränderter Auswahlregel ergänzen. Das kombinierte Profil aus Schritt 2 nur bei bestandenem Vergleich aufnehmen. Die bisherige Automatik bleibt als Referenz. Bei direkter Profilwahl findet keine automatische Ersetzung statt.
- **3B · Schutzgrenzen** – Die 1-dB-Grenze als Kontrolle gegen 1,25 und 1,5 dB testen. Zunächst nur bei 4 und 5 Bit mehr Spielraum zulassen, wenn sich der Modellwert verbessert. Die bisherigen Grenzen für Clipping, Spitzenfehler, segmentalen SNR, schlechtestes Prozent, Vorgeräusch und gegebenenfalls Post-Fehler beibehalten. Auch die SNR-Strafe im Ranking separat untersuchen. Kandidatenliste, Grenze und Ranking in getrennten Messschritten ändern.
- **3C · Auswahl** – Standardautomatik darf das interne Klangprofil wählen. Für den Wunsch nach durchgehend aktivem Shaping eine eigene Option „Automatik mit Shaping“ testen. Dabei dient ein festes aktives Profil als Rückfall, zunächst Feedback 2. Ordnung. Falls kein aktives Profil die neutralen Vergleichsgrenzen einhält, den Zielkonflikt im Bericht zeigen und den Nutzer über das tatsächlich gewählte Profil informieren.
- **3D · Aufwand** – Zuerst alle Kandidaten vollständig kodieren. Danach mit einer Vorauswahl aus repräsentativen Kurzfenstern vergleichen. Die Referenz und die zwei besten aktiven Profile vollständig bewerten. Eine schnellere Auswahl nur übernehmen, wenn ihre Abweichungen zur vollständigen Auswahl und ihre Gesamtlaufzeit bekannt sind.
- **Prüfung** – Pro Stereoaufteilung getrennt bewerten. Erst anschließend gleich große Stereoformate vergleichen. JSON enthält alle Kandidaten, Einzelwerte, Ablehnungsgründe, Gewinner und Rechenzeit einschließlich verworfener Kandidaten. Bei Gleichstand deterministisch entscheiden. Der gewählte Stream muss zur festen Einzelkodierung desselben Gewinners bytegleich sein.

### Schritt 4 – Gezielte Nachsuche mit alternativen Anschlüssen

[Opus SILK](https://github.com/xiph/opus/blob/main/silk/NSQ_del_dec.c) führt mehrere Zustände bis zur verzögerten Entscheidung. Die Übertragung auf ADPX soll die Chance erhöhen, eine Verbesserung an den unveränderten Rest des Streams anzuschließen.

Bei Feedback 2. Ordnung prüfte V28 für 2 Bit 3.190 Kanalabschnitte. Nur 131 erreichten die Zustandsprüfung, davon wurden 78 übernommen. Bei 3 Bit waren es 400 und 269 von ebenfalls 3.190. Der größte Verlust entsteht also bereits vor der Zustandsprüfung. Die exakte Anschlussregel bleibt erhalten.

1. **4A** · Bei gleichem Budget von 6 % und 16 Pfaden zuerst die besten zwei, dann vier unterschiedliche Anschlussstellen pro Abschnitt aufbewahren. Wenn der größte PCM-Gewinn am Filterzustand scheitert, den nächsten Kandidaten prüfen. Erst danach mehrere alternative Endpfade der Trellis-Suche zurückverfolgen.
2. **4B** · Für abgelehnte oder besonders auffällige Abschnitte einen Vor- und Nachlauf von zunächst 32, dann 64 Frames testen. Vom letzten bekannten Zustand aus bis zum Fensterstart exakt nachspielen. Originalgewichte und ursprüngliche Zeitposition nutzen. Überlappende Bearbeitungen zusammenfassen oder nach jeder Übernahme die betroffenen Zustände und Bewertungen neu berechnen. Bei M/S den bereits aktualisierten Partnerkanal berücksichtigen.
3. **4C** · Kandidaten zunächst lokal prüfen. Am nächsten unveränderten Block müssen PCM, Schrittindex und sämtliche weiterverwendeten Fehlerwerte exakt passen. Die vollständige Wiedergabe einschließlich der Anschlusscodes und des unveränderten Auslaufs kontrollieren. Am Dateiende entfällt nur der Anschluss an einen Nachfolger.
4. **4D** · Die endgültige Variante gegen die erste vollständige Kodierung desselben Profils prüfen. Scheitert eine ganze Gruppe von Änderungen, versuchsweise nur die lokal sichersten Änderungen erneut zusammen bewerten. Höchstens einen zusätzlichen Gesamtdurchlauf zulassen und dessen Zeit ausweisen.

Die V28-Regeln für die endgültige Nachsuche bleiben erhalten. Modellwert strikt besser, SNR mindestens gleich, keine Erhöhung von Spitzenfehler und Clips. Das schlechteste Prozent darf höchstens 0,05 dB, das Vorgeräusch bei erkannten Einsätzen höchstens 0,1 dB steigen. Bei Ablehnung bleibt der schnelle Stream bytegleich erhalten. Diese Prüfung innerhalb eines Profils ist von der Auswahl zwischen Profilen in Schritt 3 getrennt.

### Schritt 5 – Verdeckter Hörvergleich im Browser

Das vorhandene A/B und ABX um einen Mehrfachvergleich nach dem Vorbild von [webMUSHRA](https://www.audiolabs-erlangen.de/resources/webMUSHRA) und [ITU-R BS.1534](https://www.itu.int/rec/R-REC-BS.1534/en) ergänzen. Es handelt sich um einen internen Hörtest. Für eine normgerechte Studie wären weitere Vorgaben zu erfüllen.

- Je Szene dieselbe Zeitspanne, Kanalzahl und Bitrate für die Codec-Kandidaten verwenden. Die MP3-Dekodierung als offene und versteckte Referenz aufnehmen. Einen bewusst eingeschränkten Vergleich, etwa eine tiefpassgefilterte Fassung, als Anker ergänzen.
- Zusätzlich V28, V29 schnell und V29 mit Nachsuche verdeckt und zufällig anordnen. Gleiche Wiedergabeverstärkung, synchroner Wechsel, Loop und ein gemeinsamer Lautstärkeregler. Namen und Messwerte bis zur Bewertung ausblenden.
- Besonders Vorgeräusche, leise Ausklänge, Zischlaute, Becken, Stimmen und räumliche Stabilität bewerten. Pro Fassung eine Qualitätsskala von 0 bis 100 sowie Kommentare und Wiederholungen anbieten. Reihenfolge und Auflösung im lokalen JSON sichern.
- ABX misst Unterscheidbarkeit, die Mehrfachbewertung erfasst die Präferenz. Automatisierte Klicktests belegen nur die Funktion. Ohne menschliche Bewertungen bleibt die wahrgenommene Qualität offen.

## 4. Messplan für jede Änderung

Die folgenden Messungen gehören zu jeder einzeln bewerteten Änderung des Encoders. Bei reinen Test- oder UI-Änderungen die unveränderte Audioausgabe gegenprüfen. Die V28-Dateien und ihre Messprotokolle bleiben erhalten.

| Stufe | Umfang | Nachweis |
| --- | --- | --- |
| Kurzvergleich | Beide MP3s, je 8.192 Frames ab Frame 0, 449.621 und 899.242, alle 18 Formate | 108 gepaarte Vergleiche je untersuchter Einstellung, unveränderte Modi als Kontrollen |
| Grenzfälle | Stille, minimale Pegel, Impuls, Sweep, gegenphasiges und identisches Stereo, ein stummer Kanal, Sättigung, letzter Teilblock | Unabhängige Dekodierung, deterministische Wiederholung, korrekte Anschlusszustände |
| Vollvergleich | Beide vollständigen Titel in allen 18 Formaten je übernommener Änderung und betroffener Einstellung | 36 Paare je Einstellung, Ende-zu-Ende-Werte und schlechteste Zeitstellen |
| Profil- und Browserprüfung | Alle fünf bisherigen festen Shaping-Profile, „Aus“, Automatik, neue Profile, Stereo-Automatik und feste Modi | Bisherige 252 Profilfälle als Mindestvergleich, neue Optionen zusätzlich, Download und JSON prüfen |
| Abschluss | V28 und V29 mit gleichen Einstellungen sowie jeweils beste Konfiguration, schnelle Ausgabe gegen endgültige Ausgabe | Qualitätsbericht nach Titel, Format und Profil, dokumentierte Rückfälle und offene Hörtests |

**Vergleichspartner.** Jede Änderung gegen die vorherige akzeptierte Variante und V28 mit gleichen Einstellungen messen. Bei neuen Profilen die nächstliegende feste Referenz angeben. Zusätzlich pro Format die stärkste bisherige Klangvariante ausweisen. Die Nachsuche immer gegen den eigenen ersten Durchlauf prüfen. Vergleiche mit geänderter Bitrate getrennt halten.

**Laufzeit.** Lokale JS-Messung mit aufgewärmten Workern, identischem PCM und wechselnder Reihenfolge. Je Kurzfall vier serielle Messungen pro Variante, Median der beiden mittleren Werte. Den allerersten Fall viermal aufwärmen, danach je Fall mindestens einmal. Zeit für Import und unabhängige Verifikation separat halten. Analyse, erster Durchlauf, Nachsuche, Auswahl und Gesamtzeit einschließlich aller Kandidaten sowie Echtzeitfaktor protokollieren. Parallele Volltests dienen der Qualitätsprüfung. Auffällige Laufzeitunterschiede seriell wiederholen.

**Qualität.** SNR, segmentalen SNR, Tiefpass-SNR, gewichteten RMS-Fehler, 32-Band-Modellwert, Rausch-Maskierungs-Verhältnis, schlechtestes Prozent, Fehler vor und bei Einsätzen, periodische Fehler, Spitzenabweichung, M/S-Clips und Stereoabweichungen erfassen. Bei SNR ist höher besser, bei Fehler und Modellwert niedriger. Deltas als Kandidat minus Referenz angeben. Einzelwerte, Mittelwert, schlechtesten Fall und Zahl der verbesserten Fälle ausgeben. Kein Ergebnis allein aus dem Mittel über alle Bitbreiten ableiten.

**Korrektheit.** Mit [verify-adpx.cjs](verify-adpx.cjs) jeden Stream gegen die Rekonstruktion des Encoders prüfen. Differenz null für jedes Sample, erwartete Länge, Header und Füllbits. Mit ausgeschalteter Änderung muss das Referenzverhalten reproduzierbar bleiben. Testlängen unmittelbar vor, auf und nach Paket- und 256-Frame-Grenzen einschließen. Den [Anschlusstest](v28-joins.cjs) um sämtliche neuen Filter, Überlappungen und mehrere Anschlusskandidaten erweitern. Zur Gegenkontrolle den Zustand unabhängig ab Sample null berechnen.

**Protokolle.** Je Versuch eine eigene CSV und eine JSON-Datei unter `tests/` mit Versions- und Versuchskennung vorsehen, etwa `v29-1a-feedback2.csv`. Pro Zeile Quelle, Start, Länge, Format, Profil, Einstellungen, Laufzeit, Qualitätswerte, Vergleichspartner, Prüfstatus und Annahmegrund speichern. Bei der Nachsuche Abschnitte und einzelne Kandidaten getrennt zählen. Auch abgelehnte Varianten samt Gründen dokumentieren. Keine MP3s, PCM-Ausschnitte oder personenbezogenen Hörtestdaten veröffentlichen.

## 5. Entscheidung und Abschluss

Die folgenden Zielwerte sind vorläufige Kriterien für die Auswahl der Versuche. Sie sollen kleine Messschwankungen von praktisch interessanten Änderungen trennen. Sie sind keine Hörbarkeitsschwellen.

| Prüfung | Vorschlag für die Entscheidung |
| --- | --- |
| Kompatibilität | Jede Abweichung zwischen separatem Decoder und Encoder-Rekonstruktion, ein fehlerhafter Anschluss oder ein falsches Dateiformat stoppt die Übernahme. |
| Klanggewinn je Format | Als erstes Ziel mindestens 0,10 dB weniger gewichteter Fehler bei gleich gutem oder besserem Modellwert auf den Volltiteln im Mittel. Beide Titel einzeln auf Rückschritte prüfen. Bei widersprüchlichen Kennzahlen nur als Vergleichsoption weiterführen und hören. |
| Schnelligkeit | Für denselben festen Modus höchstens 10 % zusätzliche mittlere Laufzeit gegenüber V28 adaptiv anstreben. Teurere Varianten getrennt als Qualitätsoption bewerten. Die Automatik mit der bisherigen Automatik vergleichen. |
| Zusatznutzen der Nachsuche | Bei höherem Zeitbedarf muss sich der Gewinn gegenüber dem eigenen ersten Durchlauf oder an den markierten Problemstellen verbessern. Die reine Zahl der übernommenen Blöcke reicht nicht. |
| Bedienung | Profilwahl, aktives Shaping, Rückfall, tatsächliches Stereoformat und Rechenzeit müssen in Oberfläche und Export übereinstimmen. Bei Abbruch oder Dateiwahl darf kein alter Worker ein neues Ergebnis überschreiben. |

**Schritt 6 – Abschlussliste**

- [ ] Einzelne Änderungen nacheinander abschalten und die Messwerte wiederholen. So werden Wechselwirkungen zwischen Prognose, Filter und Nachsuche erkennbar.
- [ ] Die vollständige Testmatrix ausführen. Für jedes Format die gewählte Variante, Laufzeit, Qualitätsdifferenz und verbleibende Schwäche nennen.
- [ ] Die Browserfassung `Encoder_V29.html`, reproduzierbare JS-Tests, CSVs und `tests/Quality_V29.md` bereitstellen. Den Stand des menschlichen Hörvergleichs ausdrücklich ausweisen.
- [ ] Nur freigegebene Projektdateien committen und nach `origin/main` übertragen. Lokale Musikdateien und fremde Änderungen auslassen.

### Vorhandene Befehle zur Prüfung der V28-Basis

Aus `Projects/ADPCM_Decoder` ausführen. Die erste Zeile prüft die gespeicherten Tabellen mit Node.js. Die Browserprüfung benötigt Playwright und Chrome.

~~~powershell
node tests/v28-results.cjs
node tests/v27-check.cjs 28
node tests/v28-joins.cjs
$env:ADPX_VERSION="28"
node tests/v24-ui.cjs
~~~

Die neuen V29-Tests entstehen in Schritt 0. Als Vorlagen dienen [Profilvergleich](v28-profiles.cjs), [Volltests](v24-full.cjs), [Zeitvergleich](v27-timing.cjs) und [Auswertung](v28-results.cjs). Die bestehenden Skripte haben versionsabhängige Prüfungen und werden erst nach Erweiterung für V29 verwendet.
