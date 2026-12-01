#!/usr/bin/env python3
"""Genera el tileset colonial y props de apoyo del proyecto.

Todo el arte se dibuja pixel a pixel (sin antialias) con la paleta histórica
del GDD y se guarda en PNG de tamaño exacto. El tileset resultante es una
cuadrícula de 16x16 px (16 columnas x 6 filas = 96 tiles) pensada para
TileMapLayer en Godot 4.x.

Uso:
    python3 tools/generate_colonial_assets.py
"""
from __future__ import annotations

import math
import random
from pathlib import Path

from PIL import Image

ROOT = Path(__file__).resolve().parents[1]
ASSETS = ROOT / "assets"
TILESET_DIR = ASSETS / "tilesets"
PROPS_DIR = ASSETS / "props"

# ---------------------------------------------------------------- paleta GDD
TERRACOTA = (209, 105, 78)      # #D1694E
TERRACOTA_CLARA = (200, 138, 85)  # #C88A55
TERRACOTA_OSCURA = (170, 83, 59)
MOSTAZA = (212, 160, 36)        # #D4A024
ORO = (242, 206, 68)            # #F2CE44
CEMPASUCHIL = (241, 115, 30)    # #F1731E
OBSIDIANA = (22, 48, 66)        # #163042
JADE = (77, 161, 115)           # #4DA173
JADE_OSCURO = (49, 111, 80)
CAFE = (98, 62, 41)             # #623E29
NEGRO = (24, 18, 12)            # #18120C
PIEDRA = (149, 140, 125)        # #958C7D
PIEDRA_CLARA = (181, 172, 160)  # #B5ACA0
PIEDRA_OSCURA = (111, 103, 91)
MORTERO = (86, 79, 70)
AGUA = (63, 122, 148)
AGUA_CLARA = (112, 178, 197)


def _tile() -> Image.Image:
    return Image.new("RGBA", (16, 16), (0, 0, 0, 0))


def _px(im: Image.Image, x: int, y: int, color: tuple[int, int, int, int] | tuple[int, int, int]) -> None:
    if 0 <= x < 16 and 0 <= y < 16:
        im.putpixel((x, y), color if len(color) == 4 else (*color, 255))


def _rect(im: Image.Image, x0: int, y0: int, x1: int, y1: int, color) -> None:
    for y in range(y0, y1 + 1):
        for x in range(x0, x1 + 1):
            _px(im, x, y, color)


def _noise(im: Image.Image, rng: random.Random, base, speck, dark, light, amount: float = 0.18) -> None:
    for y in range(16):
        for x in range(16):
            r = rng.random()
            color = base
            if r < amount * 0.45:
                color = speck
            elif r < amount * 0.75:
                color = dark
            elif r < amount:
                color = light
            _px(im, x, y, color)


# --------------------------------------------------------------- terracota
def ground_tile(variant: int) -> Image.Image:
    rng = random.Random(1000 + variant)
    im = _tile()
    bases = [TERRACOTA_CLARA, TERRACOTA_CLARA, TERRACOTA, (192, 128, 79), (207, 132, 84)]
    _noise(im, rng, bases[variant % len(bases)], TERRACOTA, TERRACOTA_OSCURA, (214, 153, 99), 0.22)

    if variant == 1:  # piedritas
        for x, y in [(3, 5), (10, 3), (6, 12), (12, 10)]:
            _px(im, x, y, PIEDRA_OSCURA)
            _px(im, x + 1, y, PIEDRA)
    elif variant == 2:  # briznas de pasto
        for x, y in [(4, 11), (5, 10), (6, 11), (11, 5), (12, 4), (12, 6)]:
            _px(im, x, y, JADE_OSCURO)
            _px(im, x, y - 1, JADE)
    elif variant == 3:  # mancha más húmeda
        for y in range(6, 13):
            for x in range(4, 12):
                if (x + y) % 3 != 0:
                    _px(im, x, y, (178, 112, 70))
    elif variant == 4:  # flores cempasúchil
        for x, y in [(3, 4), (11, 11), (12, 3)]:
            _px(im, x, y, CEMPASUCHIL)
            _px(im, x + 1, y, ORO)
            _px(im, x, y + 1, MOSTAZA)
    elif variant == 5:  # grietas
        for x, y in [(2, 2), (3, 3), (4, 4), (5, 5), (10, 9), (11, 10), (12, 11)]:
            _px(im, x, y, TERRACOTA_OSCURA)
    elif variant == 6:  # piedra enterrada
        _rect(im, 5, 7, 10, 10, PIEDRA)
        _rect(im, 6, 7, 9, 7, PIEDRA_CLARA)
        _rect(im, 5, 10, 10, 10, PIEDRA_OSCURA)
    elif variant == 7:  # tierra con hojas
        for x, y in [(2, 12), (3, 11), (12, 4), (13, 5), (7, 2)]:
            _px(im, x, y, CAFE)
    return im


