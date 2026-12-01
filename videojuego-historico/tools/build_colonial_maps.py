#!/usr/bin/env python3
"""Construye las dos escenas principales con TileMapLayer colonial.

Genera:
  * scenes/overworld/overworld_map.tscn  (Plaza inicial / Overworld)
  * scenes/events/event1/event1.tscn     (Nivel 1: Rescate en la Plaza)

El formato binario de TileMapLayer (Godot 4.3+) es:
  uint16 version (=0) + N * (int16 x, int16 y, int16 source, int16 atlas_x,
  int16 atlas_y, int16 alternative), todo little-endian.

Uso:
    python3 tools/build_colonial_maps.py
"""
from __future__ import annotations

import base64
import struct
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]

# --------------------------------------------------------------- atlas ids
GROUND = [(0, 0), (1, 0), (2, 0), (3, 0), (4, 0), (5, 0), (6, 0), (7, 0)]
COBBLE_CENTER = [(0, 1), (1, 1), (2, 1), (3, 1), (12, 1), (13, 1), (14, 1), (15, 1)]
COBBLE_EDGE = {
    "N": (4, 1), "S": (5, 1), "W": (6, 1), "E": (7, 1),
    "NW": (8, 1), "NE": (9, 1), "SW": (10, 1), "SE": (11, 1),
}
SIDEWALK_CENTER = [(0, 2), (1, 2), (2, 2), (3, 2)]
SIDEWALK_EDGE = {"N": (4, 2), "S": (5, 2), "W": (6, 2), "E": (7, 2)}
ADOBE_BODY = [(8, 2), (9, 2)]
ADOBE_TOP = [(10, 2), (11, 2)]
STONE_BODY = [(12, 2), (13, 2)]
STONE_TOP = [(14, 2), (15, 2)]
FENCE = [(0, 3), (1, 3)]
ROOF = [(2, 3), (3, 3), (4, 3), (5, 3)]
MEDALLION = [(6, 3), (7, 3), (8, 3), (9, 3)]
WATER = [(10, 3), (11, 3)]

TILE = 16
MAP_WIDTH = 80
MAP_HEIGHT = 48


class Grid:
    def __init__(self, width: int, height: int) -> None:
        self.width = width
        self.height = height
        self.cells: dict[tuple[int, int], tuple[int, int, int]] = {}

    def set(self, x: int, y: int, atlas: tuple[int, int], source: int = 0) -> None:
        if 0 <= x < self.width and 0 <= y < self.height:
            self.cells[(x, y)] = (source, atlas[0], atlas[1])

    def data(self) -> str:
        buf = bytearray(struct.pack("<H", 0))
        for (x, y), (source, ax, ay) in sorted(self.cells.items()):
            buf += struct.pack("<hhhhhh", x, y, source, ax, ay, 0)
        return base64.b64encode(bytes(buf)).decode("ascii")


def paint_ground(grid: Grid) -> None:
    for y in range(grid.height):
        for x in range(grid.width):
            grid.set(x, y, GROUND[(x * 7 + y * 13 + x * y) % len(GROUND)])


def paint_rect(grid: Grid, x0: int, y0: int, x1: int, y1: int, atlas: tuple[int, int]) -> None:
    for y in range(y0, y1 + 1):
        for x in range(x0, x1 + 1):
            grid.set(x, y, atlas)


def paint_sidewalk(grid: Grid, cells: set[tuple[int, int]]) -> None:
    for x, y in cells:
        n = (x, y - 1) in cells
        s = (x, y + 1) in cells
        w = (x - 1, y) in cells
        e = (x + 1, y) in cells
        edge = ""
        if not n:
            edge = "N"
        elif not s:
            edge = "S"
        elif not w:
            edge = "W"
        elif not e:
            edge = "E"
        atlas = SIDEWALK_EDGE[edge] if edge else SIDEWALK_CENTER[(x + y) % len(SIDEWALK_CENTER)]
        grid.set(x, y, atlas)


def paint_cobble(grid: Grid, cells: set[tuple[int, int]]) -> None:
    for x, y in cells:
        n = (x, y - 1) in cells
        s = (x, y + 1) in cells
        w = (x - 1, y) in cells
        e = (x + 1, y) in cells
        if not n and not w:
            edge = "NW"
        elif not n and not e:
            edge = "NE"
        elif not s and not w:
            edge = "SW"
        elif not s and not e:
            edge = "SE"
        elif not n:
            edge = "N"
        elif not s:
            edge = "S"
        elif not w:
            edge = "W"
        elif not e:
            edge = "E"
        else:
            edge = ""
        atlas = COBBLE_EDGE[edge] if edge else COBBLE_CENTER[(x * 3 + y) % len(COBBLE_CENTER)]
        grid.set(x, y, atlas)


def paint_border(grid: Grid) -> None:
    for x in range(grid.width):
        grid.set(x, 0, ADOBE_TOP[x % 2])
        grid.set(x, grid.height - 1, ADOBE_BODY[x % 2])
    for y in range(grid.height):
        grid.set(0, y, ADOBE_BODY[y % 2])
        grid.set(grid.width - 1, y, ADOBE_BODY[y % 2])


