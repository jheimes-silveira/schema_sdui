"""Gera as ilustrações do e-commerce da tela de Eventos.

Uso (na pasta example/):
    python tool/generate_product_assets.py

Por que existe: a geração de imagem por IA depende de billing/provedor externo.
Estas ilustrações flat são desenhadas localmente com Pillow (supersampling para
antialiasing), ficam versionadas em assets/ e mantêm a tela bonita e offline.
"""

from __future__ import annotations

import os

from PIL import Image, ImageDraw, ImageFilter

W = 800
S = 3  # supersampling
CANVAS = W * S
OUT_ROOT = os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), "assets")


# ---------------------------------------------------------------------------
# Helpers
# ---------------------------------------------------------------------------

def gradient(size: tuple[int, int], top: tuple[int, int, int], bottom: tuple[int, int, int]) -> Image.Image:
    w, h = size
    strip = Image.new("RGB", (1, h))
    px = strip.load()
    for y in range(h):
        t = y / max(1, h - 1)
        px[0, y] = tuple(int(top[i] + (bottom[i] - top[i]) * t) for i in range(3))
    return strip.resize((w, h), Image.NEAREST)


def rrect(d: ImageDraw.ImageDraw, box, radius, fill, outline=None, width=1):
    d.rounded_rectangle(
        [box[0] * S, box[1] * S, box[2] * S, box[3] * S],
        radius=radius * S,
        fill=fill,
        outline=outline,
        width=max(1, width * S),
    )


def ellipse(d: ImageDraw.ImageDraw, box, fill, outline=None, width=1):
    d.ellipse(
        [box[0] * S, box[1] * S, box[2] * S, box[3] * S],
        fill=fill,
        outline=outline,
        width=max(1, width * S),
    )


def polygon(d: ImageDraw.ImageDraw, points, fill, outline=None, width=1):
    pts = [(x * S, y * S) for x, y in points]
    d.polygon(pts, fill=fill, outline=outline, width=max(1, width * S))


def line(d: ImageDraw.ImageDraw, points, fill, width=1, joint="curve"):
    pts = [(x * S, y * S) for x, y in points]
    d.line(pts, fill=fill, width=max(1, width * S), joint=joint)


def arc(d: ImageDraw.ImageDraw, box, start, end, fill, width=1):
    d.arc(
        [box[0] * S, box[1] * S, box[2] * S, box[3] * S],
        start=start,
        end=end,
        fill=fill,
        width=max(1, width * S),
    )


def soft_shadow(size: int, draw_fn, blur: int = 26, dy: int = 26, alpha: int = 80) -> Image.Image:
    layer = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    draw_fn(ImageDraw.Draw(layer))
    layer = layer.filter(ImageFilter.GaussianBlur(blur * S / 3))
    shifted = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    shifted.paste(layer, (0, dy * S))
    # reduz alfa do shadow
    r, g, b, a = shifted.split()
    a = a.point(lambda v: int(v * alpha / 255))
    return Image.merge("RGBA", (r, g, b, a))


def compose(name: str, bg_top, bg_bottom, painter, shadow_fn=None, shadow_kwargs=None):
    bg = gradient((CANVAS, CANVAS), bg_top, bg_bottom).convert("RGBA")
    if shadow_fn is not None:
        bg.alpha_composite(soft_shadow(CANVAS, shadow_fn, **(shadow_kwargs or {})))
    layer = Image.new("RGBA", (CANVAS, CANVAS), (0, 0, 0, 0))
    painter(ImageDraw.Draw(layer))
    bg.alpha_composite(layer)
    out = bg.convert("RGB").resize((W, W), Image.LANCZOS)
    path = os.path.join(OUT_ROOT, name)
    os.makedirs(os.path.dirname(path), exist_ok=True)
    out.save(path, "PNG", optimize=True)
    print("gerado:", path)


# ---------------------------------------------------------------------------
# Produtos
# ---------------------------------------------------------------------------

