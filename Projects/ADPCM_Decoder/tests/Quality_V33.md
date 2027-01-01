# V33 · Stereo und Hybridformate

[Masterplan](Masterplan_V29_V40.md#v33) · [Browser-Encoder V32b](../Encoder_V32b.html) · [Messergebnisse](v33-summary.csv)

**Ergebnis.** Bei gleicher Dateigröße erzielen die beiden Hybridformate 4/2 und 5/3 auf beiden vorhandenen Titeln den niedrigsten gewichteten Fehler in ihrer jeweiligen Gruppe. Das symmetrische M/S erhält die Phasenbeziehung besser. Die erweiterte Pfadsuche und die Eingriffe in die Stereobreite bleiben Laborversuche. Die Browserfassung, die Dateien des Players und das Noise Shaping bleiben unverändert.

## Formatwahl

[Vergleich der vollständigen Titel](v33-layouts.csv) aus den [archivierten V32-Kontrollen](v32-off-full.csv), gleiche PCM-Prüfsumme, 1.357.056 Frames, 44,1 kHz und Feedback zweiter Ordnung. Bei 6 Nutzbits pro Stereoframe haben alle Varianten 1.017.816 Byte, bei 8 Bit 1.357.086 Byte. 3/2 M/S bleibt mit 5 Bit und 848.181 Byte separat. Alle verglichenen Aufnahmen haben null M/S-Clips.

| Titel | Gruppe | Gewichteter Fehler L/R | Symmetrisch M/S | Hybrid M/S | Phasenfehler symmetrisch → hybrid |
| --- | --- | ---: | ---: | ---: | ---: |
| Kakao bei Lotte | 3/3 gegen 4/2 | −36,78 dBFS | −36,77 dBFS | −39,67 dBFS | 1,29° → 2,71° |
| Satt und stolz | 3/3 gegen 4/2 | −36,06 dBFS | −36,04 dBFS | −37,78 dBFS | 1,55° → 3,20° |
| Kakao bei Lotte | 4/4 gegen 5/3 | −42,01 dBFS | −41,99 dBFS | −45,55 dBFS | 0,76° → 1,40° |
| Satt und stolz | 4/4 gegen 5/3 | −41,43 dBFS | −41,40 dBFS | −43,94 dBFS | 0,93° → 1,68° |

Auch ADPX-31.1 bevorzugt hier die Hybride. Kanalbalance und Kohärenz sind gegenüber symmetrischem M/S schwächer. Die Formate existierten bereits vor V33. Die Unterschiede sind keine zusätzliche Verbesserung der Kodierung eines fest gewählten Formats.

## E14 · Mehr Pfadpaare

[Versuch](v33-pairs.cjs) · [Serielle Messung](v33-pairs.csv) · [Paarweise Differenzen](v33-deltas.csv) · [Volltest](v33-pairs-full.csv)

V32 vergleicht bereits bis zu vier Endpfade je Kanal und acht nahe Vollaussteuerung. Die Kandidaten werden im rekonstruierten L/R mit Sättigung und Clippingkosten bewertet. V33 erweitert das Budget auch bei Spitzen über 2.048 PCM-Einheiten, wenn die Differenz den höheren Kanalbetrag übersteigt oder der schwächere Kanal weniger als ein Achtel davon erreicht. Bis 3 Bit werden bis zu acht, darüber sechs Endpfade angeboten, jeweils begrenzt auf die aktiven Pfade. Bei Pegeln über 30.000 bleibt es bei maximal acht pro Kanal. Die jeweiligen Bitbreiten steuern weiterhin die getrennten Prognosen, Schrittweiten und Shaping-Zustände.

Der Versuch ändert nur den Worker im Speicher. Die unveränderte Referenz V32 stimmt mit den V32b-Kontrollen überein. Alle 18 Modi wurden mit beiden Titeln geprüft. Die 216 Ausgaben der Kurzreihe umfassen je 8.192 Frames ab 0, 449.621 und 899.242. Nach vier Aufwärmläufen für den ersten Fall und einem für jeden weiteren wurden vier Durchläufe in wechselnder Reihenfolge gemessen. Die Zahlen sind Mittel der Mediane. Import und Decoderprüfung sind separat erfasst.

- Bei 48 M/S-Paaren stieg die Zeit von 97,53 auf 100,49 ms (+3,04 %). 42 Ausgaben änderten sich. Der gewichtete Fehler sank 25-mal und im Mittel um 0,0191 dB.
- Im parallelen Volltest änderten sich alle 16 M/S-Ausgaben. Sechs hatten weniger gewichteten Fehler. Im Mittel stieg er um 0,0002 dB. Bei 2 Bit sank er um 0,0023 dB, bei 3 Bit stieg er um 0,0040 dB. Die 20 Mono- und L/R-Ausgaben blieben bytegleich.
- Der SNR der M/S-Vollausgaben stieg im Mittel um 0,0069 dB. Die Clipzahl blieb unverändert. Der zusätzliche Aufwand rechtfertigt keine allgemeine Umstellung.

## E25 · Getrennte Eingriffe in das Seitensignal

[Quellcode](v33-side.cjs) · [312 Messungen](v33-side.csv) über 78 Stereo-Ausschnitte. Jeder Versuch beginnt mit dem Original. Die ganzzahlige Summe L+R bleibt für jedes Sample exakt erhalten. Die Gegenprüfung bewertet das dekodierte Signal gegen die unverarbeitete Quelle. Das Verhältnis von Seiten- zu Mittenenergie wird in überlappenden Fenstern bestimmt und alle 512 Samples mit einer Kosinusblende fortgeschrieben. Einseitige und gegenphasige Signale bleiben bei hohem Seitenanteil geschützt.

| Eingriff | Geändert | Gewichteter Fehler niedriger | Δ gewichteter Fehler | Δ SNR | Vorbereitung |
| --- | ---: | ---: | ---: | ---: | ---: |
| Bass der Seite bis 8 % absenken | 78 | 32 | −0,0057 dB | −0,3044 dB | 2,00 ms |
| Leise Seite bis 4 % absenken | 13 | 5 | +0,0018 dB | −0,0005 dB | 1,88 ms |
| Höhen der Seite bis 8 % absenken | 78 | 28 | +0,0668 dB | −0,0148 dB | 4,19 ms |

Für Bass dient ein vorwärts und rückwärts angewandter Einpol mit 180 Hz als Schätzung. Die Höhen ergeben sich durch Subtraktion eines 8-kHz-Tiefpasses. Bei beiden fällt die Absenkung bis zum Energieverhältnis 0,5 auf null. Für die leise Seite liegt die Grenze bei 0,016. Dieses Verhältnis ist nur ein Näherungswert für Maskierung. Die Zeiten stammen aus einem einzelnen aufgewärmten Durchlauf in fester Reihenfolge während weiterer Tests. Sie erlauben keine Aussage über Beschleunigung. Wegen der widersprüchlichen Kurzzeitergebnisse wurde kein E25-Eingriff für einen Volltest oder die Browserfassung ausgewählt.

## Stereo-Grenzfälle und Grenzen

[180 synthetische Messungen](v33-stereo.csv) und [Prüfprogramm](v33-stereo.cjs) für identische, gegenphasige, links oder rechts stumme sowie um sieben Samples versetzte Kanäle. Jede feste Auswahl blieb erhalten. Die Automatik verglich nur Formate gleicher Nutzbitrate. Ihre Ausgabe stimmte bytegenau mit der festen Kodierung des gewählten Modus überein. Die [unabhängige Dekodierung](verify-adpx.cjs) prüfte die rekonstruierten Samples und Paketgrenzen.

Bei identischen Kanälen lag die mittlere Seitenenergie der neuen Suche je festem Modus bei höchstens 2,48 PCM². Bei Gegenphase verblieben bis 37.909 PCM² in der Monosumme, jeweils nach Halbierung von Summe und Differenz. Die künstlichen Signale erzeugten in einzelnen festen Modi bis zu 196 Clips. Bei einseitigen Kanälen können die Pegelfehler gegenüber einem stummen Referenzkanal sehr groß werden. Nullwerte der Phasenmetrik belegen dort keine perfekte Abbildung. In beiden einseitigen Fällen wählte die Automatik für 6 und 8 Bit L/R.

Alle Versuche liefen in JavaScript auf dem Host. BP-AUDIO-102 aus [10-adpcm.md](../../../68080-db/10-adpcm.md) begründet die Trennung nach Kanalmodus. Der dort gemessene Core 11350 war kein Ziel dieser Tests. Es gibt keine neuen Hardwaremessungen und keinen subjektiven Hörvergleich. Die zwei bekannten Titel sind keine unabhängige Stichprobe.

## Reproduktion

Aus dem Projektordner prüft `node tests/v33-results.cjs` die archivierten Werte. `node tests/v33-stereo.cjs` wiederholt die synthetischen Fälle ohne MP3. Zum Neuerzeugen der Musikdaten werden zusätzlich Playwright, Chrome und die beiden lokalen MP3s benötigt.

```powershell
node tests/v33-pairs.cjs pairs
$env:ADPX_JOBS="6"
node tests/v33-pairs.cjs pairs-full
node tests/v33-side.cjs
node tests/v33-stereo.cjs --write
node tests/v33-results.cjs --write
node tests/v33-results.cjs
```