# ------------------------------------------------------------------ scene
class Scene:
    def __init__(self, uid: str | None = None) -> None:
        self.uid = uid
        self.ext: list[tuple[str, str, str]] = []
        self.sub: list[tuple[str, str, str]] = []
        self.nodes: list[str] = []
        self._ids: set[str] = set()

    def add_ext(self, type_: str, path: str, id_: str) -> str:
        if id_ in self._ids:
            return id_
        self._ids.add(id_)
        self.ext.append((type_, path, id_))
        return id_

    def add_sub(self, type_: str, id_: str, body: str) -> str:
        self.sub.append((type_, id_, body))
        return id_

    def node(
        self,
        name: str,
        type_: str | None,
        parent: str | None,
        props: dict[str, str] | None = None,
        instance: str | None = None,
    ) -> None:
        header = f'[node name="{name}"'
        if type_ is not None:
            header += f' type="{type_}"'
        if parent is not None:
            header += f' parent="{parent}"'
        if instance is not None:
            header += f' instance=ExtResource("{instance}")'
        header += "]"
        lines = [header]
        for key, value in (props or {}).items():
            lines.append(f"{key} = {value}")
        self.nodes.append("\n".join(lines))

    def render(self) -> str:
        out: list[str] = []
        head = f"[gd_scene load_steps={len(self.ext) + len(self.sub) + 1} format=3"
        if self.uid:
            head += f' uid="{self.uid}"'
        head += "]"
        out.append(head)
        out.append("")
        for type_, path, id_ in self.ext:
            out.append(f'[ext_resource type="{type_}" path="{path}" id="{id_}"]')
        if self.ext:
            out.append("")
        for type_, id_, body in self.sub:
            out.append(f'[sub_resource type="{type_}" id="{id_}"]')
            out.append(body)
            out.append("")
        out.append("\n\n".join(self.nodes))
        out.append("")
        return "\n".join(out)


def q(text: str) -> str:
    return '"' + text.replace("\\", "\\\\").replace('"', '\\"') + '"'


def vec(x: float, y: float) -> str:
    return f"Vector2({x:g}, {y:g})"


def ext(scene: Scene, path: str, id_: str, type_: str = "Texture2D") -> str:
    return scene.add_ext(type_, path, id_)


def add_shapes(scene: Scene) -> None:
    scene.add_sub("RectangleShape2D", "RectBase", "size = Vector2(100, 36)")
    scene.add_sub("RectangleShape2D", "RectBaseWide", "size = Vector2(112, 40)")
    scene.add_sub("RectangleShape2D", "RectDoor", "size = Vector2(58, 40)")
    scene.add_sub("RectangleShape2D", "RectCajas", "size = Vector2(96, 28)")
    scene.add_sub("RectangleShape2D", "RectFountain", "size = Vector2(96, 28)")
    scene.add_sub("RectangleShape2D", "RectHazard", "size = Vector2(76, 92)")
    scene.add_sub("RectangleShape2D", "RectWallH", "size = Vector2(960, 16)")
    scene.add_sub("RectangleShape2D", "RectWallV", "size = Vector2(16, 544)")
    scene.add_sub("CircleShape2D", "CircSmall", "radius = 6.0")
    scene.add_sub("CircleShape2D", "CircBench", "radius = 24.0")
    scene.add_sub("CircleShape2D", "CircPot", "radius = 8.0")
    scene.add_sub("CircleShape2D", "CircTree", "radius = 14.0")
    scene.add_sub("CircleShape2D", "CircRock", "radius = 12.0")
    scene.add_sub("CircleShape2D", "CircTarget", "radius = 16.0")
    scene.add_sub("CircleShape2D", "CircEntry", "radius = 44.0")


def add_house(
    scene: Scene,
    parent: str,
    name: str,
    tex: str,
    x: float,
    y: float,
    height: int,
    base: str = "RectBase",
    door: bool = True,
) -> None:
    path = f"{parent}/{name}"
    scene.node(name, "StaticBody2D", parent, {
        "position": vec(x, y),
        "collision_layer": "2",
        "collision_mask": "0",
    })
    scene.node("CollisionShape2D", "CollisionShape2D", path, {
        "position": "Vector2(0, -18)",
        "shape": f'SubResource("{base}")',
    })
    scene.node("Sprite2D", "Sprite2D", path, {
        "position": vec(0, -height / 2),
        "texture": f'ExtResource("{tex}")',
    })
    if door:
        scene.node("Puerta", "Area2D", path, {
            "position": "Vector2(0, -6)",
            "collision_layer": "4",
            "collision_mask": "0",
            "monitoring": "false",
            "script": 'ExtResource("house_door")',
        })
        scene.node("CollisionShape2D", "CollisionShape2D", f"{path}/Puerta", {
            "position": "Vector2(0, -30)",
            "shape": 'SubResource("RectDoor")',
        })


def add_tree(scene: Scene, parent: str, name: str, tex: str, x: float, y: float) -> None:
    path = f"{parent}/{name}"
    scene.node(name, "StaticBody2D", parent, {
        "position": vec(x, y),
        "collision_layer": "2",
        "collision_mask": "0",
    })
    scene.node("CollisionShape2D", "CollisionShape2D", path, {
        "position": "Vector2(0, -8)",
        "shape": 'SubResource("CircTree")',
    })
    scene.node("Sprite2D", "Sprite2D", path, {
        "position": "Vector2(0, -64)",
        "texture": f'ExtResource("{tex}")',
    })


def add_bush(scene: Scene, parent: str, name: str, tex: str, x: float, y: float, scale: float = 1.0) -> None:
    scene.node(name, "Sprite2D", parent, {
        "position": vec(x, y),
        "scale": vec(scale, scale),
        "texture": f'ExtResource("{tex}")',
    })


def add_rock(scene: Scene, parent: str, name: str, tex: str, x: float, y: float) -> None:
    path = f"{parent}/{name}"
    scene.node(name, "StaticBody2D", parent, {
        "position": vec(x, y),
        "collision_layer": "2",
        "collision_mask": "0",
    })
    scene.node("CollisionShape2D", "CollisionShape2D", path, {
        "position": "Vector2(0, -8)",
        "shape": 'SubResource("CircRock")',
    })
    scene.node("Sprite2D", "Sprite2D", path, {
        "position": "Vector2(0, -16)",
        "texture": f'ExtResource("{tex}")',
    })