# ---------------------------------------------------------------- adoquín
def _cobble_stones(im: Image.Image, rng: random.Random, tint: int = 0) -> None:
    _rect(im, 0, 0, 15, 15, MORTERO)
    for row in range(4):
        offset = 0 if row % 2 == 0 else -3
        for col in range(4):
            x = col * 5 + offset + 1
            y = row * 4 + 1
            w, h = 4, 3
            base = PIEDRA if tint == 0 else (160, 150, 134)
            if rng.random() < 0.25:
                base = (139, 131, 116)
            _rect(im, x, y, x + w - 1, y + h - 1, base)
            _rect(im, x, y, x + w - 1, y, PIEDRA_CLARA)
            _rect(im, x, y, x, y + h - 1, PIEDRA_CLARA)
            _rect(im, x + w - 1, y + 1, x + w - 1, y + h - 1, PIEDRA_OSCURA)
            _rect(im, x + 1, y + h - 1, x + w - 1, y + h - 1, PIEDRA_OSCURA)


def cobble_tile(edge: str = "", variant: int = 0) -> Image.Image:
    rng = random.Random(2000 + variant)
    im = _tile()
    _cobble_stones(im, rng, variant % 2)
    if edge:
        if "N" in edge:
            _rect(im, 0, 0, 15, 1, PIEDRA_OSCURA)
            _rect(im, 0, 2, 15, 2, PIEDRA_CLARA)
        if "S" in edge:
            _rect(im, 0, 14, 15, 15, PIEDRA_OSCURA)
            _rect(im, 0, 13, 15, 13, PIEDRA_CLARA)
        if "W" in edge:
            _rect(im, 0, 0, 1, 15, PIEDRA_OSCURA)
            _rect(im, 2, 0, 2, 15, PIEDRA_CLARA)
        if "E" in edge:
            _rect(im, 14, 0, 15, 15, PIEDRA_OSCURA)
            _rect(im, 13, 0, 13, 15, PIEDRA_CLARA)
    return im


def sidewalk_tile(edge: str = "", variant: int = 0) -> Image.Image:
    rng = random.Random(3000 + variant)
    im = _tile()
    _noise(im, rng, PIEDRA_CLARA, (170, 161, 149), PIEDRA, (196, 187, 174), 0.12)
    # losas de 8x8
    _rect(im, 0, 7, 15, 7, PIEDRA)
    _rect(im, 7, 0, 7, 6, PIEDRA)
    _rect(im, 15, 8, 15, 15, PIEDRA)
    _rect(im, 0, 15, 6, 15, PIEDRA)
    if edge:
        if "N" in edge:
            _rect(im, 0, 0, 15, 1, PIEDRA_OSCURA)
        if "S" in edge:
            _rect(im, 0, 14, 15, 15, PIEDRA_OSCURA)
        if "W" in edge:
            _rect(im, 0, 0, 1, 15, PIEDRA_OSCURA)
        if "E" in edge:
            _rect(im, 14, 0, 15, 15, PIEDRA_OSCURA)
    return im


# ------------------------------------------------------------------ muros
def adobe_body(variant: int = 0) -> Image.Image:
    rng = random.Random(4000 + variant)
    im = _tile()
    base = TERRACOTA if variant == 0 else TERRACOTA_CLARA
    _noise(im, rng, base, TERRACOTA_OSCURA, (156, 76, 54), (218, 130, 86), 0.18)
    # hiladas de adobe
    for y in (3, 7, 11, 15):
        _rect(im, 0, y, 15, y, (150, 72, 50))
    for y in (0, 4, 8, 12):
        for x in range(2, 16, 6):
            _px(im, x, y + 1, (150, 72, 50))
    return im


