import os
import subprocess
from PIL import Image, ImageDraw, ImageFont

PROJ = "/home/papa/Vampire_V4/ApolloCrossDev/Projects/V4_TileShooter"
FIN = os.path.join(PROJ, "assets", "finale")
FFMPEG = "/home/papa/.local/bin/ffmpeg"

# Create 1280x720 end card: STAGE 2 CLEAR / TO BE CONTINUED...
end_path = os.path.join(FIN, "_endcard.jpg")
im = Image.new("RGB", (1280, 720), (0, 0, 0))
dr = ImageDraw.Draw(im)
try:
    f1 = ImageFont.truetype("/usr/share/fonts/truetype/dejavu/DejaVuSansMono-Bold.ttf", 56)
    f2 = ImageFont.truetype("/usr/share/fonts/truetype/dejavu/DejaVuSansMono.ttf", 28)
except Exception:
    f1 = ImageFont.load_default()
    f2 = ImageFont.load_default()

dr.text((640, 330), "STAGE 2 CLEAR", fill=(255, 184, 77), font=f1, anchor="mm")
dr.text((640, 395), "TO BE CONTINUED...", fill=(230, 237, 243), font=f2, anchor="mm")
im.save(end_path, format="JPEG", quality=92)

# Build ffmpeg concat list (exact durations matching HTML viewer)
list_path = os.path.join(FIN, "_concat.txt")
lines = [
    f"file '{FIN}/swallow_f00.jpg'", "duration 0.90",
    f"file '{FIN}/swallow_f01.jpg'", "duration 0.90",
    f"file '{FIN}/swallow_f02.jpg'", "duration 1.30",
    f"file '{FIN}/swallow_f03.jpg'", "duration 0.65",
]
for i in range(25):
    lines.append(f"file '{FIN}/throat_f{i:02d}.jpg'")
    lines.append("duration 0.08")
lines.append(f"file '{end_path}'")
lines.append("duration 2.00")
# ffmpeg concat demuxer requires last file repeated once without duration
lines.append(f"file '{end_path}'")
with open(list_path, "w") as f:
    f.write("\n".join(lines) + "\n")

out_mp4 = os.path.join(FIN, "stage2_boss_finale.mp4")
burp_wav = os.path.join(PROJ, "assets", "sfx_burp.wav")

# Sync sfx_burp.wav at t = 3100 ms (exact moment jaws snap shut!)
cmd = [
    FFMPEG, "-y",
    "-f", "concat", "-safe", "0", "-i", list_path,
    "-i", burp_wav,
    "-filter_complex", "[1:a]adelay=3100|3100,apad[a]",
    "-map", "0:v", "-map", "[a]",
    "-r", "25",
    "-c:v", "libx264", "-preset", "medium", "-crf", "20", "-pix_fmt", "yuv420p",
    "-c:a", "aac", "-b:a", "192k",
    "-shortest",
    "-movflags", "+faststart",
    out_mp4,
]
subprocess.run(cmd, check=True)
os.remove(list_path)
os.remove(end_path)
print(f"Wrote {out_mp4} ({os.path.getsize(out_mp4):,} bytes)")
