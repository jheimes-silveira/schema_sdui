"""Monta um GIF de demonstração a partir de frames PNG/JPEG ordenados."""

from __future__ import annotations

import glob
import os
import sys

from PIL import Image, ImageDraw, ImageFont


def _overlay_live_demo_banner(image: Image.Image, url: str) -> Image.Image:
    """Faixa no topo do primeiro frame (recomendação G0 da auditoria de docs)."""
    base = image.convert("RGBA")
    w, h = base.size
    bar_h = max(32, h // 12)
    pad = max(10, w // 48)
    label = f"Demo: {url}"

    banner = Image.new("RGBA", (w, bar_h), (30, 27, 75, 215))
    draw = ImageDraw.Draw(banner)
    try:
        font = ImageFont.truetype("segoeui.ttf", max(14, w // 34))
    except OSError:
        font = ImageFont.load_default()
    draw.text((pad, max(4, (bar_h - 16) // 2)), label, fill=(237, 233, 254), font=font)

    out = Image.new("RGBA", base.size)
    out.paste(base, (0, 0))
    out.paste(banner, (0, 0), banner)
    return out.convert("RGB")


frames_dir, out_path = sys.argv[1], sys.argv[2]
width = int(sys.argv[3]) if len(sys.argv) > 3 else 480
frame_ms = int(sys.argv[4]) if len(sys.argv) > 4 else 350
colors = int(sys.argv[5]) if len(sys.argv) > 5 else 128
if len(sys.argv) > 6:
    demo_url = sys.argv[6]
else:
    demo_url = os.environ.get("SDUI_DEMO_URL", "schema-sdui-demo.web.app")
if demo_url in ("", "-", "none"):
    demo_url = None

files = sorted(glob.glob(os.path.join(frames_dir, "*.*")))
images = []
for index, path in enumerate(files):
    image = Image.open(path).convert("RGB")
    height = round(image.height * width / image.width)
    resized = image.resize((width, height), Image.LANCZOS)
    if index == 0 and demo_url:
        resized = _overlay_live_demo_banner(resized, demo_url)
    images.append(resized)

if not images:
    raise SystemExit("Nenhum frame encontrado em " + frames_dir)

# Pillow omite frames pixel-idênticos no GIF; marca índice no canto antes do quantize.
for index, image in enumerate(images):
    px = image.load()
    r, g, b = px[0, 0]
    px[0, 0] = (r, g, (b + index) % 256)

paletted = [
    image.quantize(colors=colors, method=Image.Quantize.MEDIANCUT) for image in images
]

# optimize=False: evita outras fusões agressivas entre quadros.
paletted[0].save(
    out_path,
    save_all=True,
    append_images=paletted[1:],
    duration=frame_ms,
    loop=0,
    optimize=False,
)
print("GIF salvo em", out_path, "com", len(paletted), "frames")