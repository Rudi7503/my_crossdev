# ADPX · V20 und V21 im Volltest

Zwei vollständige Stereo-MP3s, 18 Formate pro Aufnahme und Version. Alle 72 Rückleseprüfungen bestanden. Vergleich ohne Stereo-Automatik, damit kein Modus übersprungen wird.

## Messverfahren

Chrome dekodierte beide lokalen Dateien mit 44.100 Hz. Die Referenz ist das dekodierte, auf 16 Bit gerundete PCM. Für Mono wurde (L + R) / 2 gerundet. Mono-SNR bewertet nur den Downmix und misst keinen Verlust der Stereobreite. Die MP3-Quelldateien sind nicht Teil des Commits.

Beide JS-Worker liefen mit acht Basispfaden, Shaping aus, Bypass und 100 % Pre. Jeweils eine Sekunde Warmup, dann eine vollständige Kodierung. Sekundenwerte umfassen den Worker inklusive Analyse, ohne MP3-Import oder Prüfdecoder. Laufzeiten einzelner Läufe können schwanken. Keine Hardwaremessung und kein Hörtest.

PASS bedeutet, dass der getrennte JS-Bitreader alle PCM-Samples exakt wie die Encodervorschau rekonstruiert hat. Header, Modus, Kanäle, Länge und Padding wurden geprüft. Der Codec selbst bleibt verlustbehaftet. Der Spitzenfehler ist der größte absolute Unterschied in PCM-Einheiten. Clips zählen nur Sättigungen bei M/S-Rückwandlung.

[V20-Rohwerte](all-modes-v20.csv) · [V21-Rohwerte](all-modes-v21.csv) · [JS-Test](all-modes.cjs) · [Prüfdecoder](verify-adpx.cjs)

## Kakao bei Lotte

1.357.056 Frames · 30,772 Sekunden. Die Bytezahl enthält den 21-Byte-Header und das Padding.

| Format | Bytes | SNR V20 dB | SNR V21 dB | Δ dB | V20 s | V21 s | Peak V21 | Clips V21 |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| 2 Bit Mono | 339.291 | 20,557 | 21,358 | +0,801 | 0,98 | 1,41 | 11.607 | 0 |
| 3 Bit Mono | 508.926 | 23,741 | 26,346 | +2,605 | 1,37 | 1,82 | 11.350 | 0 |
| 4 Bit Mono | 678.561 | 31,460 | 32,043 | +0,583 | 1,93 | 2,07 | 4.134 | 0 |
| 5 Bit Mono | 848.181 | 35,508 | 36,535 | +1,027 | 2,96 | 2,16 | 3.130 | 0 |
| 6 Bit Mono | 1.017.816 | 37,420 | 38,443 | +1,023 | 4,59 | 2,51 | 2.674 | 0 |
| 2 Bit L/R | 678.561 | 20,661 | 21,478 | +0,817 | 1,90 | 2,74 | 12.416 | 0 |
| 2 Bit M/S | 678.561 | 20,674 | 21,480 | +0,806 | 2,19 | 2,94 | 11.589 | 1 |
| 3+2 M/S | 848.181 | 23,623 | 26,031 | +2,408 | 2,70 | 3,46 | 11.515 | 0 |
| 3 Bit L/R | 1.017.816 | 23,819 | 26,444 | +2,625 | 2,80 | 3,76 | 12.225 | 0 |
| 3 Bit M/S | 1.017.816 | 23,820 | 26,445 | +2,625 | 3,03 | 3,91 | 11.490 | 0 |
| 4+2 M/S | 1.017.816 | 29,614 | 30,349 | +0,735 | 3,42 | 3,64 | 4.620 | 0 |
| 4 Bit L/R | 1.357.086 | 31,589 | 32,172 | +0,583 | 3,84 | 5,82 | 4.541 | 0 |
| 4 Bit M/S | 1.357.086 | 31,598 | 32,185 | +0,587 | 4,22 | 4,20 | 4.277 | 0 |
| 5+3 M/S | 1.357.086 | 33,009 | 34,886 | +1,877 | 4,70 | 4,26 | 3.117 | 0 |
| 5 Bit L/R | 1.696.341 | 35,620 | 36,643 | +1,023 | 5,68 | 4,35 | 3.205 | 0 |
| 5 Bit M/S | 1.696.341 | 35,643 | 36,664 | +1,021 | 6,18 | 4,77 | 3.094 | 0 |
| 6 Bit L/R | 2.035.611 | 37,561 | 38,559 | +0,998 | 8,89 | 4,95 | 2.831 | 0 |
| 6 Bit M/S | 2.035.611 | 37,503 | 38,553 | +1,050 | 9,33 | 5,41 | 2.698 | 0 |

**V21 nach höchstem Stereo-SNR bei gleicher Größe**