def adobe_top(variant: int = 0) -> Image.Image:
    rng = random.Random(4100 + variant)
    im = adobe_body(variant)
    # techo de teja en la mitad superior
    _rect(im, 0, 0, 15, 5, CAFE)
    for y in range(0, 6, 2):
        for x in range(-2, 16, 4):
            _rect(im, x, y, x + 3, y + 1, TERRACOTA)
            _rect(im, x, y, x + 1, y, CEMPASUCHIL)
            _px(im, x + 2, y + 1, TERRACOTA_OSCURA)
    _rect(im, 0, 5, 15, 5, NEGRO)
    return im


def stone_body(variant: int = 0) -> Image.Image:
    rng = random.Random(4200 + variant)
    im = _tile()
    _noise(im, rng, PIEDRA, PIEDRA_OSCURA, (92, 86, 78), PIEDRA_CLARA, 0.2)
    for y in (4, 9, 14):
        _rect(im, 0, y, 15, y, (92, 86, 78))
    for y in (0, 5, 10):
        for x in range(1, 16, 7):
            _px(im, x, y + 1, (92, 86, 78))
    return im


def stone_top(variant: int = 0) -> Image.Image:
    im = stone_body(variant)
    _rect(im, 0, 0, 15, 3, PIEDRA_CLARA)
    _rect(im, 0, 3, 15, 3, PIEDRA_OSCURA)
    return im


def fence_tile(variant: int = 0) -> Image.Image:
    im = _tile()
    _rect(im, 0, 0, 15, 15, (0, 0, 0, 0))
    for x in (1, 5, 9, 13):
        _rect(im, x, 1, x + 2, 15, CAFE)
        _rect(im, x, 1, x, 15, (128, 85, 55))
        _rect(im, x + 2, 1, x + 2, 15, (68, 43, 29))
        _px(im, x + 1, 4, MOSTAZA)
    _rect(im, 0, 3, 15, 4, (128, 85, 55))
    _rect(im, 0, 11, 15, 12, (128, 85, 55))
    return im


def roof_tile(variant: int = 0) -> Image.Image:
    im = _tile()
    _rect(im, 0, 0, 15, 15, CAFE)
    for y in range(0, 16, 4):
        for x in range(-2, 16, 5):
            _rect(im, x, y, x + 4, y + 2, TERRACOTA)
            _rect(im, x, y, x + 1, y, CEMPASUCHIL)
            _rect(im, x, y + 3, x + 4, y + 3, TERRACOTA_OSCURA)
    return im


def medallion_tile(variant: int = 0) -> Image.Image:
    rng = random.Random(5000 + variant)
    im = _tile()
    _cobble_stones(im, rng, 1)
    # rombo dorado central
    for i in range(5):
        _px(im, 7 - i, 3 + i, MOSTAZA)
        _px(im, 8 + i, 3 + i, MOSTAZA)
        _px(im, 7 - i, 12 - i, MOSTAZA)
        _px(im, 8 + i, 12 - i, MOSTAZA)
    _rect(im, 7, 7, 8, 8, ORO)
    _px(im, 7, 7, CEMPASUCHIL)
    return im


def water_tile(variant: int = 0) -> Image.Image:
    rng = random.Random(6000 + variant)
    im = _tile()
    _noise(im, rng, AGUA, AGUA_CLARA, OBSIDIANA, (150, 206, 220), 0.3)
    for x, y in [(2, 4), (9, 6), (4, 11), (12, 12)]:
        _px(im, x, y, (190, 230, 238))
        _px(im, x + 1, y, AGUA_CLARA)
    return im


# ------------------------------------------------------------------ props
def prop_arrow() -> Image.Image:
    im = Image.new("RGBA", (32, 32), (0, 0, 0, 0))
    # flecha dorada hacia abajo, con contorno obsidiana
    for y in range(4, 18):
        _px(im, 14, y, NEGRO)
        _px(im, 15, y, NEGRO)
        _px(im, 16, y, NEGRO)
        _px(im, 17, y, NEGRO)
        _px(im, 15, y, MOSTAZA)
        _px(im, 16, y, ORO)
    for i in range(0, 7):
        for x in range(8 + i, 24 - i):
            _px(im, x, 18 + i, NEGRO if i in (0, 6) or x in (8 + i, 23 - i) else MOSTAZA)
    for y in range(8, 16):
        _px(im, 15, y, ORO)
        _px(im, 16, y, MOSTAZA)
    return im


