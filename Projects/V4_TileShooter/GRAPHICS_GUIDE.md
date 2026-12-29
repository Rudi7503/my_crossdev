# V4_TileShooter – Anleitung für neue Grafiken (für KIs & Entwickler)

Diese Anleitung beschreibt **vollständig und direkt ausführbar**, wie neue Hintergründe, Animationen, Sprites und UI-Grafiken für **V4_TileShooter** (Apollo Vampire V4 / A6000, `1280×720×24`, 50 Hz) erstellt, geprüft und sauber eingepflegt werden.

---

## 1. Grundregeln & Format (IMMER einhalten)

- **Farbformat:** Rohes **24-Bit RGB888** (`R, G, B` je 1 Byte, 3 Bytes/Pixel, **kein Alpha-Kanal**, zeilenweise von oben links nach unten rechts).
- **Transparenz (Colorkey):** Exakt **`#FF00FF`** (`R=255, G=0, B=255`).
  - **Wichtig:** Kein Anti-Aliasing / weiche Kanten gegen Magenta malen! Sonst entstehen hässliche pinke Ränder (Halos) im Spiel.
  - Wenn eine KI/Grafiktool einen transparenten Hintergrund (RGBA) liefert, vor dem Konvertieren **alle Pixel mit `alpha < 128` hart auf `(255, 0, 255)` setzen** und die übrigen Pixel nicht mit Magenta mischen.
- **Opaque-Optimierung:** 100 % undurchsichtige Parallax-Tiles laufen über den schnellen `3× MOVE16`-Pfad; Tiles mit mind. 1× `#FF00FF` über den AMMX-Colorkey-Pfad (`STOREILM`). **Kein echtes `#FF00FF` in deckenden Bereichen verwenden!**
- **Alignment in Assembly:** Jedes eingebundene Sprite (`incbin`) in `.s`-Dateien mit **`cnop 0,64`** ausrichten.

---

## 2. Parallax-Hintergrund (`PRX2` → `assets/parallax1.bin`)

Der Hintergrund wird **nicht** einzeln vom Spiel als PNG geladen, sondern über [export_parallax_bin.py](tools/export_parallax_bin.py) in ein einziges Binärpaket (`assets/parallax1.bin`, ~7,3 MiB) kompiliert.

### Benötigte Quell-PNGs (Eingabe für `export_parallax_bin.py`)
| Datei | Auflösung (B×H) | PRX2-Layer | Scroll / Position |
| :--- | :---: | :--- | :--- |
| `layer0_2560x720.png` | `2560×720` | `layer0` (sichtbar `y=112..575` → `29×160` Tiles) | `CamX / 2` mod `2560`, 100 % opaque |
| `layer1_ceil_1920x220.png` | `1920×220` | `ceil` (unten +4 px gepaddet → `14×120` Tiles) | `CamX` mod `1920`, `y=0..223` |
| `layer1_floor_1920x200.png` | `1920×200` | `floor` (oben +8 px gepaddet → `13×120` Tiles) | `CamX` mod `1920`, `y=476..679` |
| `layer1_pillar_0.png` | `256×720` | `pillar_0` (sichtbar `y=112..575` → `29×16` Tiles) | `PillarSlots` mod `7680` |
| `layer1_pillar_1.png` | `256×720` | `pillar_1` (`29×16` Tiles) | `PillarSlots` mod `7680` |
| `layer1_pillar_2.png` | `256×720` | `pillar_2` (`29×16` Tiles) | `PillarSlots` mod `7680` |

> **Wichtig:** `layer0`, `ceil` und `floor` müssen **horizontal nahtlos kachelbar** sein (rechter Rand passt zum linken Rand).
> `export_parallax_bin.py` wendet zusätzlich automatisch `smooth_wrap_seam` (vor Dedup) und exaktes Kanten-Matching (nach Weber-Law-Dedup) an, damit die Wrap-Kante exakt **0.000 Helligkeitssprung** hat.

