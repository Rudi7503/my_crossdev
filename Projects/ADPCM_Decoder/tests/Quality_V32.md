# ADPX V32 · Erste Wavelet-Versuche mit Haar

[Masterplan](Masterplan_V29_V40.md#v32) · [Testskript](v32-haar.cjs) · [Messwerte](v32-haar.csv) · [Konfiguration](v32-haar.json) · [Vorversuch](v32-haar-pilot.csv)

**Fortsetzung** · Der [V32-Bericht über elf Filter](Quality_V32_Wavelets.md) behandelt die zusätzliche Nachsuche, die Rücktransformation und den getrennten Versuch mit schwachen Koeffizienten. Dieser Bericht hält den ersten Haar-Vergleich fest.

**Erstes Ergebnis.** Bei 640 künstlichen Störungen erkennt die Kombination aus FFT und stationärer Haar-Transformation 530 Fälle. Die FFT allein erkennt 493. Bei einer Verschiebung um ein Sample ändert die stationäre Haar-Transformation allein keine ihrer Entscheidungen. Der Test läuft vollständig außerhalb des [V31-Encoders](../Encoder_V31.html). Er verändert keine Audiodateien. Ein Nutzen für den Klang ist damit noch nicht nachgewiesen.

## Was der Versuch misst

Der Vergleich verwendet synthetische Fehlersignale mit stationären Tönen und Rauschen. Jeder Block enthält 4.096 Samples. Pro Abtastrate von 16, 22,05, 32, 44,1 und 48 kHz gibt es 64 Kontrollblöcke, 64 einzelne Impulse und 64 kurze, 0,6 ms lange hochfrequente Störungen. Die Fehler haben vier verschiedene Amplituden. Die Impulse und kurzen Störungen verwenden jeweils dieselben Hintergründe und Positionen. Die Blöcke sind daher keine voneinander unabhängigen Musikbeispiele.

Die Methoden schätzen die lokale Leistung oberhalb des niedrigsten Viertels des Frequenzbereichs. Haar-Filter haben breite Übergänge. Ihre Bänder decken sich nur näherungsweise mit FFT-Grenzen.

- **FFT** verwendet ein 64-Sample-Hann-Fenster, Schrittweite 8, ab dem achten Frequenzwert einschließlich Nyquist.
- **DWT** berechnet die ersten beiden Haar-Detailstufen mit Unterabtastung und verteilt die jeweilige Energie auf die zugehörigen zwei bzw. vier Samples.
- **SWT** berechnet dieselben Detailstufen ohne Unterabtastung an jeder Sampleposition.
- **WPT** zerlegt acht Samples mit Haar in einen vollständigen Baum mit drei Stufen. Die sechs Detailpakete außerhalb des niedrigsten Viertels gehen gleichmäßig in das Acht-Sample-Fenster ein.
- **FFT + SWT** bildet pro Position das geometrische Mittel beider Leistungsschätzungen.

Die Empfindlichkeit ergibt sich aus der höchsten Leistung im Suchbereich dividiert durch die mittlere Leistung in einem früheren, störungsfreien Bereich. Die Schwelle ist das empirische 95. Perzentil von 256 separaten Kontrollblöcken je Verfahren und Abtastrate. Für einen Treffer muss das Maximum die Schwelle überschreiten und höchstens 1,5 ms vom bekannten Beginn entfernt sein. Ein Fehlalarm ist ein überschrittenes Maximum im Kontrollblock.

Für die Verschiebungsprüfung wird der ganze Block zyklisch um ein Sample verschoben. Der Referenzbereich und der Suchbereich wandern mit. Die Analyse nutzt periodische Ränder, die Testereignisse liegen im Blockinneren. Der Test prüft die Energiebilanz, die lokale Übereinstimmung der DWT- und Paketenergie, die Verschiebung der SWT sowie Gleichanteil und Nyquist.

## Ergebnisse der zweiten Messung

| Methode | Impulse / 320 | Kurze Störungen / 320 | Fehlalarme / 320 | Geänderte Treffer / 640 | Mittlere Änderung in dB | µs je Block | Puffer in Byte |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| FFT | 224 | 269 | 20 | 4 | 0,049 | 574,41 | 34304 |
| DWT | 258 | 231 | 20 | 55 | 0,696 | 3,57 | 32768 |
| SWT | 262 | 246 | 16 | 0 | 0 | 18,27 | 32768 |
| WPT | 246 | 264 | 15 | 42 | 0,479 | 90,14 | 32896 |
| FFT+SWT | 261 | 269 | 16 | 6 | 0,045 | 584,97 | 34304 |

Die Zeit ist über die fünf Abtastraten gemittelt. Je Verfahren wird nach dem Aufwärmen der Median von fünf Durchläufen mit jeweils acht Blöcken gemessen. Die Pufferangabe umfasst die Daten der verwendeten typisierten Ausgabefelder und Arbeitsfelder. Eingabe, Verwaltungsdaten und temporäre JavaScript-Objekte sind ausgenommen. Die Laufzeit vergleicht diese konkreten Implementierungen und sagt wenig über die theoretischen Kosten der Methoden aus.

**Vorversuch.** Mit 64 Kalibrierblöcken, benachbarten Startwerten und feststehendem Referenzfenster traten bei SWT 61 Fehlalarme auf, bei FFT 20. Die zweite Messung vergrößert die Kalibrierung, trennt die Folgen je Rate und verschiebt das Referenzfenster mit. Dadurch liegen die Fehlalarmzahlen näher beieinander. Weil drei Bedingungen zugleich geändert wurden, lässt sich die Differenz keiner einzelnen Änderung zuordnen. Der [erste Lauf](v32-haar-pilot.json) bleibt nachvollziehbar.

**Entscheidung.** SWT ist für die weitere Untersuchung schneller Impulse interessant. Die Kombination mit FFT erreicht insgesamt die meisten Treffer, benötigt aber deutlich mehr Zeit. Vor dem Einsatz im Encoder fehlen weitere Filterfamilien, reale Fehlerverläufe, Randfälle an Dateigrenzen und die Kontrolle bei gleicher Fehlalarmrate auf unabhängigen Beispielen. Das Arbeitspaket E21 bleibt offen.

## Reproduktion

Im Verzeichnis `Projects/ADPCM_Decoder` prüfen die folgenden Befehle die gespeicherten Werte und wiederholen die synthetischen Versuche. Ohne `--check` schreiben sie neue Messprotokolle.

```powershell
node tests/v32-haar.cjs --pilot --check
node tests/v32-haar.cjs --check
```