- 176,4 kbit/s — 2 Bit M/S mit 21,480 dB, Vorsprung 0,002 dB vor 2 Bit L/R.
- 264,6 kbit/s — 4+2 M/S mit 30,349 dB, Vorsprung 3,904 dB vor 3 Bit M/S.
- 352,8 kbit/s — 5+3 M/S mit 34,886 dB, Vorsprung 2,701 dB vor 4 Bit M/S.
- 441,0 kbit/s — 5 Bit M/S mit 36,664 dB, Vorsprung 0,021 dB vor 5 Bit L/R.
- 529,2 kbit/s — 6 Bit L/R mit 38,559 dB, Vorsprung 0,006 dB vor 6 Bit M/S.

## Satt und stolz

1.357.056 Frames · 30,772 Sekunden. Die Bytezahl enthält den 21-Byte-Header und das Padding.

| Format | Bytes | SNR V20 dB | SNR V21 dB | Δ dB | V20 s | V21 s | Peak V21 | Clips V21 |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| 2 Bit Mono | 339.291 | 20,036 | 20,829 | +0,793 | 0,91 | 1,32 | 21.824 | 0 |
| 3 Bit Mono | 508.926 | 23,189 | 25,843 | +2,654 | 1,32 | 1,78 | 22.065 | 0 |
| 4 Bit Mono | 678.561 | 30,980 | 31,592 | +0,612 | 1,90 | 1,90 | 2.726 | 0 |
| 5 Bit Mono | 848.181 | 35,056 | 36,089 | +1,033 | 2,77 | 2,16 | 2.407 | 0 |
| 6 Bit Mono | 1.017.816 | 36,920 | 37,987 | +1,067 | 4,40 | 2,44 | 2.410 | 0 |
| 2 Bit L/R | 678.561 | 20,038 | 20,862 | +0,824 | 1,82 | 2,66 | 20.302 | 0 |
| 2 Bit M/S | 678.561 | 20,051 | 20,850 | +0,799 | 2,12 | 2,94 | 22.194 | 3 |
| 3+2 M/S | 848.181 | 22,830 | 25,139 | +2,309 | 2,63 | 3,37 | 22.434 | 1 |
| 3 Bit L/R | 1.017.816 | 23,131 | 25,843 | +2,712 | 2,66 | 3,51 | 23.028 | 0 |
| 3 Bit M/S | 1.017.816 | 23,189 | 25,859 | +2,670 | 2,96 | 3,84 | 22.290 | 1 |
| 4+2 M/S | 1.017.816 | 28,072 | 28,797 | +0,725 | 3,21 | 3,68 | 3.377 | 1 |
| 4 Bit L/R | 1.357.086 | 30,971 | 31,601 | +0,630 | 3,79 | 3,88 | 2.914 | 0 |
| 4 Bit M/S | 1.357.086 | 31,007 | 31,616 | +0,609 | 4,12 | 4,33 | 2.869 | 0 |
| 5+3 M/S | 1.357.086 | 31,519 | 33,534 | +2,015 | 4,51 | 4,24 | 4.382 | 2 |
| 5 Bit L/R | 1.696.341 | 35,020 | 36,083 | +1,063 | 5,49 | 4,30 | 2.610 | 0 |
| 5 Bit M/S | 1.696.341 | 35,063 | 36,117 | +1,054 | 5,89 | 4,61 | 2.622 | 2 |
| 6 Bit L/R | 2.035.611 | 36,860 | 37,959 | +1,099 | 8,88 | 4,86 | 2.650 | 0 |
| 6 Bit M/S | 2.035.611 | 36,880 | 37,952 | +1,072 | 9,47 | 5,29 | 2.927 | 0 |

**V21 nach höchstem Stereo-SNR bei gleicher Größe**

- 176,4 kbit/s — 2 Bit L/R mit 20,862 dB, Vorsprung 0,012 dB vor 2 Bit M/S.
- 264,6 kbit/s — 4+2 M/S mit 28,797 dB, Vorsprung 2,938 dB vor 3 Bit M/S.
- 352,8 kbit/s — 5+3 M/S mit 33,534 dB, Vorsprung 1,918 dB vor 4 Bit M/S.
- 441,0 kbit/s — 5 Bit M/S mit 36,117 dB, Vorsprung 0,034 dB vor 5 Bit L/R.
- 529,2 kbit/s — 6 Bit L/R mit 37,959 dB, Vorsprung 0,007 dB vor 6 Bit M/S.

## Wiederholen

Node.js, Playwright und Chrome werden für den Test benötigt. Aus dem Decoderordner starten. Die CSV-Dateien werden je Version neu geschrieben.

    node tests/all-modes.cjs 21
    node tests/all-modes.cjs 20