### Animations-Modi im PRX2-Format (32 Bytes/Eintrag)
Jeder Animations-Deskriptor verweist auf ein `uint16`-Tile in den Maps und schaltet zur Laufzeit nur die **Tile-ID** um (0 Pixel-Blits pro Frame!):
- **`mode = 0` (`pingpong14`):** 8 Frames vor/zurück (`[0,1,2,3,4,5,6,7,6,5,4,3,2,1]`).
- **`mode = 1` (`loop12`):** 12 Frames Endlos-Schleife (`0..11`).
- **`mode = 2` (`spark8`):** Blitze/Funken, `t = (FrameCount + phase_off) % 110`, kurz Frame `1..7`, sonst Ruhe-Frame `0`.

### Neu exportieren
```powershell
python '\\wsl.localhost\Ubuntu\home\papa\Vampire_V4\ApolloCrossDev\Projects\V4_TileShooter\tools\export_parallax_bin.py'
```
Das Skript führt am Ende eine **Self-Verification** aus und muss melden:
`Self-verification PASSED: magic OK, anims OK, opaque invariant OK, 0 #FF00FF leaks across 6 cam_x positions!`

---

## 3. Sprites, Gegner & UI (`assets/*.bin` / `title.raw`)

Alle Sprites liegen als rohe RGB888-Dateien in `assets/`. Wichtige Größen (Breite × Höhe in Pixeln):

| Asset(s) | Größe | Blit-Modus / Hinweis |
| :--- | :---: | :--- |
| `ship_mid.bin` (und Up/Down) | `128×64` | Colorkey `#FF00FF` |
| `thruster.bin` | `32×16` | Additiv (`BlitAdd24`, schwarzer Hintergrund) |
| `force.bin` | `56×56` | Colorkey `#FF00FF` |
| `option.bin` | `48×32` | Colorkey `#FF00FF` |
| `laser.bin` | `48×16` | Additiv (`BlitAdd24`, schwarzer Hintergrund) |
| `expl.bin` | `48×48` | Additiv (`BlitAdd24`, schwarzer Hintergrund) |
| `porb.bin` | `24×24` | Additiv (`BlitAdd24`, schwarzer Hintergrund) |
| `pow_r0..3`, `pow_b0..3`, `pow_y0..3` | `24×24` | Colorkey `#FF00FF` |
| `enemy0_f0..3.bin`, `enemy1_f0..3.bin` | `88×56` | Colorkey `#FF00FF` (4 Anim-Frames) |
| `bat_f0..3.bin` | `80×64` | Colorkey `#FF00FF` (0=hängt, 1/2=Flug, 3=saugt) |
| `carrier.bin` | `72×48` | Colorkey `#FF00FF` |
| `turret_dn.bin`, `turret_up.bin` | `56×48` | Colorkey `#FF00FF` |
| `midboss.bin` | `192×160` | Colorkey `#FF00FF` |
| `boss_f0..7.bin` | `320×320` | Colorkey `#FF00FF` (8 Anim-Frames) |
| `boss_p0..3.bin` | `160×160` | Colorkey `#FF00FF` (4 Trümmer-Quadranten) |
| `hud.bin` | `1280×40` | Opaque (`BlitCopy24`, `y=680..719`) |
| `ov_pause.bin` | `280×72` | Colorkey `#FF00FF` |
| `ov_gameover.bin` | `420×110` | Colorkey `#FF00FF` |
| `ov_clear.bin` | `480×110` | Colorkey `#FF00FF` |
| `title.raw` | `1280×720` | Opaque, wird aus `RAM:title.raw` geladen |

### PNG → RGB888 `.bin` konvertieren (Python-Vorlage)
```python
from PIL import Image
import numpy as np

def png_to_bin(src_png, dst_bin, width, height, colorkey=True):
    im = Image.open(src_png).convert("RGBA").resize((width, height), Image.NEAREST)
    arr = np.array(im, dtype=np.uint8)
    rgb = arr[:, :, :3].copy()
    if colorkey:
        # Harte Alpha-Kante: kein Anti-Aliasing gegen #FF00FF!
        rgb[arr[:, :, 3] < 128] = (255, 0, 255)
    with open(dst_bin, "wb") as f:
        f.write(rgb.tobytes())
```

> **Hinweis zu additiven Effekten (`laser`, `expl`, `porb`, `thruster`):**
> Diese werden per `BlitAdd24` gezeichnet → **reines Schwarz `(0,0,0)`** als Hintergrund verwenden, **nicht** `#FF00FF`!

---

## 4. Testen OHNE Spielstart (Browser-Inspektor)