def add_farol(scene: Scene, parent: str, name: str, tex: str, x: float, y: float) -> None:
    path = f"{parent}/{name}"
    scene.node(name, "StaticBody2D", parent, {
        "position": vec(x, y),
        "collision_layer": "2",
        "collision_mask": "0",
    })
    scene.node("CollisionShape2D", "CollisionShape2D", path, {
        "position": "Vector2(0, -6)",
        "shape": 'SubResource("CircSmall")',
    })
    scene.node("Sprite2D", "Sprite2D", path, {
        "position": "Vector2(0, -34)",
        "texture": f'ExtResource("{tex}")',
    })


def add_pot(scene: Scene, parent: str, name: str, tex: str, x: float, y: float, scale: float = 0.65) -> None:
    path = f"{parent}/{name}"
    scene.node(name, "StaticBody2D", parent, {
        "position": vec(x, y),
        "collision_layer": "2",
        "collision_mask": "0",
    })
    scene.node("CollisionShape2D", "CollisionShape2D", path, {
        "position": "Vector2(0, -5)",
        "shape": 'SubResource("CircPot")',
    })
    scene.node("Sprite2D", "Sprite2D", path, {
        "position": "Vector2(0, -6)",
        "scale": vec(scale, scale),
        "texture": f'ExtResource("{tex}")',
    })


def add_bench(scene: Scene, parent: str, name: str, tex: str, x: float, y: float, facing: str = "down") -> None:
    path = f"{parent}/{name}"
    scene.node(name, "Area2D", parent, {
        "position": vec(x, y),
        "script": 'ExtResource("bench_zone")',
        "facing": q(facing),
    })
    scene.node("CollisionShape2D", "CollisionShape2D", path, {
        "shape": 'SubResource("CircBench")',
    })
    scene.node("Sprite2D", "Sprite2D", path, {
        "position": "Vector2(0, -8)",
        "texture": f'ExtResource("{tex}")',
    })


def add_barrel(scene: Scene, parent: str, name: str, tex: str, x: float, y: float) -> None:
    path = f"{parent}/{name}"
    scene.node(name, "StaticBody2D", parent, {
        "position": vec(x, y),
        "collision_layer": "2",
        "collision_mask": "0",
    })
    scene.node("CollisionShape2D", "CollisionShape2D", path, {
        "position": "Vector2(0, -6)",
        "shape": 'SubResource("CircSmall")',
    })
    scene.node("Sprite2D", "Sprite2D", path, {
        "position": "Vector2(0, -8)",
        "texture": f'ExtResource("{tex}")',
    })


def add_crates(scene: Scene, parent: str, name: str, tex: str, x: float, y: float) -> None:
    path = f"{parent}/{name}"
    scene.node(name, "StaticBody2D", parent, {
        "position": vec(x, y),
        "collision_layer": "2",
        "collision_mask": "0",
    })
    scene.node("CollisionShape2D", "CollisionShape2D", path, {
        "position": "Vector2(0, -12)",
        "shape": 'SubResource("RectCajas")',
    })
    scene.node("Sprite2D", "Sprite2D", path, {
        "position": "Vector2(0, -26)",
        "texture": f'ExtResource("{tex}")',
    })


def add_fountain(scene: Scene, parent: str, name: str, tex: str, x: float, y: float) -> None:
    path = f"{parent}/{name}"
    scene.node(name, "StaticBody2D", parent, {
        "position": vec(x, y),
        "collision_layer": "2",
        "collision_mask": "0",
    })
    scene.node("CollisionShape2D", "CollisionShape2D", path, {
        "position": "Vector2(0, -14)",
        "shape": 'SubResource("RectFountain")',
    })
    scene.node("Sprite2D", "Sprite2D", path, {
        "position": "Vector2(0, -28)",
        "texture": f'ExtResource("{tex}")',
    })


def add_pickup(scene: Scene, parent: str, name: str, x: float, y: float, item: str, tex: str, scale: float = 0.9) -> None:
    scene.node(name, None, parent, {
        "position": vec(x, y),
        "item": f'ExtResource("{item}")',
        "sprite_texture": f'ExtResource("{tex}")',
        "sprite_scale": vec(scale, scale),
    }, instance="pickup")


def add_npc(scene: Scene, parent: str, name: str, x: float, y: float, pre: str, post: str, tex: str, label: str) -> None:
    scene.node(name, None, parent, {
        "position": vec(x, y),
        "dialogue": f'ExtResource("{pre}")',
        "dialogue_post": f'ExtResource("{post}")',
        "sprite_texture": f'ExtResource("{tex}")',
        "label_text": q(label),
    }, instance="npc")


def add_perimeter(scene: Scene) -> None:
    scene.node("Perimetro", "StaticBody2D", ".", {
        "collision_layer": "2",
        "collision_mask": "0",
    })
    scene.node("MuroNorte", "CollisionShape2D", "Perimetro", {
        "position": "Vector2(480, 8)",
        "shape": 'SubResource("RectWallH")',
    })
    scene.node("MuroSur", "CollisionShape2D", "Perimetro", {
        "position": "Vector2(480, 536)",
        "shape": 'SubResource("RectWallH")',
    })
    scene.node("MuroOeste", "CollisionShape2D", "Perimetro", {
        "position": "Vector2(8, 272)",
        "shape": 'SubResource("RectWallV")',
    })
    scene.node("MuroEste", "CollisionShape2D", "Perimetro", {
        "position": "Vector2(952, 272)",
        "shape": 'SubResource("RectWallV")',
    })


