"""Monta um GIF de demonstração a partir de frames PNG/JPEG ordenados."""

import glob
import os
import sys

from PIL import Image

frames_dir, out_path = sys.argv[1], sys.argv[2]
width = int(sys.argv[3]) if len(sys.argv) > 3 else 480
frame_ms = int(sys.argv[4]) if len(sys.argv) > 4 else 350
colors = int(sys.argv[5]) if len(sys.argv) > 5 else 128

files = sorted(glob.glob(os.path.join(frames_dir, '*.*')))
images = []
for path in files:
    image = Image.open(path).convert('RGB')
    height = round(image.height * width / image.width)
    images.append(image.resize((width, height), Image.LANCZOS))

if not images:
    raise SystemExit('Nenhum frame encontrado em ' + frames_dir)

paletted = [
    image.quantize(colors=colors, method=Image.Quantize.MEDIANCUT) for image in images
]
paletted[0].save(
    out_path,
    save_all=True,
    append_images=paletted[1:],
    duration=frame_ms,
    loop=0,
    optimize=True,
)
print('GIF salvo em', out_path, 'com', len(paletted), 'frames')
