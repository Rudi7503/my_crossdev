# ADPX Studio V20

[Encoder_V20.html](../Encoder_V20.html) direkt im Browser öffnen. Alles läuft lokal. Für den Encoder sind weder Server noch Node.js nötig. V18 und V19 bleiben unverändert.

## Einstieg

1. WAV laden und die ersten zehn Sekunden mit 4 Bit, Normal, Bypass und Shaping aus testen.
2. Stereo-Automatik anschalten. Sie testet bei gleichem Bitbudget ganze Dateien, bei 4 Bit also L/R, M/S und 5+3 M/S. Der Gewinner wird nach Rekonstruktionsfehler, Stereodifferenz, Tiefpassfehler und Clipping ausgewählt. SNR allein entscheidet nicht.
3. Über den Blindtest die letzten zwei Rohfassungen vergleichen. A und B sind zufällig zugewiesen. X entspricht einer der beiden Fassungen. Die ersten zehn Sekunden werden je Fassung auf den kleinsten RMS-Pegel abgesenkt. Ein Treffer belegt keine Präferenz. Für mehrere Durchgänge jeweils eine neue Runde starten.
4. Bei Bedarf Noise Shaping und Filter getrennt testen. Dann „Alles kodieren“ auswählen und ADPX exportieren. Der Wechsel des Ausschnitts löscht die fünf abrufbaren Audioläufe. Das Messprotokoll bleibt bis zum Schließen oder Neuladen der Seite im Speicher. JSON vorher herunterladen.

WAV wird mit der im fmt-Block angegebenen Rate dekodiert, sofern der Browser sie unterstützt. Bei anderen Formaten gilt die Rate des AudioContext. Mono und Stereo werden unterstützt. 3/3/2 ist deaktiviert, weil 332 nicht ins 8-Bit-Modusfeld passt. Kein neues Dateiformat. Keine Filterdaten im Header. Der Vorschaufilter muss beim Abspielen passend eingestellt werden.

## Verfahren und Grenzen

- Der Startindex wird aus 89 Möglichkeiten anhand von bis zu 32 Frames bestimmt. Die Trellis-Suche hält 4 bis 64 Pfade über 8 bis 128 Frames und übernimmt den Endzustand ins nächste Fenster. Sie garantiert kein globales Optimum.
- M/S vergleicht pro Fenster bis zu 4 × 4 Pfadpaare nach der Rückwandlung. Für die Filterkosten der einzelnen Suchpfade wird M/S kanalweise angenähert. Der endgültige Vergleich misst die rekonstruierten L/R-Kanäle. Für FIR werden ein bzw. drei Frames Verzögerung berücksichtigt. IIR ist eine JS-Näherung mit Float32-Zustand. Kein Hardware-Abgleich.
- Shaping 0 ist aus, 1 und 2 sind begrenztes Fehlerfeedback, 512 analysiert mit 15 Taps und 101 Samples, 1024 verwendet 1024/256-Punkt-FFTs mit Hann-Fenstern, 16 Frequenzbändern und reduziert das Feedback bei Attacken. Das ist eine Heuristik, kein kalibriertes Gehörmodell. Das Bandfehlerdiagramm nutzt höchstens 64 Fenster pro Kanal.
- Die Messung im Browser umfasst die PCM-Umwandlung, den Workerstart, ggf. alle Stereo-Versuche und die Analyse. Das JSON enthält die Parameter, Dateigröße, Dauer, Echtzeitfaktor, Fehlerwerte, Kandidaten und Blindtestantworten. Keine Audiodaten. Die Historie zeigt fünf Läufe. Sehr lange Dateien und große Suchbreiten benötigen mehr RAM und Zeit.

## Messungen

[Entwicklungsprotokoll](encoder-quality.csv), Node.js 24.19.0 unter Windows. Zeiten sind Mediane von drei Worker-Aufrufen nach Warmup ohne Browser- und Datei-I/O. Zeiten sind maschinen- und JIT-abhängig. Keine Musik oder Sprachaufnahmen im Test. SNR in dB, RMS- und Spitzenfehler in PCM-Einheiten, Tiefpassfehler nach Mittelung über zwei Samples. Höhere SNR ist kein Nachweis besserer Hörqualität.

| 10 s synthetisches Stereo, 44,1 kHz | Zeit | SNR | Max. Fehler | Bytes |
|---|---:|---:|---:|---:|
| V19 L/R, Tiefe 3 | 1.364 ms | 22,33 | 3.685 | 441.021 |
| V20 L/R, Normal | 1.305 ms | 22,61 | 4.155 | 441.021 |
| V20 Automatik, gewählt 5+3 M/S | 4.254 ms | 28,29 | 2.046 | 441.021 |

Der lange Test enthält einen gemeinsamen Sweep und einen zusätzlichen Ton im rechten Kanal. Die starke Korrelation begünstigt M/S. Im festen L/R-Modus stieg der Spitzenfehler trotz besserer SNR. Die Automatik ist bei diesem Signal die wirksamste Änderung. Die Tonauswertung für Mono bei 1 kHz, etwa −6 dBFS und Normal ergab THD+N von −26,30 / −34,51 / −39,65 / −45,59 / −51,69 dB bei 2 bis 6 Bit. Auswertung der letzten 100 ms nach Abzug von Gleichanteil und Grundschwingung.

Die kurzen Messungen verwenden 8.193 Frames mit Sweep, Rauschimpulsen, leisem Ausklang und Stille. V19 ignoriert die Spalte beam und verwendet Tiefe 3. Trellis, Dynamic, FFT, First, Second, Joint, Spectral, Studio und WAV dokumentieren die Entwicklungsstände. Normal, High, Extreme und Master vergleichen Suchbreiten. Release und Auto dokumentieren die fertige Oberfläche. Vergleiche innerhalb derselben Signalgruppe durchführen. Die Dateigröße schließt 21 Headerbytes und das Padding auf 15-Byte-Blöcke ein.

## Reproduktion aus Projects/ADPCM_Decoder

```sh
node tests/encoder.cjs
node tests/encoder.cjs Vergleich 19
node tests/encoder.cjs NormalNeu 20 0 8
node tests/encoder.cjs AutoNeu 20 0 8 1
node tests/encoder.cjs Tone 20 0 8
node tests/encoder.cjs Lang 20 0 8 1 long
```

Ohne Namen wird nur geprüft. Mit Namen wird die CSV ergänzt. Parameter nach dem Namen sind Version, Shaping, Pfadzahl, Automatik und optional long. Die Rückleseprüfung verwendet einen getrennten JS-Bitreader und die Tabellen aus ADPCM_Decoder.c. Geprüft werden Header, Bytes, jedes PCM-Sample gegen die Worker-Vorschau, Padding, alle 18 Modi, kurze Reststücke, Stille, Extrema und die Übereinstimmung der Filter-MSE zwischen Worker und Live-Vorschau. Der Browser-Test in Chrome umfasste zusätzlich WAV-Import, Moduswechsel, Filter, Blindtest, ADPX-Download und JSON-Export.