# --------------------------------------------------------------- overworld
def build_overworld_map() -> None:
    scene = Scene("uid://c6o7kvsa2872")
    add_shapes(scene)
    ts = ext(scene, "res://assets/tilesets/colonial_tileset.tres", "tileset", "TileSet")

    tex = {
        "adobe": ext(scene, "res://assets/Accest_Dialago_Prueba1/png/casa_adobe_128x128.png", "tex_casa_adobe"),
        "blanca": ext(scene, "res://assets/Accest_Dialago_Prueba1/png/casa_blanca_128x128.png", "tex_casa_blanca"),
        "norte": ext(scene, "res://assets/N1salvando_la_historia_plaza/png/casas/casa_norte_izq.png", "tex_casa_norte"),
        "oeste": ext(scene, "res://assets/N1salvando_la_historia_plaza/png/casas/casa_oeste_media.png", "tex_casa_oeste"),
        "este_baja": ext(scene, "res://assets/N1salvando_la_historia_plaza/png/casas/casa_este_baja.png", "tex_casa_este_baja"),
        "oeste_baja": ext(scene, "res://assets/N1salvando_la_historia_plaza/png/casas/casa_oeste_baja.png", "tex_casa_oeste_baja"),
        "arbol": ext(scene, "res://assets/Accest_Dialago_Prueba1/png/arbol_128x128.png", "tex_arbol"),
        "arbusto": ext(scene, "res://assets/Accest_Dialago_Prueba1/png/arbusto_64x64.png", "tex_arbusto"),
        "helecho": ext(scene, "res://assets/Accest_Dialago_Prueba1/png/helecho_a_64x64.png", "tex_helecho"),
        "rocas": ext(scene, "res://assets/Accest_Dialago_Prueba1/png/rocas_64x64.png", "tex_rocas"),
        "madera": ext(scene, "res://assets/Accest_Dialago_Prueba1/png/pila_de_madera_64x64.png", "tex_madera"),
        "barril_a": ext(scene, "res://assets/Accest_Dialago_Prueba1/png/barril_a_64x64.png", "tex_barril_a"),
        "barril_b": ext(scene, "res://assets/Accest_Dialago_Prueba1/png/barril_b_64x64.png", "tex_barril_b"),
        "farola": ext(scene, "res://assets/N1salvando_la_historia_plaza/png/objetos/farola.png", "tex_farola"),
        "maceta": ext(scene, "res://assets/N1salvando_la_historia_plaza/png/objetos/maceta_chica.png", "tex_maceta"),
        "banca": ext(scene, "res://assets/N1salvando_la_historia_plaza/png/objetos/banca.png", "tex_banca"),
        "fuente": ext(scene, "res://assets/N1salvando_la_historia_plaza/png/decoraciones/fuente.png", "tex_fuente"),
        "barril": ext(scene, "res://assets/N1salvando_la_historia_plaza/png/objetos/barril.png", "tex_barril"),
        "cactus": ext(scene, "res://assets/N1salvando_la_historia_plaza/png/decoraciones/cactus_grande.png", "tex_cactus"),
    }
    ext(scene, "res://scripts/objects/house_door.gd", "house_door", "Script")
    ext(scene, "res://scripts/objects/bench_zone.gd", "bench_zone", "Script")

    grid = Grid(MAP_WIDTH, MAP_HEIGHT)
    paint_ground(grid)

    plaza = {(x, y) for y in range(12, 22) for x in range(22, 38)}
    road_v = {(x, y) for y in range(0, MAP_HEIGHT) for x in range(27, 33)}
    road_h = {(x, y) for y in range(16, 20) for x in range(0, MAP_WIDTH)}
    paths = (
        {(x, y) for y in range(13, 17) for x in range(10, 15)}
        | {(x, y) for y in range(13, 17) for x in range(MAP_WIDTH - 40, MAP_WIDTH - 35)}
        | {(x, y) for y in range(20, 30) for x in range(10, 15)}
        | {(x, y) for y in range(20, 30) for x in range(MAP_WIDTH - 40, MAP_WIDTH - 35)}
    )
    sidewalk = {(x, y) for y in range(11, 23) for x in range(21, 39)}
    paint_sidewalk(grid, sidewalk - plaza)
    paint_cobble(grid, plaza | road_v | road_h | paths)
    paint_border(grid)

    scene.node("MapaAldea", "Node2D", None, {"texture_filter": "1"})
    scene.node("GroundLayer", "TileMapLayer", ".", {
        "z_index": "-10",
        "tile_map_data": f'PackedByteArray("{grid.data()}")',
        "tile_set": f'ExtResource("{ts}")',
    })
    add_perimeter(scene)

    scene.node("BuildingsLayer", "Node2D", ".", {"y_sort_enabled": "true"})
    add_house(scene, "BuildingsLayer", "CasaAdobe", tex["adobe"], 220, 214, 128, "RectBaseWide")
    add_house(scene, "BuildingsLayer", "CasaBlanca", tex["blanca"], 740, 214, 128, "RectBaseWide")
    add_house(scene, "BuildingsLayer", "CasaNorte", tex["norte"], 220, 478, 116, "RectBaseWide")
    add_house(scene, "BuildingsLayer", "CasaOeste", tex["oeste"], 740, 477, 94, "RectBaseWide")
    add_house(scene, "BuildingsLayer", "CasaEsteBaja", tex["este_baja"], 80, 430, 93)
    add_house(scene, "BuildingsLayer", "CasaOesteBaja", tex["oeste_baja"], 880, 430, 84)

    add_fountain(scene, "BuildingsLayer", "Fuente", tex["fuente"], 480, 300)
    add_bench(scene, "BuildingsLayer", "BancoOeste", tex["banca"], 430, 340, "up")
    add_bench(scene, "BuildingsLayer", "BancoEste", tex["banca"], 530, 340, "up")
    add_farol(scene, "BuildingsLayer", "FarolNO", tex["farola"], 400, 220)
    add_farol(scene, "BuildingsLayer", "FarolNE", tex["farola"], 560, 220)
    add_farol(scene, "BuildingsLayer", "FarolSO", tex["farola"], 400, 340)
    add_farol(scene, "BuildingsLayer", "FarolSE", tex["farola"], 560, 340)
    add_pot(scene, "BuildingsLayer", "MacetaNO", tex["maceta"], 420, 230)
    add_pot(scene, "BuildingsLayer", "MacetaNE", tex["maceta"], 540, 230)
    add_pot(scene, "BuildingsLayer", "MacetaSO", tex["maceta"], 420, 330)
    add_pot(scene, "BuildingsLayer", "MacetaSE", tex["maceta"], 540, 330)

    add_crates(scene, "BuildingsLayer", "CajasTaller", tex["madera"], 300, 300)
    add_barrel(scene, "BuildingsLayer", "BarrilOeste", tex["barril_a"], 340, 310)
    add_barrel(scene, "BuildingsLayer", "BarrilEste", tex["barril_b"], 850, 330)

    for i, (x, y) in enumerate([
        (60, 120), (60, 250), (60, 400), (60, 520),
        (900, 120), (900, 400), (900, 520),
        (200, 60), (360, 60), (600, 60), (760, 60),
        (200, 530), (360, 530), (600, 530), (760, 530),
    ]):
        add_tree(scene, "BuildingsLayer", f"Arbol{i:02d}", tex["arbol"], x, y)

    for i, (x, y) in enumerate([
        (150, 300), (160, 430), (800, 300), (800, 430),
        (450, 180), (510, 180), (450, 390), (510, 390),
    ]):
        add_bush(scene, "BuildingsLayer", f"Arbusto{i:02d}", tex["arbusto"], x, y, 0.9)

    for i, (x, y) in enumerate([(100, 340), (860, 250), (300, 540), (700, 540)]):
        add_rock(scene, "BuildingsLayer", f"Roca{i:02d}", tex["rocas"], x, y)

    add_bush(scene, "BuildingsLayer", "HelechoOeste", tex["helecho"], 150, 470, 0.9)
    add_bush(scene, "BuildingsLayer", "HelechoEste", tex["helecho"], 820, 480, 0.9)
    add_bush(scene, "BuildingsLayer", "CactusEste", tex["cactus"], 910, 380, 0.8)
    add_bush(scene, "BuildingsLayer", "CactusOeste", tex["cactus"], 50, 380, 0.8)
    add_barrel(scene, "BuildingsLayer", "BarrilEsquina", tex["barril"], 860, 460)

    out = ROOT / "scenes/overworld/overworld_map.tscn"
    out.write_text(scene.render(), encoding="utf-8")
    print("WROTE", out, out.stat().st_size, "bytes")