def draw_headphones(d):
    # arco da cabeça
    arc(d, (160, 150, 640, 560), 180, 360, (38, 38, 44, 255), width=46)
    arc(d, (190, 185, 610, 535), 180, 360, (92, 92, 108, 255), width=12)
    # conchas
    rrect(d, (140, 380, 280, 585), 52, (38, 38, 44, 255))
    rrect(d, (520, 380, 660, 585), 52, (38, 38, 44, 255))
    rrect(d, (168, 405, 252, 560), 34, (70, 70, 84, 255))
    rrect(d, (548, 405, 632, 560), 34, (70, 70, 84, 255))
    ellipse(d, (182, 430, 238, 520), (170, 170, 190, 255))
    ellipse(d, (562, 430, 618, 520), (170, 170, 190, 255))
    # brilho
    arc(d, (185, 185, 440, 420), 200, 280, (255, 255, 255, 90), width=10)


def draw_watch(d):
    # pulseiras
    rrect(d, (330, 100, 470, 320), 50, (40, 44, 52, 255))
    rrect(d, (330, 480, 470, 700), 50, (40, 44, 52, 255))
    line(d, [(352, 150), (352, 290)], (70, 74, 84, 255), width=8)
    line(d, [(448, 510), (448, 650)], (70, 74, 84, 255), width=8)
    # corpo
    rrect(d, (272, 258, 528, 542), 78, (28, 30, 36, 255))
    rrect(d, (300, 286, 500, 514), 56, (12, 16, 24, 255))
    # tela
    d.rounded_rectangle(
        [312 * S, 298 * S, 488 * S, 502 * S],
        radius=44 * S,
        fill=(58, 110, 240, 255),
    )
    d.rounded_rectangle(
        [312 * S, 298 * S, 488 * S, 400 * S],
        radius=44 * S,
        fill=(92, 150, 255, 255),
    )
    # ponteiros
    line(d, [(400, 400), (400, 340)], (255, 255, 255, 255), width=10)
    line(d, [(400, 400), (452, 428)], (255, 255, 255, 255), width=8)
    ellipse(d, (390, 390, 410, 410), (255, 255, 255, 255))
    # coroa
    rrect(d, (528, 360, 552, 440), 12, (90, 94, 104, 255))


def draw_sneaker(d):
    # solado
    rrect(d, (130, 520, 670, 610), 45, (250, 250, 252, 255))
    rrect(d, (130, 585, 670, 612), 26, (222, 224, 230, 255))
    # cabedal
    polygon(
        d,
        [(170, 560), (210, 420), (280, 360), (360, 380), (430, 450), (560, 480), (650, 520), (650, 560)],
        (245, 96, 90, 255),
    )
    ellipse(d, (150, 470, 300, 570), (245, 96, 90, 255))
    # bico
    ellipse(d, (140, 500, 260, 580), (255, 255, 255, 255))
    # cadarços
    for i in range(4):
        x = 300 + i * 42
        line(d, [(x, 400 + i * 18), (x + 30, 392 + i * 18)], (255, 255, 255, 255), width=8)
    # faixa lateral
    line(d, [(250, 520), (560, 500)], (255, 255, 255, 235), width=16)
    # detalhe de calcanhar
    rrect(d, (590, 470, 650, 560), 24, (200, 60, 60, 255))


def draw_backpack(d):
    # alças
    arc(d, (300, 120, 500, 300), 180, 360, (72, 84, 58, 255), width=26)
    # corpo
    rrect(d, (238, 210, 562, 640), 70, (104, 118, 78, 255))
    rrect(d, (238, 210, 562, 300), 70, (120, 134, 92, 255))
    # bolso frontal
    rrect(d, (296, 400, 504, 610), 46, (92, 106, 68, 255))
    line(d, [(320, 430), (480, 430)], (60, 70, 44, 255), width=8)
    rrect(d, (386, 416, 414, 448), 8, (210, 200, 150, 255))
    # zíper superior
    line(d, [(290, 340), (510, 340)], (60, 70, 44, 255), width=6)
    rrect(d, (494, 328, 522, 356), 8, (210, 200, 150, 255))
    # costura
    arc(d, (270, 240, 530, 500), 200, 340, (80, 92, 56, 255), width=5)


def draw_camera(d):
    # corpo
    rrect(d, (160, 300, 640, 580), 46, (34, 36, 44, 255))
    # grip
    rrect(d, (160, 300, 260, 580), 46, (52, 54, 64, 255))
    # topo
    rrect(d, (300, 250, 430, 320), 18, (34, 36, 44, 255))
    rrect(d, (470, 268, 530, 310), 12, (220, 224, 232, 255))
    # lente
    ellipse(d, (280, 330, 560, 610), (196, 200, 210, 255))
    ellipse(d, (310, 360, 530, 580), (22, 24, 30, 255))
    ellipse(d, (346, 396, 494, 544), (44, 70, 120, 255))
    ellipse(d, (366, 416, 446, 496), (70, 110, 190, 255))
    ellipse(d, (384, 430, 420, 466), (200, 225, 255, 255))
    # flash
    rrect(d, (560, 330, 616, 372), 10, (240, 220, 150, 255))


