#!/usr/bin/env python3
"""Genera los sprites de Villa, Allende, Aldama y el opositor del Nivel 1.

Salen de los NPC existentes (Vargas y el testigo) con cambios de paleta y
accesorios dibujados a mano. Se corren desde la carpeta del proyecto:

    python3 herramientas/generar_personajes_nivel1.py
"""

from pathlib import Path

from PIL import Image

RAIZ = Path(__file__).resolve().parent.parent
NPC = RAIZ / "arte" / "personajes" / "npc"
SALIDA = RAIZ / "arte" / "personajes" / "nivel1"


def cambiar_color(imagen: Image.Image, mapa: dict[tuple[int, int, int], tuple[int, int, int]]) -> Image.Image:
    """Sustituye colores exactos (con tolerancia) por otros."""
    px = imagen.load()
    for y in range(imagen.height):
        for x in range(imagen.width):
            r, g, b, a = px[x, y]
            if a < 200:
                continue
            for (o1, o2, o3), (n1, n2, n3) in mapa.items():
                if abs(r - o1) <= 6 and abs(g - o2) <= 6 and abs(b - o3) <= 6:
                    px[x, y] = (n1, n2, n3, a)
                    break
    return imagen


def pintar(px, x: int, y: int, color: tuple[int, int, int, int]) -> None:
    """Pinta sólo sobre píxeles opacos del personaje."""
    if 0 <= x < 64 and 0 <= y < 64 and px[x, y][3] > 200:
        px[x, y] = color


def linea(px, x0: int, y0: int, x1: int, y1: int, color, grosor: int = 2) -> None:
    pasos = max(abs(x1 - x0), abs(y1 - y0))
    for i in range(pasos + 1):
        t = i / max(pasos, 1)
        x = round(x0 + (x1 - x0) * t)
        y = round(y0 + (y1 - y0) * t)
        for d in range(grosor):
            pintar(px, x, y + d, color)


ROJO = (0x9D, 0x2B, 0x23, 255)
ORO = (0xD4, 0xA0, 0x24, 255)
CORREA = (0x2A, 0x16, 0x0C, 255)
ALA = (0x53, 0x35, 0x22, 255)
COPA = (0x3C, 0x24, 0x16, 255)


def allende() -> Image.Image:
    im = cambiar_color(
        Image.open(NPC / "teniente_vargas.png").convert("RGBA"),
        {
            (0x3F, 0x51, 0x7A): (0x22, 0x30, 0x5E),
            (0x2B, 0x3C, 0x63): (0x18, 0x22, 0x45),
            (0x39, 0x5B, 0x98): (0x2C, 0x3F, 0x7C),
        },
    )
    px = im.load()
    for x in range(28, 37):
        pintar(px, x, 32, ROJO)
    for x in (25, 26, 38, 39):
        for y in (32, 33):
            pintar(px, x, y, ORO)
    for x in range(29, 36):
        pintar(px, x, 45, ROJO)
    return im


def aldama() -> Image.Image:
    im = cambiar_color(
        Image.open(NPC / "teniente_vargas.png").convert("RGBA"),
        {
            (0x3F, 0x51, 0x7A): (0x2F, 0x4A, 0x30),
            (0x2B, 0x3C, 0x63): (0x21, 0x36, 0x23),
            (0x39, 0x5B, 0x98): (0x41, 0x66, 0x3F),
        },
    )
    px = im.load()
    for y in (36, 39, 42):
        for x in range(31, 34):
            pintar(px, x, y, ORO)
    return im


def opositor() -> Image.Image:
    im = cambiar_color(
        Image.open(NPC / "vecino_asustado.png").convert("RGBA"),
        {
            (0x4B, 0x3F, 0x32): (0x39, 0x3A, 0x3A),
            (0x5D, 0x45, 0x31): (0x48, 0x49, 0x49),
            (0x45, 0x31, 0x21): (0x33, 0x34, 0x34),
        },
    )
    px = im.load()
    for i in range(13):
        pintar(px, 26 + i, 46 - i, ROJO)
        pintar(px, 27 + i, 46 - i, ROJO)
    return im


def villa() -> Image.Image:
    im = Image.open(NPC / "testigo.png").convert("RGBA")
    px = im.load()
    for y in range(21, 27):
        for x in range(15, 50):
            dx = (x - 32) / 16.0
            dy = (y - 24.2) / 1.9
            if dx * dx + dy * dy <= 1.0:
                pintar(px, x, y, ALA)
    for y in range(14, 23):
        for x in range(26, 39):
            dx = (x - 32) / 6.2
            dy = (y - 18.4) / 3.0
            if dx * dx + dy * dy <= 1.0:
                pintar(px, x, y, COPA)
    for x in range(19, 46):
        pintar(px, x, 24, ROJO)
    linea(px, 28, 33, 34, 46, CORREA)
    linea(px, 37, 33, 31, 46, CORREA)
    for x, y in ((29, 36), (31, 39), (33, 42), (36, 36), (34, 39), (32, 42)):
        pintar(px, x, y, ROJO)
    return im


def main() -> None:
    SALIDA.mkdir(parents=True, exist_ok=True)
    for nombre, imagen in (
        ("allende", allende()),
        ("aldama", aldama()),
        ("villa", villa()),
        ("opositor", opositor()),
    ):
        imagen.save(SALIDA / f"{nombre}.png")
        print(f"arte/personajes/nivel1/{nombre}.png")


if __name__ == "__main__":
    main()