def prop_glow() -> Image.Image:
    im = Image.new("RGBA", (128, 128), (0, 0, 0, 0))
    cx = cy = 63.5
    for y in range(128):
        for x in range(128):
            d = math.hypot(x - cx, y - cy) / 64.0
            if d < 1.0:
                a = int((1.0 - d) ** 2 * 90)
                _px(im, x, y, (*ORO, a))
    return im


# --------------------------------------------------------------- tileset
def build_tileset() -> None:
    TILESET_DIR.mkdir(parents=True, exist_ok=True)
    sheet = Image.new("RGBA", (16 * 16, 16 * 6), (0, 0, 0, 0))

    def put(col: int, row: int, im: Image.Image) -> None:
        sheet.alpha_composite(im, (col * 16, row * 16))

    # fila 0: tierra terracota
    for i in range(8):
        put(i, 0, ground_tile(i))
    for i in range(8):
        put(8 + i, 0, ground_tile(i + 3))

    # fila 1: adoquín (centro 0-3, bordes 4-11, variantes 12-15)
    for i in range(4):
        put(i, 1, cobble_tile("", i))
    edges = ["N", "S", "W", "E", "NW", "NE", "SW", "SE"]
    for i, e in enumerate(edges):
        put(4 + i, 1, cobble_tile(e, i))
    for i in range(4):
        put(12 + i, 1, cobble_tile("", i + 2))

    # fila 2: banqueta (0-7) + adobe (8-11) + piedra (12-15)
    for i in range(4):
        put(i, 2, sidewalk_tile("", i))
    for i, e in enumerate(["N", "S", "W", "E"]):
        put(4 + i, 2, sidewalk_tile(e, i))
    put(8, 2, adobe_body(0))
    put(9, 2, adobe_body(1))
    put(10, 2, adobe_top(0))
    put(11, 2, adobe_top(1))
    put(12, 2, stone_body(0))
    put(13, 2, stone_body(1))
    put(14, 2, stone_top(0))
    put(15, 2, stone_top(1))

    # fila 3: valla, teja, medallón, agua
    put(0, 3, fence_tile(0))
    put(1, 3, fence_tile(1))
    for i in range(4):
        put(2 + i, 3, roof_tile(i))
    for i in range(4):
        put(6 + i, 3, medallion_tile(i))
    put(10, 3, water_tile(0))
    put(11, 3, water_tile(1))
    for i in range(4):
        put(12 + i, 3, ground_tile(i + 1))

    # filas 4-5: variaciones extra (se registran para no romper el atlas)
    for row in (4, 5):
        for col in range(16):
            put(col, row, ground_tile((col + row * 3) % 8))

    png_path = TILESET_DIR / "colonial_ground_tileset.png"
    sheet.save(png_path)
    print("PNG:", png_path, sheet.size)

    lines = [
        '[gd_resource type="TileSet" format=3]',
        "",
        '[ext_resource type="Texture2D" path="res://assets/tilesets/colonial_ground_tileset.png" id="1_tex"]',
        "",
        '[sub_resource type="TileSetAtlasSource" id="TileSetAtlasSource_ground"]',
        'texture = ExtResource("1_tex")',
        "texture_region_size = Vector2i(16, 16)",
    ]
    for row in range(6):
        for col in range(16):
            lines.append(f"{col}:{row}/0 = 0")
    lines += [
        "",
        "[resource]",
        "tile_size = Vector2i(16, 16)",
        'sources/0 = SubResource("TileSetAtlasSource_ground")',
        "",
    ]
    tres_path = TILESET_DIR / "colonial_tileset.tres"
    tres_path.write_text("\n".join(lines), encoding="utf-8")
    print("TRES:", tres_path)


def build_props() -> None:
    PROPS_DIR.mkdir(parents=True, exist_ok=True)
    arrow = PROPS_DIR / "flecha_abajo.png"
    glow = PROPS_DIR / "brillo_arco.png"
    if not arrow.exists():
        prop_arrow().save(arrow)
        print("PNG:", arrow)
    if not glow.exists():
        prop_glow().save(glow)
        print("PNG:", glow)


def main() -> None:
    build_tileset()
    build_props()


if __name__ == "__main__":
    main()
