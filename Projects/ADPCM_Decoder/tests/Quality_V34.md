# ADPX Studio V34 · Parallele Kandidaten und WebAssembly

[Encoder öffnen](../Encoder_V34.html) · [Masterplan](Masterplan_V29_V40.md#v34) · [V33-Stereoversuche](Quality_V33.md) · [Vorherige Browserfassung](../Encoder_V32b.html)

## Bedienung

Die HTML-Datei läuft direkt vom Dateisystem. Alle Worker und beide Wasm-Module sind eingebettet. Für den normalen Betrieb werden weder ein Server noch gemeinsam genutzter Speicher oder Downloads benötigt.

- **Rechenworker** steht anfangs auf Automatik. Die Obergrenze ist das Minimum aus vier und der gemeldeten logischen Kernzahl minus eins, mindestens eins. Eine manuelle Grenze von eins bis acht ist möglich. Zusätzlich begrenzen Kandidatenzahl und geschätzter Speicherbedarf die Belegung.
- **Budget** gibt 256 bis 2.048 MiB für die Rechenworker vor. Standard sind 512 MiB. Geschätzt werden 32 MiB plus 128 Byte pro Frame und Kanal je Worker. Aufgerundet auf ganze MiB sind das bei einem Stereotitel mit 1.357.056 Frames 364 MiB pro Worker. In diesem Fall erlaubt der Standard nur einen Worker. Für zwei wären 1.024 MiB sinnvoll, sofern genügend Speicher verfügbar ist. Ein Worker bleibt auch bei kleinerem Budget aktiv. Browser, Verlauf und sonstiger Speicher sind in dieser Schätzung nicht enthalten. Sie ist keine harte Speichergrenze.
- **M/S-Umrechnung** steht anfangs auf JavaScript. WebAssembly und SIMD lassen sich getrennt prüfen. Wenn SIMD nicht geladen werden kann, versucht der Encoder skalares WebAssembly und danach JavaScript. Der Bericht und das JSON zeigen den tatsächlich verfügbaren Rechenweg. Die Umrechnung kommt nur bei M/S-Kandidaten zum Einsatz.
- **Stereo-Automatik und Shaping-Automatik** erzeugen unabhängige Kandidaten. Ein fest gewähltes Format mit festem Profil benötigt nur einen Worker. Die bisherigen Klangoptionen einschließlich Noise Shaping bleiben erhalten.

## Welche Arbeit parallel läuft

Der [Pool](v34-pool.cjs) besteht für die Dauer eines Auftrags. Jeder Worker erhält das PCM einmal per normaler Nachricht. Bei nur einem Worker geht der Eingang per Transfer an den bisherigen seriellen Ablauf. Bei mehreren Workern wird für jede Kombination aus Format und Shaping die gesamte Kodierung samt Analyse und Nachsuche bearbeitet. Jeder Worker kann mehrere Kandidaten übernehmen. Pro Worker wartet höchstens ein fertiges Ergebnis auf die Auswertung.

Die [Erzeugung der Browserfassung](v34-build.cjs) übernimmt die Kontrolllogik aus V32b. Die Auswertung verbraucht Ergebnisse in der ursprünglichen Reihenfolge. Die neutrale Referenz steht damit vor den Shaping-Vergleichen fest. Gleichstände bleiben reproduzierbar. Nur der Gewinner geht zur abschließenden Analyse und gegebenenfalls zu den optionalen Vorverarbeitungsversuchen zurück. Die Prädiktor- und Filterzustände werden nie an einer beliebigen Blockgrenze neu angesetzt.

Ein neues Einlesen, eine geänderte Einstellung oder Abbrechen beendet die Worker des alten Auftrags. Die Oberfläche ignoriert verspätete Nachrichten. Im [Abbruchtest](v34-cancel.cjs) wurde ein Lauf mit vier Workern und 21 Kandidaten abgebrochen, der nächste durch eine andere Datei ersetzt. Nur die letzte Datei mit 513 Frames erschien im Verlauf.

## Laufzeit im Browser

[Messdaten](v34-pool.json) · [Messprogramm](v34-pool-bench.cjs)

Die Messung verwendet die lokale HTML-Datei in Chrome sowie die beiden Titel „Kakao bei Lotte“ und „Satt und stolz“ ab Frame 449.621. Pro Obergrenze gibt es einen Aufwärmlauf und vier gemessene JS-Läufe mit wechselnder Reihenfolge. Der Aufwärmlauf verwendet bei einem Worker JS, bei zwei Wasm und bei vier SIMD. Vorher läuft die serielle Chrome-Referenz. Die Zahlen sind die Mittelwerte der beiden Titelmediane. Die Uhr läuft ab Erstellen des Blob-URLs bis zum Eintreffen der fertigen Ausgabe. Enthalten sind Start, PCM-Kopien, Worker-Transfers, Analyse und Auswahl. MP3-Import, Testdatenaufbereitung und unabhängige Prüfung liegen außerhalb der Uhr. Für jeden Lauf wird ein neuer Pool aufgebaut.

| Versuch | Frames | 1 Worker | Bis 2 | Bis 4 | Zeitersparnis bis 4 |
| --- | ---: | ---: | ---: | ---: | ---: |
| 3 Formate mit Feedback 2 | 8.192 | 1.094,40 ms | 885,32 ms | 768,25 ms | 29,8 % |
| 7 Shaping-Profile in 3/2 M/S | 8.192 | 1.813,40 ms | 1.524,65 ms | 1.342,65 ms | 26,0 % |
| 21 Kombinationen, V31-Auswahl | 4.096 | 1.865,55 ms | 1.747,57 ms | 1.580,57 ms | 15,3 % |
| 3 Formate mit Wavelets und Vorverarbeitung | 8.192 | 1.609,22 ms | 1.350,38 ms | 1.303,55 ms | 19,0 % |

Die Zeile mit drei Formaten verwendet bei einer Grenze von vier tatsächlich drei Worker. Das gilt auch beim Vergleich mit Wavelet-Nachsuche und Vorverarbeitung. Der Test umfasst kurze Ausschnitte. Laufzeitgewinne lassen sich nicht pauschal auf einen vollständigen Titel, einen anderen PC oder ein Einzelprofil übertragen.

## Korrektheit und Qualität

- [432 Ausgaben](v34-screen.csv) aus zwei Titeln, drei Ausschnitten von je 8.192 Frames und allen 18 Formaten. Verglichen wurden V32b und V34 mit JS, Wasm und SIMD. Die ADPX-Prüfsummen, Dateigrößen, Signal-Rausch-Abstände, gewichteten Fehler, Modellwerte und Clipzahlen stimmen überein.
- [36 vollständige Ausgaben](v34-simd-full.csv) mit angeforderter SIMD-Option gegen die [vorhandene Referenz](v32-off-full.csv). Jede Ausgabe ist bytegleich. Die Volltests verwenden ein festes Profil je Modus mit Feedback zweiter Ordnung. Sie messen die Qualität, keine Beschleunigung durch mehrere Kandidaten. Die sechs Node-Threads des Testprogramms verteilen unterschiedliche Testfälle.
- Die [Browserprüfung](v34-ui.json) umfasst Profilwechsel, A/B- und ABX-Bedienung sowie JSON-Export. Der Pooltest prüft außerdem ein knappes Budget, das die Belegung auf einen Worker reduziert. Die [unabhängige Dekodierung](verify-adpx.cjs) prüft Header, Datenlänge, Füllbits und rekonstruierte Samples.
- Chrome und Node.js unterschieden sich bei einem V31-Modellwert um etwa 4 × 10⁻¹⁵. Innerhalb von Chrome werden die Werte pro Kandidat einschließlich SNR und beiden Modellwerten exakt verglichen. Über Laufzeitgrenzen hinweg müssen die ausgewählten Profile, Zulässigkeit, Gründe, Sieger und ADPX-Bytes exakt übereinstimmen. Sämtliche Auswahlentscheidungen bleiben in JavaScript.

## Rechenkerne

Der [JS-Generator](v34-wasm.cjs) erzeugt reproduzierbar die beiden eingebetteten Module. M/S verwendet vorzeichenbehaftete 16-Bit-Eingänge, 32-Bit-Zwischenwerte und arithmetische Rechtsschiebung. Vier unabhängige Samples passen in einen 128-Bit-Vektor. Die Verarbeitung erfolgt in Blöcken bis 4.096 Frames. Nur gültige Ausgabewerte eines unvollständigen Vektors werden übernommen.

[19 Längen](v34-kernels.json) von 1 bis 1.357.056 Frames einschließlich aller Reste modulo vier, minimaler und maximaler Werte sowie der Blockgrenzen stimmen exakt überein. [Tests und Messung](v34-kernels.cjs) prüfen auch den Rückfall bei ungültigen Modulen.

Bei 1.357.056 Frames dauert die isolierte Umrechnung einschließlich der Ein- und Ausgabekopien in Node.js im Median 3,15 ms mit JavaScript, 2,66 ms mit skalarem Wasm und 1,41 ms mit SIMD. Gemessen wurden zwölf Läufe nach vier Aufwärmläufen. Die Modulinitialisierung wird getrennt erfasst. Der Vorteil von rund 1,74 ms betrifft nur die Umrechnung. Ein messbarer Gesamtvorteil der Wasm-Option bei einer Einzelkodierung wurde damit nicht nachgewiesen. JavaScript bleibt voreingestellt.

Die [zusätzlichen Laborversuche](v34-lab.cjs) prüfen jeweils 11.040 Eingabepaare für die Sättigung nach Addition eines Tabellendeltas, den quadrierten Fehler und einen einfachen Zweipunkt-Mittelwert. Die SIMD-Spuren repräsentieren vier unabhängige Zustände. Beim Fehler passt jedes Quadrat in einen vorzeichenlosen 32-Bit-Wert. Die Summe wird in JS mit BigInt kontrolliert. [Messwerte](v34-lab.json). Diese vereinfachten Kerne sind keine vollständige Pfadsuche und kein Ersatz für den zustandsabhängigen Filter.

**Offen in V34** bleiben die Aufteilung nachweislich konfliktfreier Nachsuchfenster innerhalb eines Einzelprofils, die Beschleunigung der vollständigen Übergangs- und Filterlogik sowie parallele Bewertungsfenster. Der Messaufbau läuft auf dem Host. BP-AUDIO-102 aus [10-adpcm.md](../../../68080-db/10-adpcm.md) betrifft die getrennte Betrachtung der Kanalmodi auf Core 11350. Es wurden weder ein Ziel-Core ausgeführt noch der Decoder geändert.

## Reproduktion

Aus dem Projektordner mit Node.js lassen sich die vorhandenen Daten und die eingebetteten Module prüfen.

```powershell
node tests/v34-build.cjs
node tests/v34-results.cjs
node tests/v34-kernels.cjs
node tests/v34-lab.cjs
```

Zum Neuerzeugen werden Chrome und Playwright, bei den Musikmessungen zusätzlich die beiden lokalen MP3s benötigt. Die Laufzeitversuche nacheinander starten.

```powershell
node tests/v34-build.cjs --write
$env:ADPX_VERSION="34"
node tests/v24-ui.cjs
node tests/v34-cancel.cjs
$env:ADPX_JOBS="6"
node tests/v34-bench.cjs simd-full
node tests/v34-bench.cjs screen
node tests/v34-pool-bench.cjs
node tests/v34-kernels.cjs --write
node tests/v34-lab.cjs --write
node tests/v34-results.cjs
```
