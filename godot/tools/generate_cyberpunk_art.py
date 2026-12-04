#!/usr/bin/env python3
"""Generate original tiling PBR maps for the 3D HackerRoot prototype."""
from pathlib import Path
import math
import random
from PIL import Image, ImageDraw, ImageFilter

ROOT = Path(__file__).resolve().parents[1]
TEXTURES = ROOT / "assets" / "textures"
UI = ROOT / "assets" / "ui"
TEXTURES.mkdir(parents=True, exist_ok=True)
UI.mkdir(parents=True, exist_ok=True)


def build_wet_pavers(seed: int = 901):
    rng = random.Random(seed)
    size = 512
    base = Image.new("RGB", (size, size), "#111a2d")
    rough = Image.new("L", (size, size), 58)
    height = Image.new("L", (size, size), 76)
    draw = ImageDraw.Draw(base)
    rd = ImageDraw.Draw(rough)
    hd = ImageDraw.Draw(height)
    glints = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    gd = ImageDraw.Draw(glints)
    colors = ["#202c45", "#29344f", "#303952", "#1e2a41", "#343852", "#252f4a"]
    # Four broad paving slabs repeat as a seamless section of rain-dark plaza.
    for row in range(4):
        for col in range(4):
            x, y = col * 128, row * 128
            draw.rectangle((x, y, x + 127, y + 127), fill="#0b1324")
            draw.rectangle((x + 5, y + 5, x + 122, y + 122), fill=rng.choice(colors))
            draw.rectangle((x + 9, y + 9, x + 118, y + 118), outline="#43506a", width=1)
            hd.rectangle((x + 4, y + 4, x + 123, y + 123), fill=132)
            hd.rectangle((x + 9, y + 9, x + 118, y + 118), outline=145, width=1)
            for _ in range(6):
                sx = x + rng.randint(15, 112)
                sy = y + rng.randint(14, 113)
                width = rng.randint(8, 42)
                color = rng.choice(["#35435e", "#3a435f", "#273550"])
                draw.line((sx, sy, min(x + 119, sx + width), sy + rng.choice([-2, -1, 0, 1])), fill=color, width=1)
            for _ in range(160):
                px, py = x + rng.randrange(7, 122), y + rng.randrange(7, 122)
                draw.point((px, py), fill=rng.choice(["#394560", "#202b43", "#303b55", "#1b2740"]))
            # Roughness stays low where shallow water gathers and higher on cut stone.
            rd.rectangle((x, y, x + 127, y + 127), fill=66)
            rd.rectangle((x + 5, y + 5, x + 122, y + 122), fill=48)
            # A few puddle pools catch local cyan and violet signage.
            for _ in range(2):
                px = x + rng.randint(15, 90)
                py = y + rng.randint(20, 100)
                pw = rng.randint(24, 65)
                ph = rng.randint(7, 24)
                shape = [(px, py + ph // 2), (px + 7, py), (px + pw - 10, py + 2),
                         (px + pw, py + ph // 2), (px + pw - 7, py + ph - 1), (px + 6, py + ph)]
                gd.polygon(shape, fill=(37, 153, 207, rng.randint(35, 85)))
                gd.line((px + 8, py + 3, px + pw - 12, py + 4), fill=(93, 224, 247, 130), width=1)
                rd.polygon(shape, fill=20)
                hd.polygon(shape, fill=82)
            # Small sign reflections are broken into puddle-length strokes.
            for _ in range(3):
                sx = x + rng.randint(12, 100)
                sy = y + rng.randint(24, 108)
                length = rng.randint(6, 24)
                tint = rng.choice([(37, 194, 242, 130), (207, 67, 206, 120), (255, 163, 73, 105)])
                gd.line((sx, sy, sx + length, sy + rng.choice([-1, 0, 1])), fill=tint, width=rng.choice([1, 2]))
    base = Image.alpha_composite(base.convert("RGBA"), glints).convert("RGB")
    # Tileable rain sheen and tiny dust flecks add material detail without a hard grid.
    overlay = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    od = ImageDraw.Draw(overlay)
    for _ in range(1000):
        x, y = rng.randrange(size), rng.randrange(size)
        color = rng.choice([(120, 177, 205, 35), (164, 105, 182, 25), (20, 32, 55, 28)])
        od.point((x, y), fill=color)
    base = Image.alpha_composite(base.convert("RGBA"), overlay).convert("RGB")
    return base, rough, height


def build_facade(seed: int = 72):
    rng = random.Random(seed)
    size = 512
    base = Image.new("RGB", (size, size), "#10172b")
    rough = Image.new("L", (size, size), 105)
    height = Image.new("L", (size, size), 75)
    d, rd = ImageDraw.Draw(base), ImageDraw.Draw(rough)
    hd = ImageDraw.Draw(height)
    for row in range(8):
        for col in range(8):
            x, y = col * 64, row * 64
            d.rectangle((x, y, x + 63, y + 63), fill="#222d45")
            d.rectangle((x + 3, y + 3, x + 60, y + 60), fill="#35415c")
            d.rectangle((x + 9, y + 9, x + 55, y + 55), fill="#101a30")
            d.rectangle((x + 13, y + 13, x + 51, y + 51), fill="#152843")
            tint = rng.choice(["#173653", "#1b3855", "#292848", "#29324b"])
            d.rectangle((x + 15, y + 15, x + 49, y + 48), fill=tint)
            if rng.random() < 0.43:
                color = rng.choice(["#54d8f3", "#7c70dc", "#ffb75b", "#47dfc9"])
                d.rectangle((x + 17, y + 18, x + 46, y + 44), fill=color)
                d.rectangle((x + 20, y + 21, x + 43, y + 41), fill=rng.choice(["#14273f", "#24344d", "#634569"]))
                d.rectangle((x + 20, y + 21, x + 22, y + 40), fill=color)
                if rng.random() < 0.5:
                    d.line((x + 24, y + 26, x + 40, y + 26), fill="#9defff", width=1)
            else:
                d.rectangle((x + 18, y + 18, x + 46, y + 43), fill="#15263d")
            d.rectangle((x + 3, y + 58, x + 60, y + 62), fill="#0b1222")
            rd.rectangle((x, y, x + 63, y + 63), fill=170)
            rd.rectangle((x + 11, y + 12, x + 53, y + 53), fill=125 if rng.random() < 0.6 else 185)
            hd.rectangle((x + 2, y + 2, x + 61, y + 61), fill=128)
            hd.rectangle((x + 9, y + 9, x + 55, y + 55), fill=82)
            hd.rectangle((x + 13, y + 13, x + 51, y + 51), fill=96)
    return base, rough, height


def normal_from_height(height: Image.Image, strength: float = 2.8):
    source = height.load()
    w, h = height.size
    result = Image.new("RGB", (w, h), (128, 128, 255))
    pixels = result.load()
    for y in range(h):
        y0, y1 = (y - 1) % h, (y + 1) % h
        for x in range(w):
            x0, x1 = (x - 1) % w, (x + 1) % w
            dx = (source[x0, y] - source[x1, y]) * strength
            dy = (source[x, y0] - source[x, y1]) * strength
            nx, ny = int(max(0, min(255, 128 + dx))), int(max(0, min(255, 128 + dy)))
            pixels[x, y] = (nx, ny, 250)
    return result


def build_screen():
    im = Image.new("RGB", (512, 256), "#061329")
    d = ImageDraw.Draw(im)
    d.rectangle((4, 4, 507, 251), outline="#31dfff", width=3)
    d.rectangle((14, 15, 497, 42), fill="#102c53")
    d.line((25, 56, 485, 56), fill="#205a8b", width=1)
    # Dense, intentional data panels read as a real console from the camera.
    for i in range(7):
        x = 22 + i * 67
        d.rectangle((x, 70, x + 56, 221), fill="#0b1e39", outline="#21456d", width=1)
        d.line((x + 7, 85, x + 48, 85), fill="#39d9ec", width=2)
        d.line((x + 7, 97, x + 39, 97), fill="#a04dcc", width=1)
        for row in range(5):
            width = 12 + ((i * 9 + row * 13) % 36)
            d.rectangle((x + 7, 116 + row * 16, x + 7 + width, 119 + row * 16), fill="#267caa")
    for i, h in enumerate((42, 66, 35, 90, 58, 75, 48, 102)):
        x = 28 + i * 24
        d.rectangle((x, 226 - h, x + 9, 226), fill="#28b9ee")
    return im


def build_minimap():
    im = Image.new("RGBA", (256, 256), "#071326")
    d = ImageDraw.Draw(im)
    d.ellipse((6, 6, 249, 249), fill="#0c2139", outline="#58e9ff", width=5)
    # Academy blocks and broad roads, clipped into a round minimap.
    overlay = Image.new("RGBA", im.size, (0, 0, 0, 0))
    od = ImageDraw.Draw(overlay)
    for box, color in [((32, 28, 88, 67), "#27405c"), ((165, 30, 220, 71), "#30334e"),
                       ((28, 157, 82, 218), "#2c3e59"), ((170, 166, 221, 218), "#2a415f")]:
        od.rounded_rectangle(box, 7, fill=color, outline="#596e88", width=2)
    od.rectangle((108, 18, 145, 239), fill="#1a3554")
    od.rectangle((18, 102, 238, 142), fill="#1a3554")
    for x in (107, 125, 145):
        od.line((x, 16, x, 240), fill="#31a7c7", width=2)
    for y in (102, 122, 142):
        od.line((17, y, 239, y), fill="#31a7c7", width=2)
    od.rectangle((104, 34, 151, 68), fill="#8a4e9e", outline="#d15fe5", width=2)
    od.rectangle((99, 179, 154, 211), fill="#136a82", outline="#5aeaff", width=2)
    od.line((126, 193, 130, 136, 119, 112, 128, 49), fill="#ffd351", width=4)
    od.ellipse((115, 184, 141, 210), fill="#ffd351", outline="#fff3b0", width=3)
    od.ellipse((122, 191, 134, 203), fill="#142a46")
    od.polygon([(128, 32), (142, 47), (128, 62), (114, 47)], fill="#ffc62e", outline="#fff1a0")
    im = Image.alpha_composite(im, overlay)
    return im


def main():
    asphalt, rough, height = build_wet_pavers()
    asphalt.save(TEXTURES / "wet_pavers_albedo.png")
    rough.save(TEXTURES / "wet_pavers_roughness.png")
    normal_from_height(height, 1.25).save(TEXTURES / "wet_pavers_normal.png")
    facade, facade_rough, facade_height = build_facade()
    facade.save(TEXTURES / "academy_facade_albedo.png")
    facade_rough.save(TEXTURES / "academy_facade_roughness.png")
    normal_from_height(facade_height, 2.0).save(TEXTURES / "academy_facade_normal.png")
    build_screen().save(TEXTURES / "hologram_screen.png")
    build_minimap().save(UI / "plaza_minimap.png")
    print("Generated original 3D PBR textures: wet plaza, academy facade, holo screen, and circular minimap.")


if __name__ == "__main__":
    main()