Zum Prüfen von Hintergrund, Animationen, Nahtstellen und `#FF00FF`-Fehlern:

1. Lokalen Server starten (falls nicht aktiv):
   ```bash
   cd /home/papa/Vampire_V4/ApolloCrossDev/Projects/V4_TileShooter
   python3 -m http.server 8765 --bind 127.0.0.1
   ```
2. Im Browser öffnen:
   `http://127.0.0.1:8765/tools/prx2_inspector.html`
   (Funktioniert auch ohne Server durch Drag & Drop von `assets/parallax1.bin`.)
3. Prüfen in den 3 Tabs:
   - **1. Live-Scroll (1280×720):** Exakte Nachbildung von `parallax24.s` (`CamX`-Slider, `Play/Pause`, `+1 Frame`, Pfeiltasten).
   - **2. Layer-Streifen:** Kompletter Strip pro Layer (`1×/2×/3×`-Zoom, `16px-Raster`, **`#FF00FF zeigen`**).
   - **3. Animations-Galerie:** Jedes animierte Tile mit `4×` Live-Vorschau + allen Frames nebeneinander.
4. **Fehler melden:** Jedes unsaubere Tile anklicken (optional Notiz eintragen) → **„Report kopieren“** liefert eine fertige Markdown-Liste mit `#idx`, `layer`, `(tx,ty)`, `mode`, `cad`, `ph` und `slot_off`.

---

## 5. Einpflegen, Bauen & auf der A6000 testen

1. **Sprite austauschen:** Datei in `assets/` überschreiben → neu bauen (weil Sprites via `incbin` in `main.o` / `enemies.o` eingebunden sind).
2. **Hintergrund/Titel/Musik austauschen:** `assets/parallax1.bin`, `assets/title.raw`, `assets/bgm.mp3` aktualisieren und nach `RAM:` kopieren (bei `bgm.mp3` optional Cover entfernen: `ffmpeg -i in.mp3 -vn -c:a copy assets/bgm.mp3`).
3. **Bauen (WSL):**
   ```bash
   cd /home/papa/Vampire_V4/ApolloCrossDev/Projects/V4_TileShooter && make
   ```
   Muss mit **0 Fehlern** durchlaufen (`vasmm68k_mot -quiet -m68080 -Fhunk` + `vlink`).
4. **Auf A6000 (`192.168.178.51`) testen:**
   ```bash
   /home/papa/.local/bin/acp V4_TileShooter 192.168.178.51:RAM:V4_TileShooter
   /home/papa/.local/bin/acp assets/parallax1.bin 192.168.178.51:RAM:parallax1.bin
   /home/papa/.local/bin/acp assets/title.raw 192.168.178.51:RAM:title.raw
   /home/papa/.local/bin/acp assets/bgm.mp3 192.168.178.51:RAM:bgm.mp3
   /home/papa/.local/bin/ash 192.168.178.51 'Protect RAM:V4_TileShooter +rwed'
   /home/papa/.local/bin/ash 192.168.178.51 'Stack 65536'
   /home/papa/.local/bin/ash 192.168.178.51 'Run >NIL: <NIL: RAM:V4_TileShooter'
   ```
   *(Hinweis: AmigaShell unterstützt **kein `&&`** — Befehle getrennt senden!)*
5. **Demo-Archiv aktualisieren:** Neue Dateien nach `release/V4_TileShooter_Demo/` kopieren und `release/V4_TileShooter_Demo.zip` neu packen.

---

## 6. Kurz-Checkliste gegen typische Fehler

- [ ] **Kein Magenta-Halo:** harte Kante `alpha < 128 → (255,0,255)` für `BlitKey24`.
- [ ] **Additive Sprites mit Schwarz (`0,0,0`),** nicht `#FF00FF`.
- [ ] **`cnop 0,64`** vor jedem `incbin` in `.s`-Dateien.
- [ ] **Exakte Dateigröße:** `width × height × 3` Bytes (kein Header!).
- [ ] **Wrap-Kante bei `layer0`/`ceil`/`floor`:** nach `export_parallax_bin.py` im Inspektor prüfen (Delta `0.000`).
- [ ] **`vasm`-Build mit 0 Fehlern** (und keine globalen Labels zwischen einem Funktions-Einstieg und dessen `.local`-Labels!).