# ----------------------------------------------------------------- event 1
def build_event1() -> None:
    scene = Scene("uid://sswt3n5mnuyt")
    add_shapes(scene)

    e = lambda path, id_, type_="Texture2D": ext(scene, path, id_, type_)

    e("res://scenes/events/event1/event1.gd", "event1", "Script")
    e("res://scenes/player/player.tscn", "player", "PackedScene")
    e("res://scenes/npc/npc.tscn", "npc", "PackedScene")
    e("res://scenes/items/pickup.tscn", "pickup", "PackedScene")
    e("res://scenes/ui/hud.tscn", "hud", "PackedScene")
    e("res://scenes/ui/inventory_ui.tscn", "inventory_ui", "PackedScene")
    e("res://scenes/ui/pause_menu.tscn", "pause_menu", "PackedScene")
    e("res://scenes/ui/touch_controls.tscn", "touch_controls", "PackedScene")
    e("res://scripts/events/interact_target.gd", "interact_target", "Script")
    e("res://scripts/objects/house_door.gd", "house_door", "Script")
    e("res://scripts/objects/bench_zone.gd", "bench_zone", "Script")
    ts = e("res://assets/tilesets/colonial_tileset.tres", "tileset", "TileSet")

    tex = {
        "casa_n1": e("res://assets/N1salvando_la_historia_plaza/png/casas/casa_norte_izq.png", "tex_casa_n1"),
        "taller": e("res://assets/N1salvando_la_historia_plaza/png/casas/taller.png", "tex_taller"),
        "posada": e("res://assets/N1salvando_la_historia_plaza/png/casas/edificio_dos_pisos.png", "tex_posada"),
        "iglesia": e("res://assets/N1salvando_la_historia_plaza/png/casas/iglesia.png", "tex_iglesia"),
        "casa_s1": e("res://assets/N1salvando_la_historia_plaza/png/casas/casa_oeste_media.png", "tex_casa_s1"),
        "almacen": e("res://assets/N1salvando_la_historia_plaza/png/casas/casa_oeste_baja.png", "tex_almacen"),
        "casa_s2": e("res://assets/N1salvando_la_historia_plaza/png/casas/casa_este_L.png", "tex_casa_s2"),
        "casa_s2b": e("res://assets/N1salvando_la_historia_plaza/png/casas/casa_este_baja.png", "tex_casa_s2b"),
        "farola": e("res://assets/N1salvando_la_historia_plaza/png/objetos/farola.png", "tex_farola"),
        "banca": e("res://assets/N1salvando_la_historia_plaza/png/objetos/banca.png", "tex_banca"),
        "maceta_g": e("res://assets/N1salvando_la_historia_plaza/png/objetos/maceta_grande.png", "tex_maceta_g"),
        "maceta_c": e("res://assets/N1salvando_la_historia_plaza/png/objetos/maceta_chica.png", "tex_maceta_c"),
        "cajas": e("res://assets/N1salvando_la_historia_plaza/png/decoraciones/cajas_barriles.png", "tex_cajas"),
        "barril": e("res://assets/N1salvando_la_historia_plaza/png/objetos/barril.png", "tex_barril"),
        "costal": e("res://assets/N1salvando_la_historia_plaza/png/objetos/costal.png", "tex_costal"),
        "cubeta": e("res://assets/N1salvando_la_historia_plaza/png/objetos/cubeta.png", "tex_cubeta"),
        "fuente": e("res://assets/N1salvando_la_historia_plaza/png/decoraciones/fuente.png", "tex_fuente"),
        "cactus": e("res://assets/N1salvando_la_historia_plaza/png/decoraciones/cactus_grande.png", "tex_cactus"),
        "arbol": e("res://assets/Accest_Dialago_Prueba1/png/arbol_128x128.png", "tex_arbol"),
        "arbusto": e("res://assets/Accest_Dialago_Prueba1/png/arbusto_64x64.png", "tex_arbusto"),
        "helecho": e("res://assets/Accest_Dialago_Prueba1/png/helecho_a_64x64.png", "tex_helecho"),
        "rocas": e("res://assets/Accest_Dialago_Prueba1/png/rocas_64x64.png", "tex_rocas"),
        "morales": e("res://assets/N1salvando_la_historia_plaza/png/personajes/capitan_morales.png", "tex_morales"),
        "hidalgo": e("res://assets/N1salvando_la_historia_plaza/png/personajes/hidalgo.png", "tex_hidalgo"),
        "vargas": e("res://assets/N1salvando_la_historia_plaza/png/personajes/teniente_vargas.png", "tex_vargas"),
        "clara": e("res://assets/N1salvando_la_historia_plaza/png/personajes/dona_clara.png", "tex_clara"),
        "mujer": e("res://assets/N1salvando_la_historia_plaza/png/personajes/mujer_morada.png", "tex_mujer"),
        "sacristan": e("res://assets/N1salvando_la_historia_plaza/png/personajes/sacristan.png", "tex_sacristan"),
        "mateo": e("res://assets/N1salvando_la_historia_plaza/png/personajes/mateo.png", "tex_mateo"),
        "vecino": e("res://assets/N1salvando_la_historia_plaza/png/personajes/vecino_asustado.png", "tex_vecino"),
        "testigo": e("res://assets/N1salvando_la_historia_plaza/png/personajes/testigo.png", "tex_testigo"),
        "campana": e("res://assets/props/campana_cuerda.png", "tex_campana"),
        "destello": e("res://assets/props/destello_espadas.png", "tex_destello"),
    }

    dlg = {
        "hidalgo_pre": e("res://resources/dialogues/npc_hidalgo_plaza_pre.tres", "dlg_hidalgo_pre", "Resource"),
        "hidalgo_post": e("res://resources/dialogues/npc_hidalgo_plaza_post.tres", "dlg_hidalgo_post", "Resource"),
        "vecino_pre": e("res://resources/dialogues/npc_vecino_pre.tres", "dlg_vecino_pre", "Resource"),
        "vecino_post": e("res://resources/dialogues/npc_vecino_post.tres", "dlg_vecino_post", "Resource"),
        "tomas_pre": e("res://resources/dialogues/npc_don_tomas_pre.tres", "dlg_tomas_pre", "Resource"),
        "tomas_post": e("res://resources/dialogues/npc_don_tomas_post.tres", "dlg_tomas_post", "Resource"),
        "clara_pre": e("res://resources/dialogues/npc_dona_clara_pre.tres", "dlg_clara_pre", "Resource"),
        "clara_post": e("res://resources/dialogues/npc_dona_clara_post.tres", "dlg_clara_post", "Resource"),
        "mujer_pre": e("res://resources/dialogues/npc_mujer_morada_pre.tres", "dlg_mujer_pre", "Resource"),
        "mujer_post": e("res://resources/dialogues/npc_mujer_morada_post.tres", "dlg_mujer_post", "Resource"),
        "mateo_pre": e("res://resources/dialogues/npc_mateo_pre.tres", "dlg_mateo_pre", "Resource"),
        "mateo_post": e("res://resources/dialogues/npc_mateo_post.tres", "dlg_mateo_post", "Resource"),
        "sacristan_pre": e("res://resources/dialogues/npc_sacristan_pre.tres", "dlg_sacristan_pre", "Resource"),
        "sacristan_post": e("res://resources/dialogues/npc_sacristan_post.tres", "dlg_sacristan_post", "Resource"),
        "pers_a": e("res://resources/dialogues/event1_persuasion_a.tres", "dlg_pers_a", "Resource"),
        "pers_b": e("res://resources/dialogues/event1_persuasion_b.tres", "dlg_pers_b", "Resource"),
        "sorpresa": e("res://resources/dialogues/event1_sorpresa.tres", "dlg_sorpresa", "Resource"),
        "resolucion": e("res://resources/dialogues/event1_resolution.tres", "dlg_resolucion", "Resource"),
    }
    item = {
        "bolsa": e("res://resources/items/bolsa_monedas.tres", "item_bolsa", "Resource"),
        "cubeta": e("res://resources/items/cubeta_agua.tres", "item_cubeta", "Resource"),
    }

    grid = Grid(MAP_WIDTH, MAP_HEIGHT)
    paint_ground(grid)
    plaza = {(x, y) for y in range(12, 22) for x in range(25, 35)}
    north = {(x, y) for y in range(0, 12) for x in range(27, 33)}
    south = {(x, y) for y in range(22, MAP_HEIGHT) for x in range(27, 33)}
    west = {(x, y) for y in range(15, 20) for x in range(0, 25)}
    east = {(x, y) for y in range(15, 20) for x in range(35, MAP_WIDTH)}
    sidewalk = {(x, y) for y in range(11, 23) for x in range(24, 36)}
    paint_sidewalk(grid, sidewalk - plaza)
    paint_cobble(grid, plaza | north | south | west | east)
    # medallón central bajo la fuente/plaza
    for x, y in MEDALLION:
        pass
    grid.set(30, 17, MEDALLION[0])
    grid.set(31, 17, MEDALLION[1])
    grid.set(30, 18, MEDALLION[2])
    grid.set(31, 18, MEDALLION[3])
    paint_border(grid)

    scene.node("Event1", "Node2D", None, {
        "script": 'ExtResource("event1")',
        "persuasion_a": f'ExtResource("{dlg["pers_a"]}")',
        "persuasion_b": f'ExtResource("{dlg["pers_b"]}")',
        "surprise_dialogue": f'ExtResource("{dlg["sorpresa"]}")',
        "resolution_dialogue": f'ExtResource("{dlg["resolucion"]}")',
        "use_timer": "false",
        "texture_filter": "1",
    })
    scene.node("Spawns", "Node2D", ".")
    scene.node("SpawnDefault", "Marker2D", "Spawns", {"position": vec(480, 500)})
    scene.node("GroundLayer", "TileMapLayer", ".", {
        "z_index": "-10",
        "tile_map_data": f'PackedByteArray("{grid.data()}")',
        "tile_set": f'ExtResource("{ts}")',
    })
    add_perimeter(scene)

    scene.node("BuildingsLayer", "Node2D", ".", {"y_sort_enabled": "true"})
    add_house(scene, "BuildingsLayer", "CasaN1", tex["casa_n1"], 190, 188, 116)
    add_house(scene, "BuildingsLayer", "Taller", tex["taller"], 330, 171, 103, door=False)
    add_house(scene, "BuildingsLayer", "Posada", tex["posada"], 650, 188, 137)
    add_house(scene, "BuildingsLayer", "Parroquia", tex["iglesia"], 820, 188, 176)
    add_house(scene, "BuildingsLayer", "CasaS1", tex["casa_s1"], 140, 477, 94)
    add_house(scene, "BuildingsLayer", "Almacen", tex["almacen"], 332, 482, 84)
    add_house(scene, "BuildingsLayer", "CasaS2", tex["casa_s2"], 740, 468, 77)
    add_house(scene, "BuildingsLayer", "CasaS2B", tex["casa_s2b"], 880, 481, 93)

    add_fountain(scene, "BuildingsLayer", "Fuente", tex["fuente"], 600, 505)
    add_crates(scene, "BuildingsLayer", "CajasCallejon", tex["cajas"], 236, 508)
    add_barrel(scene, "BuildingsLayer", "BarrilCallejon", tex["barril"], 290, 500)

    add_farol(scene, "BuildingsLayer", "FarolNO", tex["farola"], 415, 215)
    add_farol(scene, "BuildingsLayer", "FarolNE", tex["farola"], 545, 215)
    add_farol(scene, "BuildingsLayer", "FarolSO", tex["farola"], 415, 345)
    add_farol(scene, "BuildingsLayer", "FarolSE", tex["farola"], 545, 345)
    add_bench(scene, "BuildingsLayer", "BancoNorte1", tex["banca"], 450, 205)
    add_bench(scene, "BuildingsLayer", "BancoNorte2", tex["banca"], 510, 205)
    add_bench(scene, "BuildingsLayer", "BancoSur1", tex["banca"], 450, 355, "up")
    add_bench(scene, "BuildingsLayer", "BancoSur2", tex["banca"], 510, 355, "up")
    add_pot(scene, "BuildingsLayer", "MacetaNO", tex["maceta_g"], 405, 225, 0.7)
    add_pot(scene, "BuildingsLayer", "MacetaNE", tex["maceta_g"], 555, 225, 0.7)
    add_pot(scene, "BuildingsLayer", "MacetaSO", tex["maceta_c"], 405, 335, 0.7)
    add_pot(scene, "BuildingsLayer", "MacetaSE", tex["maceta_c"], 555, 335, 0.7)

    for i, (x, y) in enumerate([
        (60, 90), (60, 260), (60, 430), (60, 520),
        (900, 90), (900, 260), (900, 430), (900, 520),
        (200, 60), (360, 60), (540, 60), (700, 60),
        (200, 530), (360, 530), (700, 530), (840, 530),
    ]):
        add_tree(scene, "BuildingsLayer", f"Arbol{i:02d}", tex["arbol"], x, y)

    for i, (x, y) in enumerate([
        (110, 300), (900, 300), (120, 420), (880, 420),
        (380, 230), (580, 230), (380, 360), (580, 360),
    ]):
        add_bush(scene, "BuildingsLayer", f"Arbusto{i:02d}", tex["arbusto"], x, y, 0.9)

    for i, (x, y) in enumerate([(100, 360), (860, 360), (300, 60), (660, 60)]):
        add_rock(scene, "BuildingsLayer", f"Roca{i:02d}", tex["rocas"], x, y)

    add_bush(scene, "BuildingsLayer", "CactusOeste", tex["cactus"], 50, 360, 0.85)
    add_bush(scene, "BuildingsLayer", "CactusEste", tex["cactus"], 910, 360, 0.85)
    add_bush(scene, "BuildingsLayer", "HelechoOeste", tex["helecho"], 200, 500, 0.9)
    add_bush(scene, "BuildingsLayer", "HelechoEste", tex["helecho"], 700, 510, 0.9)

    add_pickup(scene, "BuildingsLayer", "PickupBolsa", 236, 515, item["bolsa"], tex["costal"], 0.9)
    add_pickup(scene, "BuildingsLayer", "PickupCubeta", 540, 525, item["cubeta"], tex["cubeta"], 1.0)

    # Campana de la parroquia (interactuable tras hablar con el Sacristán)
    scene.node("Campana", "Area2D", "BuildingsLayer", {
        "position": vec(805, 195),
        "collision_layer": "4",
        "collision_mask": "0",
        "monitoring": "false",
        "script": 'ExtResource("interact_target")',
        "prompt_text": q("Tocar campana"),
        "sprite_texture": f'ExtResource("{tex["campana"]}")',
    })
    scene.node("CollisionShape2D", "CollisionShape2D", "BuildingsLayer/Campana", {
        "shape": 'SubResource("CircTarget")',
    })
    scene.node("Sprite2D", "Sprite2D", "BuildingsLayer/Campana", {
        "position": "Vector2(0, -44)",
    })
    scene.node("Prompt", "Label", "BuildingsLayer/Campana", {
        "visible": "false",
        "offset_left": "-64.0",
        "offset_top": "-92.0",
        "offset_right": "64.0",
        "offset_bottom": "-68.0",
        "horizontal_alignment": "1",
        "text": q("Tocar campana"),
    })

    # Ciudadanos
    scene.node("Ciudadanos", "Node2D", "BuildingsLayer", {"y_sort_enabled": "true"})
    add_npc(scene, "BuildingsLayer/Ciudadanos", "DonaClara", 300, 250,
            dlg["clara_pre"], dlg["clara_post"], tex["clara"], "Doña Clara")
    add_npc(scene, "BuildingsLayer/Ciudadanos", "DonTomas", 610, 250,
            dlg["tomas_pre"], dlg["tomas_post"], tex["testigo"], "Don Tomás")
    add_npc(scene, "BuildingsLayer/Ciudadanos", "Mateo", 620, 390,
            dlg["mateo_pre"], dlg["mateo_post"], tex["mateo"], "Mateo")
    add_npc(scene, "BuildingsLayer/Ciudadanos", "Sacristan", 800, 230,
            dlg["sacristan_pre"], dlg["sacristan_post"], tex["sacristan"], "Sacristán")
    add_npc(scene, "BuildingsLayer/Ciudadanos", "VecinoAsustado", 520, 500,
            dlg["vecino_pre"], dlg["vecino_post"], tex["vecino"], "Vecino Asustado")
    add_npc(scene, "BuildingsLayer/Ciudadanos", "MujerMorada", 250, 500,
            dlg["mujer_pre"], dlg["mujer_post"], tex["mujer"], "Mujer Morada")

    # Duelo central
    scene.node("Duelo", "Node2D", "BuildingsLayer", {"y_sort_enabled": "true"})
    add_duelist(scene, "BuildingsLayer/Duelo", "DuelistA", 432, 280, tex["morales"], -16, "Capitán Morales", "left")
    add_npc(scene, "BuildingsLayer/Duelo", "Hidalgo", 480, 280,
            dlg["hidalgo_pre"], dlg["hidalgo_post"], tex["hidalgo"], "Hidalgo")
    add_duelist(scene, "BuildingsLayer/Duelo", "DuelistB", 528, 280, tex["vargas"], 16, "Teniente Vargas", "right")

    scene.node("Player", None, "BuildingsLayer", {"position": vec(480, 500)}, instance="player")

    scene.node("DuelHazardZone", "Area2D", ".", {
        "position": vec(480, 280),
        "collision_layer": "0",
        "collision_mask": "1",
        "monitoring": "true",
        "monitorable": "false",
    })
    scene.node("CollisionShape2D", "CollisionShape2D", "DuelHazardZone", {
        "shape": 'SubResource("RectHazard")',
    })

    scene.node("Destello", "Sprite2D", ".", {
        "visible": "false",
        "z_index": "50",
        "position": vec(480, 280),
        "texture": f'ExtResource("{tex["destello"]}")',
        "scale": vec(1.5, 1.5),
    })

    scene.node("HUD", None, ".", instance="hud")
    scene.node("InventoryUI", None, ".", instance="inventory_ui")
    scene.node("PauseMenu", None, ".", instance="pause_menu")
    scene.node("TouchControls", None, ".", instance="touch_controls")

    out = ROOT / "scenes/events/event1/event1.tscn"
    out.write_text(scene.render(), encoding="utf-8")
    print("WROTE", out, out.stat().st_size, "bytes")


