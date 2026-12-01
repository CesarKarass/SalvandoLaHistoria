#!/usr/bin/env python3
"""Render aproximado de una escena .tscn a PNG para revisar composición.

No sustituye al editor de Godot: dibuja TileMapLayer, Sprite2D e instancias
conocidas (NPC, pickup, player) respetando posición, offset, escala y y-sort.
Sirve como herramienta de revisión rápida del mapa.

Uso:
    python3 herramientas/vista_previa_escena.py
"""
from __future__ import annotations

import base64
import re
import struct
from pathlib import Path

from PIL import Image, ImageDraw

ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT / "herramientas/vistas_previas"
OUT.mkdir(parents=True, exist_ok=True)

EXT_RE = re.compile(r'\[ext_resource .*?path="([^"]+)".*?id="([^"]+)"\]')
NODE_RE = re.compile(
    r'\[node name="([^"]+)"'
    r'(?: type="([^"]+)")?'
    r'(?: parent="([^"]+)")?'
    r'(?: instance=ExtResource\("([^"]+)"\))?\]'
)
VEC_RE = re.compile(r"Vector2\(([-0-9.]+), ([-0-9.]+)\)")
EXTREF_RE = re.compile(r'ExtResource\("([^"]+)"\)')
COLOR_RE = re.compile(r"Color\(([-0-9.]+), ([-0-9.]+), ([-0-9.]+)(?:, ([-0-9.]+))?\)")


class Node:
    def __init__(self, name, type_, parent, instance):
        self.name = name
        self.type = type_
        self.parent = parent
        self.instance = instance
        self.props: dict[str, str] = {}
        self.children: list[Node] = []
        self.path = ""
        self.world = (0.0, 0.0)
        self.scale = (1.0, 1.0)


def parse_scene(path: Path) -> tuple[dict[str, str], list[Node]]:
    ext: dict[str, str] = {}
    nodes: list[Node] = []
    current: Node | None = None
    for raw in path.read_text(encoding="utf-8").splitlines():
        line = raw.strip()
        m = EXT_RE.match(line)
        if m:
            ext[m.group(2)] = m.group(1)
            continue
        m = NODE_RE.match(line)
        if m:
            current = Node(m.group(1), m.group(2), m.group(3), m.group(4))
            nodes.append(current)
            continue
        if current is not None and "=" in line and not line.startswith("["):
            key, value = line.split("=", 1)
            current.props[key.strip()] = value.strip()
    return ext, nodes


def resolve(value: str, ext: dict[str, str]) -> str:
    m = EXTREF_RE.search(value or "")
    return ext.get(m.group(1), "") if m else (value or "")


def vec(value: str, default=(0.0, 0.0)) -> tuple[float, float]:
    m = VEC_RE.search(value or "")
    return (float(m.group(1)), float(m.group(2))) if m else default


def color(value: str, default=(255, 255, 255, 255)):
    m = COLOR_RE.search(value or "")
    if not m:
        return default
    a = float(m.group(4)) if m.group(4) is not None else 1.0
    return (int(float(m.group(1)) * 255), int(float(m.group(2)) * 255),
            int(float(m.group(3)) * 255), int(a * 255))


def build_tree(nodes: list[Node]) -> Node:
    root = nodes[0]
    root.path = "."
    by_path = {".": root}
    for node in nodes[1:]:
        parent = by_path.get(node.parent or ".")
        if parent is None:
            continue
        node.path = node.name if parent.path == "." else parent.path + "/" + node.name
        by_path[node.path] = node
        parent.children.append(node)
    return root


def global_pos(node: Node) -> tuple[float, float]:
    x, y = vec(node.props.get("position", "Vector2(0, 0)"))
    sx, sy = vec(node.props.get("scale", "Vector2(1, 1)"), (1.0, 1.0))
    parent = getattr(node, "_parent", None)
    if parent is None:
        return x, y
    px, py = global_pos(parent)
    psx, psy = getattr(parent, "_scale", (1.0, 1.0))
    return px + x * psx, py + y * psy


def global_scale(node: Node) -> tuple[float, float]:
    sx, sy = vec(node.props.get("scale", "Vector2(1, 1)"), (1.0, 1.0))
    parent = getattr(node, "_parent", None)
    if parent is None:
        return sx, sy
    px, py = global_scale(parent)
    return px * sx, py * sy


def prepare(node: Node, parent: Node | None = None) -> None:
    node._parent = parent  # type: ignore[attr-defined]
    node.world = global_pos(node)
    node.scale = global_scale(node)
    for child in node.children:
        prepare(child, node)


def load_texture(path: str) -> Image.Image | None:
    if not path.startswith("res://"):
        return None
    file = ROOT / path.replace("res://", "")
    if not file.exists():
        return None
    try:
        return Image.open(file).convert("RGBA")
    except Exception:
        return None