def draw_speaker(d):
    rrect(d, (300, 190, 500, 630), 92, (72, 74, 82, 255))
    ellipse(d, (300, 168, 500, 232), (92, 94, 104, 255))
    ellipse(d, (316, 180, 484, 220), (60, 62, 70, 255))
    # malha
    for row in range(10):
        for col in range(6):
            x = 330 + col * 28
            y = 280 + row * 30
            ellipse(d, (x, y, x + 10, y + 10), (54, 56, 64, 255))
    # controles
    ellipse(d, (360, 540, 400, 580), (200, 202, 210, 255))
    ellipse(d, (410, 540, 440, 580), (200, 202, 210, 255))
    ellipse(d, (450, 548, 472, 570), (140, 220, 160, 255))


PRODUCTS = [
    ("products/headphones.png", (238, 232, 255), (206, 196, 250), draw_headphones,
     lambda d: rrect(d, (140, 520, 660, 600), 40, (30, 30, 40, 255))),
    ("products/smartwatch.png", (224, 255, 242), (182, 236, 214), draw_watch,
     lambda d: rrect(d, (300, 250, 500, 550), 70, (30, 30, 40, 255))),
    ("products/sneakers.png", (255, 238, 226), (250, 206, 180), draw_sneaker,
     lambda d: rrect(d, (140, 520, 660, 600), 45, (30, 30, 40, 255))),
    ("products/backpack.png", (255, 249, 228), (240, 226, 186), draw_backpack,
     lambda d: rrect(d, (240, 220, 560, 630), 70, (30, 30, 40, 255))),
    ("products/camera.png", (226, 240, 255), (186, 214, 246), draw_camera,
     lambda d: rrect(d, (160, 310, 640, 580), 46, (30, 30, 40, 255))),
    ("products/speaker.png", (255, 247, 214), (244, 226, 160), draw_speaker,
     lambda d: rrect(d, (300, 200, 500, 630), 92, (30, 30, 40, 255))),
]


def draw_hero(d: ImageDraw.ImageDraw):
    # Coordenadas cruas (o banner não usa o supersampling dos produtos).
    d.ellipse((-120, 180, 380, 680), fill=(255, 255, 255, 28))
    d.ellipse((1040, -160, 1560, 360), fill=(255, 255, 255, 22))
    d.ellipse((1180, 520, 1700, 1040), fill=(255, 255, 255, 18))
    # sacola de compras
    d.rounded_rectangle((1080, 330, 1420, 690), radius=42, fill=(255, 255, 255, 56))
    d.arc((1140, 236, 1360, 436), start=180, end=360, fill=(255, 255, 255, 90), width=24)
    d.rounded_rectangle((1120, 300, 1380, 330), radius=15, fill=(255, 255, 255, 60))
    # estrelinhas
    for x, y, r in [(960, 220, 12), (1500, 280, 9), (1000, 740, 8), (1460, 720, 13), (860, 520, 6)]:
        d.polygon(
            [(x, y - r * 2), (x + r, y - r), (x + r * 2, y), (x + r, y + r),
             (x, y + r * 2), (x - r, y + r), (x - r * 2, y), (x - r, y - r)],
            fill=(255, 255, 255, 100),
        )


def main():
    for name, top, bottom, painter, shadow in PRODUCTS:
        compose(name, top, bottom, painter, shadow_fn=shadow,
                shadow_kwargs={"blur": 30, "dy": 26, "alpha": 90})

    # banner do herói (16:9)
    w, h = 1600, 900
    bg = gradient((w, h), (76, 70, 190), (150, 70, 200)).convert("RGBA")
    layer = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    draw_hero(ImageDraw.Draw(layer))
    bg.alpha_composite(layer)
    path = os.path.join(OUT_ROOT, "banners", "hero.png")
    os.makedirs(os.path.dirname(path), exist_ok=True)
    bg.convert("RGB").save(path, "PNG", optimize=True)
    print("gerado:", path)


if __name__ == "__main__":
    main()
