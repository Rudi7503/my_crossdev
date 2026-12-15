# Weiche Taschenlampe am Cave-Wasserfall

A6000, Core 12900, W6, 640 × 480 RGB565. Startkoordinaten (1830, 1000), gemessene Kamera (1545, 760). Neustart vor beiden Läufen. Ab Bild 128 je 128 Bilder pro Block in wechselnder Reihenfolge. Im Gegenlauf wurden je neun Bilder rund um die beiden Bildaufnahmen ausgeschlossen. Kein erzwungener Dauerstrahl. Zeitumrechnung bei 99 MHz.

| Lauf | Fassung | Bilder | Lampe ms | Bildzeit ms | FPS |
|---|---|---:|---:|---:|---:|
| A/B | gestuft | 256 | 9,347 | 22,763 | 43,93 |
| A/B | weich | 256 | 7,201 | 19,817 | 50,46 |
| B/A | gestuft | 247 | 9,453 | 22,078 | 45,29 |
| B/A | weich | 247 | 7,058 | 20,434 | 48,94 |

Die Lampe spart 2,15 bis 2,40 ms pro Bild. Gegner und Effekte entwickeln sich während der Messung weiter. Im direkten Zeitfenster der Lampe zeigt sich der Gewinn in beiden Reihenfolgen. Der Wasserfall kostet im ersten Lauf mit beiden Varianten rund 3,24 ms.

## Umsetzung und Referenz

Die weiche Maske interpoliert aus benachbarten Helligkeitsabschnitten der existierenden Laternenmaske. Pro Zeile werden Schwarzbereiche direkt geschrieben, vollständig beleuchtete Innenbereiche bleiben bestehen und die Übergänge werden zeilenweise verarbeitet. Bei 640 × 480 und LampAlpha 255 verwendet die neue Fassung AMMX64 mit UNPACK1632, zwei PMULA je vier Pixel und PACK3216. Die vorberechneten PMULA-Faktoren brauchen 2 MiB Arbeitsspeicher, die eingebaute 8-Bit-Maske weitere 512 KiB. Während der Überblendung bei LampAlpha unter 255 und ohne AMMX bleibt die gestufte Routine aktiv. Die weiche Bildwirkung ist eine beabsichtigte Änderung.

Der PMULA-Kern wurde mit 16384 Pixeln, allen 256 Faktoren und Schutzbereichen gegen eine skalare RGB565-Referenz geprüft. Beide Builds lieferten diff = 0. Die Referenz bildet Bitreplikation beim Entpacken, Abschneiden nach der Multiplikation und die PMULA-Sonderfälle für 0 und 255 nach. Der Test umfasst den Mischkern. Die Vollbilder im Vergleich zeigen dieselbe Kameraposition zu verschiedenen Zeitpunkten. Bewegte Gegner und Wasser können sich unterscheiden.

## Leistungszähler

Mittelwerte je Lampenaufruf im B/A-Lauf. Nullwerte belegen bei diesem Setup keine Cache- oder Sprungfehlerrate.

| Fassung | CCC | IEP1 | IEP2 | IEP3 | DCH | DCM | BPC | BPW | IPC | Anton % | Bruno % | Cesar % |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| gestuft | 935953 | 679544 | 120994 | 0 | 0 | 0 | 0 | 0 | 0,855 | 84,89 | 15,11 | 0 |
| weich | 698801 | 385762 | 173330 | 0 | 0 | 0 | 0 | 0 | 0,800 | 69,00 | 31,00 | 0 |

Die beiden Harness-v6-Sequenzen bearbeiten je 128 RGB565-Pixel. SHIFT wendet eine konstante Halbierung an. PMULA verarbeitet je Pixel einen Faktor aus der zweiten Fläche und erzeugt damit eine andere Last. Die Schleifen messen die isolierten Kerne und bilden keine identische Maske sowie keine Aufruf- oder Maskenkosten ab. Alle drei Läufe pro Sequenz lieferten dieselben Zähler. Die Abweichung im Spiel ist deutlich größer als im isolierten Versuch.

| Sequenz | CCC je 100 | IEP1 | IEP2 | IEP3 | DCH | DCM | BPC | BPW | IPC | Anton % | Bruno % | Cesar % |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| LAMP-SHIFT | 146600 | 135300 | 33700 | 0 | 0 | 0 | 0 | 0 | 1,153 | 80,06 | 19,94 | 0 |
| LAMP-PMULA | 142600 | 133300 | 66600 | 0 | 0 | 0 | 0 | 0 | 1,402 | 66,68 | 33,32 | 0 |

Die Sequenzen liegen in seq-v6/LAMP-*.i und die Protokolle in log-v6/LAMP-*.run*.log.