def draw_texture(canvas: Image.Image, tex: Image.Image, node: Node,
                 offset: tuple[float, float] = (0.0, 0.0),
                 centered: bool = True, modulate=(255, 255, 255, 255)) -> None:
    gx, gy = node.world
    ox, oy = vec(node.props.get("offset", "Vector2(0, 0)"))
    sx, sy = node.scale
    w = max(1, int(round(tex.width * sx)))
    h = max(1, int(round(tex.height * sy)))
    if node.props.get("centered", "true") == "false":
        centered = False
    left = gx + ox + offset[0]
    top = gy + oy + offset[1]
    if centered:
        left -= w / 2
        top -= h / 2
    scaled = tex.resize((w, h), Image.NEAREST)
    if modulate != (255, 255, 255, 255):
        alpha = scaled.getchannel("A").point(lambda a: a * modulate[3] // 255)
        scaled.putalpha(alpha)
    canvas.alpha_composite(scaled, (int(round(left)), int(round(top))))


def draw_tilemap(canvas: Image.Image, node: Node, ext: dict[str, str]) -> None:
    raw = node.props.get("tile_map_data", "")
    m = re.search(r'PackedByteArray\("([^"]*)"\)', raw)
    if not m:
        return
    data = base64.b64decode(m.group(1))
    ts_path = ext.get("tileset", "res://arte/tilesets/tileset_colonial.tres")
    ts_file = ROOT / ts_path.replace("res://", "")
    ts_text = ts_file.read_text(encoding="utf-8") if ts_file.exists() else ""
    tex_path = re.search(r'path="([^"]+)"', ts_text)
    tileset = load_texture(tex_path.group(1)) if tex_path else None
    if tileset is None:
        return
    gx, gy = node.world
    sx, sy = node.scale
    for off in range(2, len(data) - 11, 12):
        x, y, _source, ax, ay, _alt = struct.unpack_from("<hhhhhh", data, off)
        tile = tileset.crop((ax * 16, ay * 16, ax * 16 + 16, ay * 16 + 16))
        if sx != 1.0 or sy != 1.0:
            tile = tile.resize((int(16 * sx), int(16 * sy)), Image.NEAREST)
        canvas.alpha_composite(tile, (int(gx + x * 16 * sx), int(gy + y * 16 * sy)))


def render_node(canvas: Image.Image, node: Node, ext: dict[str, str]) -> None:
    if node.type == "TileMapLayer":
        draw_tilemap(canvas, node, ext)

    if node.instance:
        instance_path = ext.get(node.instance, "")
        if instance_path.endswith("npc.tscn"):
            tex = load_texture(resolve(node.props.get("sprite_texture", ""), ext))
            if tex is not None:
                draw_texture(canvas, tex, node, offset=(0, -32))
            return
        if instance_path.endswith("pickup.tscn"):
            tex = load_texture(resolve(node.props.get("sprite_texture", ""), ext))
            if tex is not None:
                draw_texture(canvas, tex, node, offset=(0, -8))
            return
        if instance_path.endswith("player.tscn"):
            draw_player(canvas, node)
            return
        if instance_path.endswith("overworld_map.tscn"):
            sub_ext, sub_nodes = parse_scene(ROOT / instance_path.replace("res://", ""))
            sub_root = build_tree(sub_nodes)
            prepare(sub_root, node)
            render_children(canvas, sub_root, {**ext, **sub_ext})
            return

    if node.type == "Sprite2D":
        tex = load_texture(resolve(node.props.get("texture", ""), ext))
        if tex is not None:
            mod = color(node.props.get("modulate", ""))
            draw_texture(canvas, tex, node, modulate=mod)

    render_children(canvas, node, ext)


def draw_player(canvas: Image.Image, node: Node) -> None:
    tex = load_texture("res://arte/personajes/jugador/jugador_quieto_respaldo.png")
    if tex is None:
        return
    frame = tex.crop((0, 0, 64, 64))
    draw_texture(canvas, frame, node, offset=(0, -22))


def render_children(canvas: Image.Image, node: Node, ext: dict[str, str]) -> None:
    children = list(node.children)
    if node.props.get("y_sort_enabled", "false") == "true":
        children.sort(key=lambda c: c.world[1])
    for child in children:
        render_node(canvas, child, ext)


def render(scene: Path, out_name: str, size=(960, 544)) -> None:
    ext, nodes = parse_scene(scene)
    root = build_tree(nodes)
    prepare(root)
    canvas = Image.new("RGBA", size, (22, 48, 66, 255))
    render_node(canvas, root, ext)
    out = OUT / out_name
    canvas.convert("RGB").save(out)
    print("WROTE", out)


def main() -> None:
    render(ROOT / "escenas/mapa_general/mapa_general.tscn", "overworld_preview.png")
    render(ROOT / "escenas/niveles/nivel_01_plaza_dolores/nivel_01_plaza_dolores.tscn", "event1_preview.png")


if __name__ == "__main__":
    main()
