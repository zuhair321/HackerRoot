#!/usr/bin/env python3
"""Create original HackerRoot pixel-art assets from deterministic Pillow drawing."""
from pathlib import Path
from PIL import Image, ImageDraw
import random

ROOT = Path(__file__).resolve().parents[1]
ASSETS = ROOT / "assets"
SPRITES = ASSETS / "sprites"
TILES = ASSETS / "tiles"
FOLIAGE = ASSETS / "foliage"
UI = ASSETS / "ui"
for folder in (SPRITES, TILES, FOLIAGE, UI):
    folder.mkdir(parents=True, exist_ok=True)

INK = "#20212d"
OUTLINE = "#171a27"
HOOD_DARK = "#303344"
HOOD = "#596078"
HOOD_LIGHT = "#8790a2"
TEAL_DARK = "#176d70"
TEAL = "#39b9ad"
TEAL_LIGHT = "#7de0ca"
GLOW = "#c4ff82"
SKIN = "#cb8e72"
SKIN_LIGHT = "#efbd91"
PANTS = "#394252"
BOOT = "#202c3b"
METAL = "#b9c4bd"


def rect(draw, box, color, outline=None):
    draw.rectangle(box, fill=color, outline=outline)


def draw_operator(direction: int, pose: int) -> Image.Image:
    """32x48 sprite; directions: north, west, south, east; poses: 4 walk + 2 idle."""
    im = Image.new("RGBA", (32, 48), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    walking = pose < 4
    phase = pose if walking else (0 if pose == 4 else 2)
    breath = (0 if pose == 4 else -1) if not walking else 0
    leg_a = [0, 2, 0, -2][phase] if walking else 0
    leg_b = -leg_a
    bob = 1 if walking and phase in (1, 3) else (breath if not walking else 0)

    # Soft two-pixel cast shadow is part of the sprite silhouette for the
    # consistent pixel read; the 3D sprite also receives real world shadows.
    d.ellipse((7, 42, 25, 46), fill=(18, 24, 33, 105))

    # Facing side profiles use a deliberately asymmetric silhouette.
    if direction in (1, 3):
        facing_right = direction == 3
        sign = 1 if facing_right else -1
        # Far leg and boot.
        d.polygon([(13, 32+bob), (20, 32+bob), (20+leg_b, 40+bob),
                   (24+leg_b, 42+bob), (23+leg_b, 44+bob), (14+leg_b, 44+bob),
                   (12, 39+bob)], fill=PANTS, outline=OUTLINE)
        rect(d, (14+leg_b, 41+bob, 23+leg_b, 44+bob), BOOT, OUTLINE)
        # Hoodie back and front edge.
        d.polygon([(11, 19+bob), (18, 17+bob), (23, 20+bob), (22, 31+bob),
                   (20, 35+bob), (10, 33+bob), (9, 25+bob)], fill=TEAL_DARK, outline=OUTLINE)
        d.polygon([(14, 20+bob), (19, 20+bob), (21, 25+bob), (19, 32+bob),
                   (12, 31+bob), (11, 24+bob)], fill=TEAL, outline=TEAL_LIGHT)
        # Near arm with cuff, elbow seam and signal band.
        d.polygon([(10, 21+bob), (14, 22+bob), (12, 28+bob), (10, 32+bob),
                   (7, 31+bob), (8, 26+bob)], fill=HOOD, outline=OUTLINE)
        rect(d, (7, 30+bob, 11, 33+bob), METAL, OUTLINE)
        # Profile head, hood crest and a cyan lens over the eye.
        d.polygon([(12, 6+bob), (20, 5+bob), (24, 9+bob), (23, 15+bob),
                   (19, 19+bob), (13, 16+bob), (10, 11+bob)], fill=SKIN, outline=OUTLINE)
        d.polygon([(10, 11+bob), (11, 6+bob), (16, 3+bob), (22, 5+bob),
                   (25, 9+bob), (22, 12+bob), (18, 9+bob), (13, 12+bob)], fill=HOOD, outline=OUTLINE)
        visor_x = 19 if facing_right else 11
        rect(d, (visor_x, 10+bob, visor_x+4, 12+bob), "#58e6df", OUTLINE)
        rect(d, (visor_x+1, 10+bob, visor_x+2, 10+bob), "#e5fff0")
        d.line((14, 17+bob, 20, 17+bob), fill=SKIN_LIGHT, width=1)
        # Chest harness and belt pouch.
        d.line((13, 22+bob, 19, 28+bob), fill=METAL, width=1)
        rect(d, (16, 29+bob, 20, 32+bob), HOOD_DARK, OUTLINE)
        rect(d, (17, 30+bob, 18, 30+bob), GLOW)
        # Far leg and boot.
        d.polygon([(12, 32+bob), (19, 32+bob), (18+leg_a, 40+bob),
                   (14+leg_a, 42+bob), (13+leg_a, 44+bob), (5+leg_a, 44+bob),
                   (7, 41+bob)], fill=HOOD_DARK, outline=OUTLINE)
        rect(d, (5+leg_a, 42+bob, 14+leg_a, 44+bob), BOOT, OUTLINE)
        rect(d, (6+leg_a, 42+bob, 10+leg_a, 42+bob), GLOW)
        return im

    # Front/back: two independently animated legs with shaped knees and boots.
    for offset, swing, color in ((-4, leg_a, HOOD_DARK), (4, leg_b, PANTS)):
        x = 16 + offset
        d.polygon([(x-3, 31+bob), (x+3, 31+bob), (x+3+swing, 39+bob),
                   (x+5+swing, 41+bob), (x+4+swing, 44+bob),
                   (x-5+swing, 44+bob), (x-4+swing, 41+bob)], fill=color, outline=OUTLINE)
        rect(d, (x-4+swing, 41+bob, x+4+swing, 44+bob), BOOT, OUTLINE)
        rect(d, (x-2+swing, 42+bob, x+1+swing, 42+bob), GLOW)

    # Pack straps and torso shape differ by facing to avoid a flat tile-like look.
    if direction == 0:  # away from camera: hood + rucksack
        d.polygon([(10, 19+bob), (22, 19+bob), (26, 23+bob), (24, 33+bob),
                   (8, 33+bob), (6, 23+bob)], fill=HOOD_DARK, outline=OUTLINE)
        d.polygon([(12, 20+bob), (20, 20+bob), (23, 24+bob), (21, 31+bob),
                   (10, 31+bob), (9, 24+bob)], fill=TEAL_DARK, outline=TEAL_LIGHT)
        # Backpack is a multi-faceted shape with top flap, side pocket and straps.
        d.polygon([(8, 21+bob), (11, 19+bob), (13, 22+bob), (12, 31+bob),
                   (8, 30+bob), (6, 25+bob)], fill=HOOD, outline=OUTLINE)
        d.polygon([(19, 20+bob), (23, 21+bob), (25, 25+bob), (23, 30+bob),
                   (19, 31+bob)], fill=HOOD, outline=OUTLINE)
        rect(d, (8, 23+bob, 11, 27+bob), TEAL, OUTLINE)
        rect(d, (9, 24+bob, 10, 24+bob), TEAL_LIGHT)
        d.line((13, 21+bob, 12, 30+bob), fill=METAL, width=1)
        d.line((19, 21+bob, 20, 30+bob), fill=METAL, width=1)
        rect(d, (12, 29+bob, 20, 32+bob), HOOD_DARK, OUTLINE)
        rect(d, (14, 30+bob, 18, 30+bob), GLOW)
        d.polygon([(8,20+bob),(12,20+bob),(11,27+bob),(8,32+bob),(5,31+bob),(6,25+bob)],fill=HOOD,outline=OUTLINE)
        d.polygon([(23,20+bob),(26,23+bob),(27,29+bob),(24,32+bob),(21,27+bob),(20,22+bob)],fill=HOOD,outline=OUTLINE)
        rect(d,(5,30+bob,9,33+bob),TEAL_DARK,OUTLINE)
        rect(d,(23,30+bob,27,33+bob),TEAL_DARK,OUTLINE)
        # Hood silhouette and headset cable.
        d.polygon([(9, 12+bob), (8, 7+bob), (11, 4+bob), (20, 4+bob),
                   (24, 8+bob), (22, 15+bob), (19, 19+bob), (12, 18+bob)], fill=HOOD, outline=OUTLINE)
        d.polygon([(11, 9+bob), (13, 6+bob), (20, 6+bob), (22, 10+bob),
                   (19, 16+bob), (13, 16+bob)], fill=HOOD_DARK)
        rect(d, (7, 10+bob, 9, 14+bob), "#53ded6", OUTLINE)
        rect(d, (9, 10+bob, 10, 12+bob), GLOW)
        d.line((9, 14+bob, 7, 18+bob, 8, 21+bob), fill="#4bd4cb", width=1)
    else:  # toward camera: eyes, visor and layered jacket front
        d.polygon([(10, 19+bob), (22, 19+bob), (26, 23+bob), (24, 32+bob),
                   (21, 35+bob), (11, 35+bob), (8, 32+bob), (6, 23+bob)], fill=TEAL_DARK, outline=OUTLINE)
        d.polygon([(12, 20+bob), (20, 20+bob), (23, 24+bob), (21, 31+bob),
                   (11, 31+bob), (9, 24+bob)], fill=TEAL, outline=TEAL_LIGHT)
        # Hood trim, shoulders and a diagonal harness give the torso shape.
        d.polygon([(8, 20+bob), (13, 18+bob), (16, 21+bob), (12, 24+bob),
                   (7, 23+bob)], fill=HOOD, outline=OUTLINE)
        d.polygon([(24, 20+bob), (20, 18+bob), (16, 21+bob), (21, 24+bob),
                   (26, 23+bob)], fill=HOOD, outline=OUTLINE)
        d.line((12, 21+bob, 19, 29+bob), fill=METAL, width=1)
        d.line((10, 27+bob, 22, 27+bob), fill=TEAL_LIGHT, width=1)
        rect(d, (17, 28+bob, 22, 32+bob), HOOD_DARK, OUTLINE)
        rect(d, (18, 29+bob, 20, 30+bob), GLOW)
        d.polygon([(8,20+bob),(12,19+bob),(13,25+bob),(10,32+bob),(6,31+bob),(5,26+bob)],fill=TEAL_DARK,outline=OUTLINE)
        d.polygon([(23,19+bob),(26,21+bob),(28,27+bob),(25,32+bob),(21,25+bob)],fill=TEAL_DARK,outline=OUTLINE)
        rect(d,(5,30+bob,10,33+bob),HOOD,OUTLINE)
        rect(d,(23,30+bob,28,33+bob),HOOD,OUTLINE)
        rect(d,(6,31+bob,8,31+bob),TEAL_LIGHT)
        rect(d,(24,31+bob,26,31+bob),TEAL_LIGHT)
        d.polygon([(9, 6+bob), (12, 3+bob), (21, 3+bob), (24, 7+bob),
                   (23, 15+bob), (19, 19+bob), (12, 18+bob), (8, 14+bob)], fill=HOOD, outline=OUTLINE)
        d.polygon([(11, 7+bob), (14, 5+bob), (20, 5+bob), (22, 8+bob),
                   (21, 11+bob), (11, 11+bob)], fill=SKIN, outline=OUTLINE)
        # Broad visor has a bright rim, dark lens and split reflective pixels.
        d.polygon([(8, 9+bob), (23, 9+bob), (24, 13+bob), (20, 16+bob),
                   (11, 15+bob), (8, 12+bob)], fill=TEAL_DARK, outline=OUTLINE)
        d.polygon([(10, 10+bob), (22, 10+bob), (21, 13+bob), (12, 13+bob)], fill="#3bd9d2")
        rect(d, (11, 10+bob, 14, 10+bob), "#e2fff2")
        rect(d, (17, 11+bob, 20, 11+bob), "#8ef6df")
        d.line((13, 16+bob, 19, 17+bob), fill=SKIN_LIGHT, width=1)
        d.line((8, 23+bob, 5, 29+bob, 7, 33+bob), fill=TEAL_LIGHT, width=1)

    # Hood toggles, zipper teeth and seam pixels are custom-drawn per pose.
    d.line((16, 20+bob, 16, 26+bob), fill=HOOD_LIGHT, width=1)
    rect(d, (15, 24+bob, 17, 25+bob), GLOW)
    for sy in (28, 30):
        rect(d, (12, sy+bob, 13, sy+bob), "#a1e0cc")
    return im


def save_sprite_sheet():
    sheet = Image.new("RGBA", (32 * 6, 48 * 4), (0, 0, 0, 0))
    for direction in range(4):
        for pose in range(6):
            sheet.alpha_composite(draw_operator(direction, pose), (pose * 32, direction * 48))
    sheet.save(SPRITES / "operator_sheet.png", optimize=False)


def draw_mara(direction: int, pose: int) -> Image.Image:
    """Original mentor silhouette: long signal coat, swept hair and headset."""
    im = Image.new("RGBA", (32, 48), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    phase = pose if pose < 4 else (0 if pose == 4 else 2)
    swing = [0, 2, 0, -2][phase] if pose < 4 else 0
    bob = 1 if pose < 4 and phase in (1, 3) else (-1 if pose == 5 else 0)
    d.ellipse((7,42,25,46), fill=(8,12,24,120))
    if direction in (1,3):
        s = 1 if direction == 3 else -1
        d.polygon([(13,32+bob),(20,32+bob),(20+swing,40+bob),(24+swing,43+bob),(22+swing,45+bob),(12+swing,44+bob)], fill="#353348", outline="#131728")
        d.polygon([(10,20+bob),(21,19+bob),(24,24+bob),(21,35+bob),(16,38+bob),(9,33+bob)], fill="#46345f", outline="#12172a")
        d.polygon([(12,21+bob),(19,21+bob),(21,27+bob),(17,33+bob),(11,32+bob)], fill="#8a3f91", outline="#d15abd")
        d.line((13,22+bob,18,29+bob), fill="#5ee7dc", width=1)
        d.polygon([(12,6+bob),(20,5+bob),(24,10+bob),(22,16+bob),(18,20+bob),(12,17+bob),(10,11+bob)], fill="#d5a08a", outline="#151a2b")
        d.polygon([(9,12+bob),(10,6+bob),(16,3+bob),(23,6+bob),(25,10+bob),(20,10+bob),(16,8+bob),(12,14+bob)], fill="#553268", outline="#151a2b")
        rect(d,(20 if s>0 else 11,10+bob,23 if s>0 else 14,12+bob),"#56e9e8",INK)
        d.line((11,22+bob,8,29+bob,9,33+bob), fill="#ce56c2", width=2)
    else:
        d.polygon([(11+swing,32+bob),(21+swing,32+bob),(23+swing,43+bob),(13+swing,44+bob),(9+swing,40+bob)], fill="#343449", outline="#141728")
        d.polygon([(8,20+bob),(13,18+bob),(18,19+bob),(24,21+bob),(26,31+bob),(22,39+bob),(10,38+bob),(6,31+bob)], fill="#4a355f", outline="#12172a")
        d.polygon([(12,21+bob),(20,21+bob),(23,27+bob),(20,35+bob),(12,35+bob),(9,28+bob)], fill="#763b82", outline="#d260c4")
        d.polygon([(10,7+bob),(13,4+bob),(21,4+bob),(24,9+bob),(22,16+bob),(18,20+bob),(12,18+bob),(8,13+bob)], fill="#553268", outline="#151a2b")
        if direction == 0:
            d.polygon([(10,10+bob),(13,6+bob),(20,6+bob),(22,11+bob),(20,16+bob),(13,16+bob)], fill="#302440")
        else:
            d.polygon([(11,8+bob),(14,6+bob),(20,6+bob),(21,10+bob),(11,11+bob)], fill="#d5a08a", outline="#151a2b")
            d.polygon([(8,10+bob),(24,10+bob),(24,14+bob),(19,16+bob),(11,15+bob),(8,13+bob)], fill="#204b64", outline="#141728")
            d.line((10,11+bob,15,11+bob), fill="#b7fff0", width=1)
            rect(d,(7,10+bob,9,14+bob),"#5be5df",INK)
        # Long coat split and signal cuff make her silhouette unlike the player.
        d.line((16,21+bob,16,36+bob), fill="#d45bc5", width=1)
        d.polygon([(7,24+bob),(11,22+bob),(12,31+bob),(10,34+bob),(6,31+bob)], fill="#553268", outline="#151a2b")
        d.polygon([(23,22+bob),(27,25+bob),(26,32+bob),(22,34+bob),(20,29+bob)], fill="#553268", outline="#151a2b")
        rect(d,(7,30+bob,11,32+bob),"#51dedb",INK)
        rect(d,(22,30+bob,26,32+bob),"#51dedb",INK)
        rect(d,(14,28+bob,18,31+bob),"#f0b65f",INK)
    d.line((15,22+bob,17,27+bob), fill="#a2fbef", width=1)
    for y in (29,32): rect(d,(15,y+bob,16,y+bob),"#e9a861")
    return im


def save_mara_sheet():
    sheet=Image.new("RGBA",(32*6,48*4),(0,0,0,0))
    for direction in range(4):
        for pose in range(6):
            sheet.alpha_composite(draw_mara(direction,pose),(pose*32,direction*48))
    sheet.save(SPRITES/"mara_sheet.png",optimize=False)


def draw_security(direction: int, pose: int) -> Image.Image:
    """Broad-shouldered access guard with a sealed amber-band helmet."""
    im=Image.new("RGBA",(32,48),(0,0,0,0)); d=ImageDraw.Draw(im)
    step=[0,2,0,-2][pose%4] if pose<4 else 0
    d.ellipse((6,42,26,46),fill=(5,9,20,130))
    for x,delta in ((10,step),(21,-step)):
        d.polygon([(x-3,32),(x+3,32),(x+4+delta,41),(x+5+delta,44),(x-4+delta,44)],fill="#263044",outline="#0d1525")
        d.rectangle((x-4+delta,42,x+4+delta,44),fill="#131c2c",outline="#66718b")
    if direction in (1,3):
        d.polygon([(9,20),(22,19),(25,24),(24,33),(20,36),(9,33),(7,26)],fill="#28334a",outline="#0d1525")
        d.rectangle((11,22,20,31),fill="#34415e")
        d.polygon([(10,6),(21,5),(25,9),(24,16),(20,19),(11,17),(8,12)],fill="#a77756",outline="#0d1525")
        d.polygon([(8,10),(9,5),(14,3),(23,4),(26,9),(23,12),(18,9),(11,12)],fill="#202a3d",outline="#0d1525")
        d.rectangle((20 if direction==3 else 10,10,24 if direction==3 else 14,12),fill="#ffbb60",outline="#10182a")
    else:
        d.polygon([(7,20),(12,18),(21,18),(26,21),(28,31),(23,36),(9,36),(4,31)],fill="#28334a",outline="#0d1525")
        d.polygon([(11,21),(21,21),(24,26),(21,33),(11,33),(8,26)],fill="#34415e",outline="#71809a")
        d.rectangle((11,25,20,29),fill="#18283b")
        d.line((12,26,19,26),fill="#55dfe2",width=1)
        d.polygon([(8,7),(11,4),(22,4),(25,8),(24,15),(21,19),(11,18),(8,14)],fill="#a77756",outline="#0d1525")
        d.polygon([(7,10),(8,5),(12,3),(21,3),(25,6),(27,11),(23,10),(21,8),(12,9),(10,13)],fill="#202a3d",outline="#0d1525")
        d.rectangle((8,10,24,13),fill="#3b4253",outline="#0d1525")
        d.rectangle((10,10,22,11),fill="#ffbd62")
        d.rectangle((12,10,17,11),fill="#1d3145")
        if direction==2:
            d.polygon([(10,14),(22,14),(21,18),(16,20),(11,17)],fill="#9d6c50")
    # Signal epaulettes and a segmented vest read at the tiny frame size.
    d.rectangle((6,21,11,25),fill="#50516c",outline="#0d1525")
    d.rectangle((21,21,26,25),fill="#50516c",outline="#0d1525")
    d.rectangle((13,24,18,30),fill="#1b2538",outline="#0d1525")
    d.rectangle((15,25,16,27),fill="#59dce1")
    d.rectangle((8,30,12,32),fill="#e5a858")
    d.rectangle((21,30,25,32),fill="#e5a858")
    return im


def save_security_sheet():
    sheet=Image.new("RGBA",(32*6,48*4),(0,0,0,0))
    for direction in range(4):
        for pose in range(6):
            sheet.alpha_composite(draw_security(direction,pose),(pose*32,direction*48))
    sheet.save(SPRITES/"security_sheet.png",optimize=False)


def tile_asphalt(seed=17):
    rng = random.Random(seed)
    im = Image.new("RGBA", (16, 16), "#27344b")
    d = ImageDraw.Draw(im)
    base = ["#26334b", "#303e58", "#3a4660", "#222f46", "#41445f"]
    for _ in range(86):
        x, y = rng.randrange(16), rng.randrange(16)
        d.point((x, y), fill=rng.choice(base))
    # Dithered damp streaks catch teal street light without creating a tile grid.
    for x, y in ((2, 4), (10, 13), (14, 2), (6, 9), (1, 12), (12, 7)):
        d.line((x, y, (x + 2) % 16, y), fill="#5c6883")
        d.point((x, (y + 1) % 16), fill="#1c2940")
    for x, y in ((4, 12), (12, 6), (7, 2), (1, 7)):
        d.point((x, y), fill="#3b9eac")
    for x, y in ((11, 4), (3, 9)):
        d.point((x, y), fill="#a14e8d")
    # Match the outside texels so nearest-filter repetition has no hard seams.
    for y in range(16):
        im.putpixel((15, y), im.getpixel((0, y)))
    for x in range(16):
        im.putpixel((x, 15), im.getpixel((x, 0)))
    return im


def tile_concrete(seed=28):
    rng = random.Random(seed)
    im = Image.new("RGBA", (16, 16), "#424e68")
    d = ImageDraw.Draw(im)
    tones = ("#3a4660", "#46536d", "#515d76", "#333f59", "#5d6680")
    for _ in range(108):
        x, y = rng.randrange(16), rng.randrange(16)
        d.point((x,y), fill=rng.choice(tones))
    d.line((2,4,4,3), fill="#7d8ba7")
    d.line((5,3,6,3), fill="#29354d")
    d.line((10,11,12,10), fill="#687590")
    d.point((9,5), fill="#8468a7")
    d.point((13,2), fill="#499cb0")
    for y in range(16):
        im.putpixel((15, y), im.getpixel((0, y)))
    for x in range(16):
        im.putpixel((x, 15), im.getpixel((x, 0)))
    return im


def tile_metal_grate(seed=62):
    rng = random.Random(seed)
    im = Image.new("RGBA", (16, 16), "#172235")
    d = ImageDraw.Draw(im)
    for y in range(16):
        for x in range(16):
            if x % 4 == 0:
                color = "#39465d" if y % 2 == 0 else "#253149"
            elif y % 4 == 0:
                color = "#344059"
            else:
                color = rng.choice(("#101a2a", "#202b40", "#172236"))
            d.point((x, y), fill=color)
    for y in range(16):
        im.putpixel((15, y), im.getpixel((0, y)))
    for x in range(16):
        im.putpixel((x, 15), im.getpixel((x, 0)))
    return im


def tile_facade(seed=83):
    rng = random.Random(seed)
    im = Image.new("RGBA", (16, 16), "#20283b")
    d = ImageDraw.Draw(im)
    d.rectangle((0, 0, 15, 1), fill="#33405a")
    d.rectangle((0, 14, 15, 15), fill="#101827")
    d.rectangle((1, 3, 14, 12), fill="#0b1828")
    d.rectangle((2, 4, 13, 11), fill="#15304a")
    d.rectangle((3, 4, 7, 10), fill="#183a52")
    d.rectangle((8, 4, 12, 10), fill="#102941")
    d.line((3, 5, 6, 5), fill="#5bc4d3")
    d.line((9, 8, 11, 8), fill="#824a92")
    d.point((rng.randrange(2, 14), rng.randrange(2, 14)), fill="#3f5670")
    d.point((1, 7), fill="#5a5476")
    d.point((14, 7), fill="#42b9c5")
    for y in range(16):
        im.putpixel((15, y), im.getpixel((0, y)))
    for x in range(16):
        im.putpixel((x, 15), im.getpixel((x, 0)))
    return im


def puddle_decal():
    im = Image.new("RGBA", (32, 32), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    d.polygon([(3,13),(7,8),(15,7),(20,9),(27,8),(30,13),(26,17),(21,18),(18,23),(11,24),(8,20),(3,19)], fill=(27,76,105,176))
    d.line((7,12,12,10,18,11), fill=(75,199,214,180), width=1)
    d.line((20,15,25,13), fill=(190,87,193,160), width=1)
    d.point((10,17), fill=(221,193,245,190))
    d.point((23,11), fill=(103,234,233,220))
    return im


def billboard_screen():
    im = Image.new("RGBA", (64, 48), "#091628")
    d = ImageDraw.Draw(im)
    d.rectangle((1,1,62,46), outline="#43d9e7", width=1)
    d.rectangle((4,4,59,43), fill="#101f38")
    d.rectangle((5,5,58,11), fill="#17324d")
    d.text((8,6), "HALDEN / NET", fill="#8df6e9")
    d.line((6,18,23,18), fill="#ff5fbc")
    d.line((6,21,19,21), fill="#e5a650")
    for x, h in ((8,6),(13,11),(18,8),(23,15),(28,10)):
        d.rectangle((x,39-h,x+2,39), fill="#32bfd5")
    d.line((35,25,41,19,47,23,53,16), fill="#9f78ff", width=1)
    d.ellipse((43,27,55,39), outline="#45e4d4", width=1)
    d.point((49,33), fill="#e5a650")
    return im


def rain_streak():
    im = Image.new("RGBA", (4, 16), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    d.line((2,1,1,10), fill=(97,216,237,170), width=1)
    d.point((1,11), fill=(160,247,248,210))
    return im


def plaza_minimap():
    """Small original top-down route map for the Phase 2 HUD."""
    im = Image.new("RGBA", (128, 128), "#081428")
    d = ImageDraw.Draw(im)
    d.ellipse((3, 3, 124, 124), fill="#0d2239", outline="#55e4f1", width=2)
    # Blocks and the academy forecourt are rendered in the same night palette.
    for box, color in [((15,14,43,33),"#243a57"),((82,13,111,34),"#2b3352"),
                       ((12,76,38,104),"#2b3551"),((91,81,117,106),"#263b58")]:
        d.rectangle(box, fill=color, outline="#526989", width=1)
    d.rectangle((48,12,79,116), fill="#172c47")
    d.rectangle((10,47,118,72), fill="#1a304d")
    for x in (48,64,79):
        d.line((x,10,x,117), fill="#31a9c4", width=1)
    for y in (47,59,72):
        d.line((10,y,118,y), fill="#31a9c4", width=1)
    d.rectangle((53,24,73,36), fill="#9c63b2", outline="#db87e8")
    d.rectangle((54,87,75,101), fill="#1c8297", outline="#66edff")
    # Route nodes lead from the operator marker to the academy beacon.
    d.line((64,104,66,75,60,56,64,30), fill="#f2c24f", width=2)
    d.ellipse((57,96,71,110), fill="#f2c24f", outline="#fff0ad", width=2)
    d.ellipse((61,100,67,106), fill="#12304a")
    d.polygon([(64,17),(72,25),(64,33),(56,25)], fill="#ffc928", outline="#fff2a2")
    d.ellipse((61,22,67,28), fill="#081428")
    return im


def tile_dirt_grass(seed=41):
    rng = random.Random(seed)
    im = Image.new("RGBA", (16, 16), "#406010")
    d = ImageDraw.Draw(im)
    grass = ("#305010", "#406010", "#507010", "#204010")
    dirt = ("#a08060", "#b09060", "#c0a070", "#806050")
    for y in range(16):
        for x in range(16):
            d.point((x,y), fill=rng.choice(grass))
    # Uneven soil patches and tiny grass highlights keep the ground organic.
    for box in ((1,3,5,5),(9,1,13,3),(6,8,9,11),(12,11,15,14)):
        d.rectangle(box, fill=rng.choice(dirt))
        x1,y1,x2,y2=box
        d.point((x1,y1-1),fill=rng.choice(grass))
        d.point((x2,y1-1),fill=rng.choice(dirt))
    for _ in range(30):
        x, y = rng.randrange(1,15), rng.randrange(1,15)
        d.point((x,y), fill=rng.choice(grass+dirt))
    for y in range(16):
        im.putpixel((15, y), im.getpixel((0, y)))
    for x in range(16):
        im.putpixel((x, 15), im.getpixel((x, 0)))
    return im


def tile_dirt_path(seed=53):
    rng = random.Random(seed)
    im = Image.new("RGBA", (16, 16), "#b09060")
    d = ImageDraw.Draw(im)
    path_shades = ("#a08060", "#b09060", "#c0a070", "#d0b080")
    for _ in range(68):
        x, y = rng.randrange(16), rng.randrange(16)
        d.point((x, y), fill=rng.choice(path_shades))
    # Sparse, shallow scuffs read as packed earth at world scale.
    for x, y in ((2,4),(3,4),(10,12),(11,12),(13,3),(6,9)):
        d.point((x,y), fill="#806050")
    for y in range(16):
        im.putpixel((15, y), im.getpixel((0, y)))
    for x in range(16):
        im.putpixel((x, 15), im.getpixel((x, 0)))
    return im


def transition_tile(path_color: str, grass_colors: tuple[str, ...], seed: int):
    rng = random.Random(seed)
    im = Image.new("RGBA", (16, 16), path_color)
    d = ImageDraw.Draw(im)
    for x in range(16):
        # Deterministic Bayer-like irregular edge; each column dithers at a
        # different height, creating the reference's jagged blended border.
        edge = 5 + ((x * 7 + (x // 3) * 2 + seed) % 5)
        for y in range(edge):
            d.point((x, y), fill=rng.choice(grass_colors))
        for yy in range(max(0, edge - 2), min(16, edge + 2)):
            if (x + yy + seed) % 3 != 0:
                d.point((x, yy), fill=rng.choice(grass_colors if yy < edge else (path_color, "#897554")))
    # The texture repeats in the direction of the path; keep those ends equal.
    for y in range(16):
        im.putpixel((15, y), im.getpixel((0, y)))
    return im


def bush_sprite():
    im = Image.new("RGBA", (32, 32), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    # Interlocking leaves form an irregular hedge silhouette, not a rounded tile.
    leaves = [(2, 13, 10, 22), (6, 7, 15, 20), (12, 10, 21, 22),
              (17, 6, 27, 19), (22, 12, 30, 23), (5, 16, 17, 27),
              (14, 15, 27, 27), (9, 4, 19, 15)]
    shades = ["#203f32", "#2d6241", "#39794a", "#4b8b4e", "#6c9a55"]
    for i, box in enumerate(leaves):
        d.ellipse(box, fill=shades[(i * 3 + 1) % len(shades)], outline="#1b382f", width=1)
        x1, y1, x2, y2 = box
        d.line((x1 + 2, y1 + 4, x2 - 3, y1 + 2), fill=shades[(i * 3 + 2) % len(shades)])
        d.point((x1 + 3, y1 + 3), fill=shades[(i * 2 + 3) % len(shades)])
    # Sparse light-catching leaves and tiny pink/cyan bioluminescent berries.
    for x, y, color in ((8, 11, "#80ad61"), (18, 9, "#91b86b"), (24, 16, "#8fb765"),
                        (12, 20, "#a4bd72"), (21, 22, "#79a95f")):
        d.point((x, y), fill=color)
    for x, y, color in ((7, 18, "#ff75c8"), (25, 20, "#58e5df"), (16, 12, "#ffb36a")):
        d.point((x, y), fill=color)
        d.point((x, y + 1), fill="#f1dfb1")
    return im


def export():
    save_sprite_sheet()
    save_mara_sheet()
    save_security_sheet()
    tile_asphalt().save(TILES / "asphalt_16.png")
    tile_asphalt(37).save(TILES / "asphalt_variant_16.png")
    tile_concrete().save(TILES / "concrete_plaza_16.png")
    tile_concrete(51).save(TILES / "concrete_variant_16.png")
    tile_dirt_grass().save(TILES / "dirt_grass_16.png")
    tile_dirt_path().save(TILES / "dirt_path_16.png")
    tile_metal_grate().save(TILES / "metal_grate_16.png")
    tile_facade().save(TILES / "facade_16.png")
    foliage = ("#345a36", "#42693c", "#527543", "#63804a")
    transition_tile("#b29366", foliage, 7).save(TILES / "edge_grass_dirt_16.png")
    transition_tile("#928d7e", foliage, 11).save(TILES / "edge_grass_concrete_16.png")
    bush_sprite().save(FOLIAGE / "bush_billboard_32.png")
    puddle_decal().save(ASSETS / "puddle_decal_32.png")
    billboard_screen().save(ASSETS / "billboard_screen_64x48.png")
    rain_streak().save(ASSETS / "rain_streak_4x16.png")
    plaza_minimap().save(UI / "plaza_minimap.png")
    print("Generated 3 original 24-frame character sheets, 10 tile assets, 3 effects/sign textures, and a bush billboard.")


if __name__ == "__main__":
    export()