def add_duelist(
    scene: Scene,
    parent: str,
    name: str,
    x: float,
    y: float,
    tex: str,
    offset_x: int,
    label: str,
    side: str,
) -> None:
    path = f"{parent}/{name}"
    scene.node(name, "Area2D", parent, {
        "position": vec(x, y),
        "collision_layer": "4",
        "collision_mask": "0",
        "monitoring": "false",
        "script": 'ExtResource("interact_target")',
        "prompt_text": q("Hablar"),
        "sprite_texture": f'ExtResource("{tex}")',
    })
    scene.node("CollisionShape2D", "CollisionShape2D", path, {
        "position": vec(offset_x, -24),
        "shape": 'SubResource("CircTarget")',
    })
    scene.node("Sprite2D", "Sprite2D", path, {
        "position": "Vector2(0, -32)",
    })
    scene.node("Prompt", "Label", path, {
        "visible": "false",
        "offset_left": "-48.0",
        "offset_top": "-80.0",
        "offset_right": "48.0",
        "offset_bottom": "-56.0",
        "horizontal_alignment": "1",
        "text": q("Hablar"),
    })
    if side == "left":
        props = {
            "offset_left": "-140.0",
            "offset_top": "-64.0",
            "offset_right": "-4.0",
            "offset_bottom": "-46.0",
            "horizontal_alignment": "2",
        }
    else:
        props = {
            "offset_left": "4.0",
            "offset_top": "-64.0",
            "offset_right": "140.0",
            "offset_bottom": "-46.0",
            "horizontal_alignment": "0",
        }
    props.update({
        "theme_override_colors/font_outline_color": "Color(0, 0, 0, 0.85)",
        "theme_override_constants/outline_size": "4",
        "theme_override_font_sizes/font_size": "11",
        "text": q(label),
    })
    scene.node("Nombre", "Label", path, props)


def main() -> None:
    build_overworld_map()
    build_event1()


if __name__ == "__main__":
    main()
