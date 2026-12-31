# ADPX Studio V30b · Nachsuche an Fehlerstellen

[Versuchsversion öffnen](../experiments/Encoder_V30b.html) · [Erster V30-Versuch](Quality_V30.md) · [V29](Quality_V29.md) · [Masterplan](Masterplan_V29_V40.md#v30) · [Alle 180 Einzelvergleiche](v30-window-deltas.csv)

**Fortsetzung** · Die [geprüfte V30-Fassung](Quality_V30_Final.md) erweitert die adaptive Suche für 2 und 3 Bit. Dieser Bericht hält die Ergebnisse der Fenstersuche als Vergleich fest.

## Was die Messungen zeigen

Bei Feedback 2. Ordnung übernimmt die adaptive Fenstersuche über beide Titel und alle 18 Formate **3.389 Korrekturen**. Die bisherige Suche mit vier Anschlüssen kommt auf 1.662. Der gewichtete Fehler sinkt im Mittel um **0,0069 dB**. 27 Kodierungen schneiden bei dieser Messgröße besser ab, sieben schlechter und zwei bleiben innerhalb der Rundung gleich. Die einzelnen Korrekturen haben im Mittel nur einen kleinen Effekt.

**Für diese zwei Titel ist der feste Rücksprung um 16 Samples die erste Wahl zum Ausprobieren.** Er reduziert den gewichteten Fehler im Mittel um 0,0118 dB gegenüber den bisherigen Blöcken. 30 von 36 Dateien verbessern sich, drei verschlechtern sich und drei bleiben innerhalb der Rundung gleich. Bei 2 Bit beträgt die Abnahme des gewichteten Fehlers 0,0009 dB und bei 3 Bit 0,0142 dB. Im seriellen Kurztest kostet diese Einstellung im Mittel 5,54 % zusätzliche Zeit, der adaptive Rücksprung 10,87 %. Die Unterschiede sind zu klein, um daraus einen Hörgewinn abzuleiten.

V29 bleibt als geprüfte Referenz erhalten. In V30b ist die Fenstersuche beim Öffnen deaktiviert. Es liegt kein Hörurteil vor. Die Vergleichsgruppe besteht weiterhin aus den beiden lokalen MP3s „Kakao bei Lotte“ und „Satt und stolz“.

## Bedienung

1. **Schnell + gezielt · adaptiv** wählen und **Gezielte Nachsuche** aktiv lassen.
2. Für den Hauptvergleich **Feedback 2. Ordnung** und **Shaping in der Vorausschau** einschalten. Die Stereo-Automatik war bei den Messungen ausgeschaltet.
3. **Anschlüsse je Abschnitt** auf **4** stellen. Bei **Nachsuche um Fehlerstellen** **16 Samples zurück** wählen. **Adaptiv** ermittelt die Länge je Problemstelle. **Aus** nutzt die festen 256er-Blöcke.
4. Der Ergebnistext zeigt die zusätzlichen Versuche. **Messprotokoll als JSON** speichert unter anderem die gewählte Variante, die Häufigkeit jeder Rücksprunglänge, Verlängerungen, Überlappungen und verworfene Änderungen.

## E13 · Wie die neue Suche arbeitet

Die Rangfolge der auffälligsten 6 % der 256er-Blöcke bleibt fest. Vor jedem Versuch wird innerhalb des markierten Blocks die aktuelle größte Fehlerstelle neu ermittelt. Ein M/S-Überlauf erhöht die Priorität. Die Suche arbeitet mit dem zuletzt rekonstruierten Gegenkanal.

| Bits des bearbeiteten Kanals | Fehler am Ziel in PCM-Einheiten | Samples zurück |
| --- | --- | ---: |
| 2 oder 3 | ab 4.096 | 256 |
| 2 oder 3 | 1.024 bis unter 4.096 | 128 |
| 2 oder 3 | unter 1.024 | 64 |
| 4 bis 6 | ab 1.024 | 64 |
| 4 bis 6 | 256 bis unter 1.024 | 32 |
| 4 bis 6 | unter 256 | 16 |

Die Schwellen sind Versuchsparameter. Bei M/S zählt zur absoluten Abweichung das Vierfache einer Überschreitung der konservativen Aussteuerungsgrenze. Am Dateianfang wird die Länge gekürzt. In der Statistik steht die angeforderte Länge.

Der Encoder rekonstruiert den Zustand am beliebigen Startpunkt aus der zuletzt gültigen 256er-Grenze. Das erste Fenster reicht bis einschließlich 64 Samples nach der Fehlerstelle. Bis zu vier Endpfade liefern direkte Anschlüsse oder Brücken aus einem oder zwei Codes. Gleiche resultierende Codefolgen zählen nur einmal. Die Suche bewertet die Summe der quadratischen Fehler auf den tatsächlichen Ausgabekanälen. Scheitert der Versuch, folgt höchstens ein zweiter mit 128 weiteren Samples. An den Dateigrenzen endet die Suche früher.

Ein Anschluss muss über die markierte Stelle hinausreichen. Nach dem Wechsel zum bisherigen Codepfad wird der unveränderte Rest bis zur nächsten Prüfgrenze nach mindestens drei weiteren Samples nachgespielt. PCM, Index und die weiterverwendete Fehlerhistorie müssen dort exakt übereinstimmen. Bei aktivem Filter dürfen die Kosten auch einschließlich des Nachlaufs nicht steigen. Am Dateiende entfällt nur der Zustandsvergleich. Der Encoder bildet nach jeder Übernahme die betroffenen Zwischenzustände neu, damit spätere überlappende Fenster vom aktuellen Signal ausgehen.

Die Entscheidung über den gesamten Stream bleibt separat. Gegenüber dem schnellen Durchlauf desselben Profils muss der interne Modellwert sinken. SNR, Spitzenfehler und Clipping dürfen sich nicht verschlechtern. Das schlechteste Prozent darf um höchstens 0,05 dB steigen, das Vorgeräusch um höchstens 0,1 dB. Bei einer Ablehnung bleibt der schnelle Durchlauf erhalten. Diese Prüfung vergleicht mit dem ersten Durchlauf. Beim Vergleich zweier verschiedener Nachsuchen kann deshalb auch ein einzelner Messwert schlechter ausfallen.

## Änderungsprotokoll und Messdaten

### 04 · Rücksprunglängen

[864 Kurztests](v30-04-windows.csv) mit [Konfiguration und Prüfsummen](v30-04-windows.json). Je Variante 108 Fälle. Ohne Fenstersuche sind alle 108 Dateien bytegleich zum ersten V30-Versuch mit vier Anschlüssen. Deltas sind Variante minus Referenz. Für SNR ist ein positiver Wert günstig, für gewichteten Fehler und Modellwert ein negativer.

| Samples zurück | Vorschläge | Übernommen | Δ SNR in dB | Δ Fehler in dB | Δ Modell | Fehler kleiner | Fehler größer |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| aus | 74 | 55 | 0,00000 | 0,00000 | 0,00000 | 0 | 0 |
| 16 | 122 | 84 | 0,01623 | −0,01055 | −0,00520 | 34 | 28 |
| 32 | 112 | 62 | 0,00579 | 0,00216 | −0,00296 | 37 | 20 |
| 64 | 105 | 64 | 0,00408 | −0,00541 | −0,00409 | 39 | 16 |
| 128 | 101 | 71 | 0,00044 | −0,00137 | −0,00092 | 35 | 22 |
| 256 | 119 | 80 | 0,00833 | −0,00826 | −0,00600 | 40 | 19 |
| adaptiv | 112 | 69 | 0,00667 | −0,00128 | −0,00214 | 36 | 22 |

### 05 · Endpfade und Verlängerung

[432 Kurztests](v30-05-endings.csv) mit [Konfiguration](v30-05-endings.json). Jeweils dieselbe adaptive Rücksprunglänge. Die vierte Variante reproduziert alle 108 Ergebnisse aus Versuch 04.

| Endpfade | Verlängerung | Andere Endpfade genutzt | Durch Verlängerung | Vorschläge | Übernommen | Fehler in dBFS | Modell |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| 1 | nein | 0 | 0 | 29 | 20 | −42,4749 | 2,2930 |
| 4 | nein | 24 | 0 | 47 | 30 | −42,4750 | 2,2924 |
| 1 | ja | 0 | 60 | 88 | 63 | −42,4840 | 2,2918 |
| 4 | ja | 54 | 67 | 112 | 69 | −42,4846 | 2,2911 |

Die zusätzliche Länge hilft hier häufiger als die alleinige Verbreiterung auf vier Endpfade. Beide Maßnahmen können an derselben Stelle wirken. Die Zahlen für weitere Endpfade und Verlängerungen werden deshalb nicht addiert.

### 06 · Beide Titel vollständig

Je 36 Kodierungen bei 44,1 kHz mit 1.357.056 Frames pro Titel. Alle Dateien wurden mit dem [unabhängigen Decoder](verify-adpx.cjs) geprüft. Es gelten identische Eingabe- und Dateigrößen. Als Referenzen dienen für Feedback 2 die [vier Anschlüsse aus V30](v30-01-4-full.csv), für Feedback 3 der [zusätzliche Kontrolllauf](v30-06-base3-full.csv) und für das interne Klangprofil der [V29-Stand ohne separates Shaping](v29-04-0-full.csv). Der schnelle Durchlauf stimmt in SNR und Modellwert je Paar überein.

| Profil und Fenster | Übernommen | Δ SNR in dB | Δ Fehler in dB | Δ Modell | Fehler kleiner | Fehler größer |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| [Feedback 2, adaptiv](v30-06-2-full.csv) | 3389 | 0,00759 | −0,00694 | −0,00185 | 27 | 7 |
| [Feedback 2, 16 Samples](v30-06-16-full.csv) | 3633 | 0,01009 | −0,01176 | −0,00336 | 30 | 3 |
| [Feedback 3, adaptiv](v30-06-3-full.csv) | 3207 | 0,00918 | −0,00801 | −0,00229 | 25 | 8 |
| [Intern, adaptiv](v30-06-0-full.csv) | 2946 | 0,00815 | −0,00508 | −0,00065 | 16 | 12 |

**Aufteilung mit Feedback 2 und adaptivem Rücksprung** · Von 19.778 markierten Abschnitten liefern 14.413 keinen geeigneten Anschluss. Darin enthalten sind 979 Fälle ohne positiven Fehlergewinn im durchsuchten Pfad. Bei weiteren 1.174 Abschnitten scheitern alle geprüften Vorschläge an der Filterprüfung. 4.191 Vorschläge passieren die lokale Kontrolle, davon 2.518 erst nach Verlängerung. Durch die anschließende Prüfung der ganzen Datei entfallen 802 Vorschläge. Es bleiben 3.389 übernommene Abschnitte. 123 lokale Änderungen überlappen frühere Bearbeitungen.

Die Filterprüfung bewertet 6.534 einzelne Anschlussvorschläge. Davon scheitern 315 an der Zustandsprüfung und 2.028 an höheren Filterkosten. Pro Fenster können mehrere Versuche scheitern. Die gewählten Rücksprünge verteilen sich auf 1.030 × 16, 6.515 × 32, 6.823 × 64, 4.207 × 128 und 1.203 × 256 Samples.

| Feedback 2, Bit | Δ SNR adaptiv in dB | Δ Fehler adaptiv in dB | Δ Modell adaptiv | Δ Fehler 16 Samples in dB |
| --- | ---: | ---: | ---: | ---: |
| 2 | 0,00078 | −0,00053 | −0,00021 | −0,00090 |
| 3 | 0,00247 | −0,00790 | −0,00539 | −0,01416 |
| 4 | 0,00610 | −0,00129 | −0,00019 | −0,00212 |
| 5 | 0,01380 | −0,00760 | −0,00080 | −0,00888 |
| 6 | 0,01774 | −0,01505 | −0,00085 | −0,02965 |
| 3/2 | 0,00036 | −0,00274 | −0,00430 | −0,01141 |
| 4/2 | 0,00334 | −0,00149 | −0,00105 | −0,00311 |
| 5/3 | 0,01033 | −0,02361 | −0,00560 | −0,03000 |
| alle | 0,00759 | −0,00694 | −0,00185 | −0,01176 |

Die größte Verbesserung der adaptiven Fenstersuche mit Feedback 2 liegt bei „Satt und stolz · 6LR“ mit −0,04185 dB. Die größte Verschlechterung liegt bei „Kakao bei Lotte · 6Mono“ mit +0,02684 dB.

Mit **16 Samples** verbessert sich der gewichtete Fehler in allen sechs 3-Bit-Tests. Die drei Verschlechterungen betreffen „Satt und stolz“ mit 2 Bit M/S (+0,000063 dB), 5 Bit Mono (+0,002173 dB) und 6 Bit M/S (+0,016920 dB). Gegenüber der bisherigen Blocksuche steigt der Spitzenfehler in zwei Dateien. Bei „Kakao bei Lotte“ mit 2 Bit L/R steigt er von 10.471 auf 11.479 PCM-Einheiten, bei „Satt und stolz“ mit 6 Bit M/S von 1.862 auf 2.203. Die Zahl der Clips erhöht sich in keinem der 36 Fälle.

### 07 · Zeitvergleich

[324 Messzeilen](v30-07-timing.csv) mit [Laufumgebung](v30-07-timing.json). Die drei Varianten liefen seriell. Die erste Gruppe je Titel wurde viermal aufgewärmt, jeder weitere Fall einmal. Pro Variante und Fall folgten vier Messungen in wechselnder Reihenfolge. Die Tabelle verwendet die Mittelwerte der Mediane. Alle Ergebnisse sind bytegleich zu den entsprechenden Varianten aus Versuch 04.

| Bit | Feste Blöcke in ms | Adaptiv in ms | 16 Samples in ms | Adaptiv relativ | 16 Samples relativ |
| --- | ---: | ---: | ---: | ---: | ---: |
| 2 | 53,64 | 63,29 | 55,18 | 1,180× | 1,029× |
| 3 | 68,62 | 79,16 | 72,32 | 1,154× | 1,054× |
| 4 | 37,64 | 41,71 | 41,38 | 1,108× | 1,099× |
| 5 | 46,65 | 50,10 | 50,69 | 1,074× | 1,087× |
| 6 | 70,91 | 73,70 | 74,44 | 1,039× | 1,050× |
| 3/2 | 71,83 | 82,49 | 77,04 | 1,148× | 1,073× |
| 4/2 | 55,54 | 62,46 | 58,60 | 1,125× | 1,055× |
| 5/3 | 72,18 | 75,31 | 71,50 | 1,043× | 0,991× |
| alle | 57,33 | 63,56 | 60,51 | 1,109× | 1,055× |

Gemessen wird die lokale JavaScript-Ausführung einschließlich Analyse und Nachsuche. Chrome dekodiert das MP3 vorher. Die Importdauer steht in der JSON-Datei, die unabhängige Prüfung separat in der CSV. Die übrigen Kurztests sind Orientierungswerte aus einem Durchlauf nach dem Aufwärmen. Zeiten aus parallelen Volltests können durch die übrige Rechnerlast schwanken. RSS bezieht sich auf den Prozess mit allen Arbeitsthreads.

### 08 und 09 · Längere Vorausschau für 2 und 3 Bit

Der [E11-Versuch](v30-horizon.cjs) ergänzt eine Arbeitskopie des Workers nur für die Nachsuche mit Feedback 2. Ordnung. Vor der Fehlerstelle werden in Abständen von 2, 4, 6, 8, 12, 16 und 32 Samples zusätzliche Pfade geprüft, sofern genügend Pfadplätze und Samples vorhanden sind. Die Hilfsrechnung betrachtet bis zu vier Fortsetzungen gleichzeitig. Sie unterscheidet Zustände anhand von PCM, Index und beiden Zielfehlern.

Die Kosten der Hilfsrechnung bestehen aus nichtnegativen quadrierten Zielfehlern. Eine vollständig berechnete einfache Fortsetzung gibt eine obere Grenze. Eine bereits teurere Teilfolge kann diese Lösung nicht verbessern. Die Begrenzung auf vier Pfade ist eine zusätzliche Näherung. Die tatsächlichen Kosten der Hauptsuche werden durch den Prognosewert nicht ersetzt.

[966 synthetische Fälle](v30-horizon.csv) · Bei 345 kurzen Folgen wurde die Suche mit Kostengrenze und unbegrenzter Pfadzahl gegen vollständiges Aufzählen geprüft. Alle Minima stimmen innerhalb der Gleitkommatoleranz überein. Mit vier Pfaden werden 293 dieser 345 Minima erreicht. Für die längeren Folgen wurde nur geprüft, dass das Resultat endlich, nichtnegativ und höchstens so teuer wie die einfache Fortsetzung ist.

[216 Kurztests](v30-08-horizon.csv) · Auf den 108 Vergleichspaaren ändern sich 26 Dateien. Bei 3 Bit sinkt der gewichtete Fehler im Mittel um 0,0140 dB. Bei 5/3 steigt er um 0,0050 dB. Alle 54 symmetrischen 4- bis 6-Bit-Ergebnisse bleiben bytegleich.

[36 vollständige Kodierungen](v30-09-horizon-full.csv) im Vergleich mit V30b, Feedback 2 und adaptivem Rücksprung. Die 18 symmetrischen 4- bis 6-Bit-Dateien sind bytegleich.

| Bit | Δ SNR in dB | Δ Fehler in dB | Δ Modell | Fehler kleiner | Fehler größer |
| --- | ---: | ---: | ---: | ---: | ---: |
| 2 | −0,00018 | 0,00022 | −0,00013 | 2 | 2 |
| 3 | 0,00292 | −0,00712 | −0,00474 | 4 | 2 |
| 3/2 | 0,00431 | −0,00938 | −0,00585 | 2 | 0 |
| 4/2 | −0,00199 | 0,00123 | −0,00029 | 0 | 2 |
| 5/3 | −0,00833 | 0,01886 | 0,00447 | 0 | 2 |
| alle | 0,00012 | −0,00055 | −0,00090 | 8 | 8 |

Bei acht Volltests ist der gewichtete Fehler kleiner, bei acht größer und 20 Dateien sind bytegleich. Die mittlere Änderung von −0,00055 dB rechtfertigt keine zusätzliche Browseroption. Die längere Vorausschau bleibt im Testskript. In E11 steht vor allem die Auswahl der sinnvollen Tiefe nach Schwierigkeit noch aus.

## Korrektheit und Grenzen

- [Wiederholung ab Sample null](v30-replay.cjs) · [33 Belastungstests](v30-replay.csv) mit elf Profilen und M/S. Der Test rekonstruiert vor und nach jedem einzelnen Eingriff beide Grenzen, alle gespeicherten Zustände, die Kosten und den Stereo-Fehler. 234 Änderungen, davon 198 mit innerer Prüfgrenze und 36 mit Prüfung bis zum Dateiende. 28 Fenster überlappen, 249 innere Grenzzustände ändern sich. Alle Prüfungen bestehen.
- [Grenzfälle](v29-safety.cjs) · 786 unabhängige Dekodierungen mit der Versuchsfassung, dazu Ablehnung ungültiger Fensterparameter. Die Tests umfassen Stille, Impulse, Sättigung, Paketenden, wiederholte Ausführung, unterschiedliche Abtastraten und M/S.
- [Browser](v24-ui.cjs) · Fenstersuche, Profilwechsel, kombinierte Automatiken, Abbruch, Vergleich und JSON. Das [Browserprotokoll](v30-window-ui.json) enthält die Messwerte für das synthetische Signal. Der Browser prüft keine Hörpräferenz.

## Reproduktion

Aus dem Verzeichnis `Projects/ADPCM_Decoder` prüft `node tests/v30-window-results.cjs` die gespeicherten Werte, den Worker und die Quervergleiche ohne erneute Kodierung. Neue Messungen erfordern Playwright, Chrome und die beiden lokalen MP3s. Die Befehle überschreiben die jeweiligen Messprotokolle.

```powershell
node tests/v30-replay.cjs
node tests/v29-safety.cjs 30b
node tests/v30-horizon.cjs
$env:ADPX_VERSION="30b"
node tests/v24-ui.cjs
foreach ($stage in @("04-windows","05-endings","08-horizon")) {
    node tests/v30-windows.cjs $stage
    if ($LASTEXITCODE) { throw "Fehler in $stage" }
}
$env:ADPX_JOBS="6"
foreach ($stage in @("06-2-full","06-3-full","06-0-full","06-base3-full","09-horizon-full")) {
    node tests/v30-windows.cjs $stage
    if ($LASTEXITCODE) { throw "Fehler in $stage" }
}
$env:ADPX_JOBS="2"
node tests/v30-windows.cjs 06-16-full
node tests/v30-windows.cjs 07-timing
node tests/v30-window-results.cjs --write
node tests/v30-window-results.cjs
```
