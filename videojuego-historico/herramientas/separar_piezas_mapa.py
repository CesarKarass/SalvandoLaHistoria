#!/usr/bin/env python3
"""Separa Mapa Slavando la historia.pxo.png en piezas sueltas (un edificio por PNG).

El dibujo es una hoja de referencia: cada edificio está sobre fondo transparente,
así que se recorta por componentes conexas (8-vecindad) agrupando los trozos que
estén a pocos píxeles para no partir una casa en pedazos.

Los barriles y la figura del patio de la muralla están pintados SOBRE el suelo
lila, así que no son componentes aparte: se recortan con la tabla PROPS_MURALLA
y se borran del PNG de la muralla (rellenando con el color del suelo).

Uso:
    python3 herramientas/separar_piezas_mapa.py --dry-run   # solo estadísticas
    python3 herramientas/separar_piezas_mapa.py             # escribe los PNG

Salida:
    arte/mapa_piezas/pieza_NN.png       un PNG por pieza, recortado al ras
    arte/mapa_piezas/manifest.json      x, y, ancho, alto y área de cada pieza
    arte/mapa_piezas/_preview.png       hoja de contacto con números

No toca el PNG original.
"""

from __future__ import annotations

import argparse
import json
from pathlib import Path

from collections import deque

from PIL import Image, ImageDraw

RAIZ = Path(__file__).resolve().parent.parent
ORIGEN = RAIZ / "arte" / "edificios" / "pixelorama" / "Mapa Slavando la historia.pxo.png"
DESTINO = RAIZ / "arte" / "mapa_piezas"

AREA_MINIMA = 80      # píxeles opacos: debajo de esto es polvo
HUECO_MAXIMO = 4      # px de separación para unir dos trozos en una pieza
MARGEN = 2            # px de aire alrededor de cada pieza al recortar

SUELO = (205, 185, 222, 255)  # lila del patio de la muralla
FONDO_PROP = {
    SUELO,
    (158, 152, 166, 255),
    (101, 97, 107, 255),
    (127, 125, 129, 255),
    (173, 173, 173, 255),
}

# Rectángulos generosos alrededor de cada prop; el bbox real se calcula
# buscando lo que no es suelo dentro de ellos.
PROPS_MURALLA = [
    ("Barril1", (948, 640, 974, 668)),
    ("Barril2", (974, 653, 999, 680)),
    ("Barril3", (951, 673, 977, 700)),
    ("Figura", (998, 648, 1022, 689)),
    ("Barril4", (1558, 545, 1583, 573)),
    ("Barril5", (1581, 555, 1608, 584)),
]


def componentes(ancho: int, alto: int, alfa: bytes) -> list[int]:
    """Etiquetado de componentes conexas por 8-vecindad con union-find."""
    total = ancho * alto
    etiquetas = [0] * total
    padre: list[int] = [0]
    siguiente = 1

    def buscar(x: int) -> int:
        while padre[x] != x:
            padre[x] = padre[padre[x]]
            x = padre[x]
        return x

    def unir(a: int, b: int) -> None:
        ra = buscar(a)
        rb = buscar(b)
        if ra != rb:
            padre[rb] = ra

    for y in range(alto):
        base = y * ancho
        for x in range(ancho):
            i = base + x
            if alfa[i] == 0:
                continue
            vecinos: list[int] = []
            if x > 0 and alfa[i - 1] > 0:
                vecinos.append(etiquetas[i - 1])
            if y > 0:
                if x > 0 and alfa[i - ancho - 1] > 0:
                    vecinos.append(etiquetas[i - ancho - 1])
                if alfa[i - ancho] > 0:
                    vecinos.append(etiquetas[i - ancho])
                if x + 1 < ancho and alfa[i - ancho + 1] > 0:
                    vecinos.append(etiquetas[i - ancho + 1])
            if not vecinos:
                padre.append(siguiente)
                etiquetas[i] = siguiente
                siguiente += 1
            else:
                menor = min(vecinos)
                etiquetas[i] = menor
                for v in vecinos:
                    unir(menor, v)

    finales: dict[int, int] = {}
    for i in range(total):
        if etiquetas[i] == 0:
            continue
        raiz = buscar(etiquetas[i])
        if raiz not in finales:
            finales[raiz] = len(finales) + 1
        etiquetas[i] = finales[raiz]
    return etiquetas


def cajas(ancho: int, alto: int, etiquetas: list[int], cuantas: int) -> list[dict]:
    datos = [{"x0": ancho, "y0": alto, "x1": -1, "y1": -1, "area": 0} for _ in range(cuantas + 1)]
    for y in range(alto):
        base = y * ancho
        for x in range(ancho):
            e = etiquetas[base + x]
            if e == 0:
                continue
            d = datos[e]
            d["area"] += 1
            if x < d["x0"]:
                d["x0"] = x
            if x > d["x1"]:
                d["x1"] = x
            if y < d["y0"]:
                d["y0"] = y
            if y > d["y1"]:
                d["y1"] = y
    return datos[1:]


def dentro_de(a: dict, b: dict) -> bool:
    """True si la caja `a` está completamente contenida en `b`."""
    return (
        b["x0"] <= a["x0"]
        and a["x1"] <= b["x1"]
        and b["y0"] <= a["y0"]
        and a["y1"] <= b["y1"]
        and a["area"] < b["area"]
    )


def agrupar(cajas_lista: list[dict]) -> list[dict]:
    """Une cajas separadas por pocos píxeles (trozos de una misma casa)."""
    cajas_lista = [dict(c) for c in cajas_lista if c["area"] >= AREA_MINIMA]
    cambio = True
    while cambio:
        cambio = False
        for i in range(len(cajas_lista)):
            for j in range(i + 1, len(cajas_lista)):
                a, b = cajas_lista[i], cajas_lista[j]
                if dentro_de(a, b) or dentro_de(b, a):
                    continue
                if (
                    a["x0"] - HUECO_MAXIMO <= b["x1"]
                    and b["x0"] - HUECO_MAXIMO <= a["x1"]
                    and a["y0"] - HUECO_MAXIMO <= b["y1"]
                    and b["y0"] - HUECO_MAXIMO <= a["y1"]
                ):
                    cajas_lista[i] = {
                        "x0": min(a["x0"], b["x0"]),
                        "y0": min(a["y0"], b["y0"]),
                        "x1": max(a["x1"], b["x1"]),
                        "y1": max(a["y1"], b["y1"]),
                        "area": a["area"] + b["area"],
                    }
                    del cajas_lista[j]
                    cambio = True
                    break
            if cambio:
                break
    cajas_lista.sort(key=lambda c: (c["y0"] // 40, c["x0"]))
    return cajas_lista


def props(imagen: Image.Image) -> list[dict]:
    """Recorta barriles y figura del patio y les quita el fondo (suelo y muro)."""
    px = imagen.load()
    salida: list[dict] = []
    for nombre, rect in PROPS_MURALLA:
        ax, ay, bx, by = rect
        ancho, alto = bx - ax + 1, by - ay + 1
        trozo = Image.new("RGBA", (ancho, alto), (0, 0, 0, 0))
        destino = trozo.load()
        for y in range(alto):
            for x in range(ancho):
                destino[x, y] = px[ax + x, ay + y]
        # Fondo conectado al borde del recorte -> transparente.
        fuera = [[False] * ancho for _ in range(alto)]
        cola: deque[tuple[int, int]] = deque()
        for x in range(ancho):
            for y in (0, alto - 1):
                if destino[x, y] in FONDO_PROP and not fuera[y][x]:
                    fuera[y][x] = True
                    cola.append((x, y))
        for y in range(alto):
            for x in (0, ancho - 1):
                if destino[x, y] in FONDO_PROP and not fuera[y][x]:
                    fuera[y][x] = True
                    cola.append((x, y))
        while cola:
            x, y = cola.popleft()
            for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                nx, ny = x + dx, y + dy
                if 0 <= nx < ancho and 0 <= ny < alto and not fuera[ny][nx]:
                    if destino[nx, ny] in FONDO_PROP:
                        fuera[ny][nx] = True
                        cola.append((nx, ny))
        xs: list[int] = []
        ys: list[int] = []
        for y in range(alto):
            for x in range(ancho):
                if fuera[y][x]:
                    destino[x, y] = (0, 0, 0, 0)
                else:
                    xs.append(x)
                    ys.append(y)
        if not xs:
            continue
        x0, y0, x1, y1 = min(xs), min(ys), max(xs), max(ys)
        limpio = trozo.crop((x0, y0, x1 + 1, y1 + 1))
        # Recorta las líneas sueltas del muro que asoman a los lados (1-2 px).
        datos = limpio.load()
        ancho_l, alto_l = limpio.size
        columnas = [sum(1 for y in range(alto_l) if datos[x, y][3] > 0) for x in range(ancho_l)]
        filas = [sum(1 for x in range(ancho_l) if datos[x, y][3] > 0) for y in range(alto_l)]
        ix0 = next((x for x in range(ancho_l) if columnas[x] > 2), 0)
        ix1 = next((x for x in range(ancho_l - 1, -1, -1) if columnas[x] > 2), ancho_l - 1)
        iy0 = next((y for y in range(alto_l) if filas[y] > 2), 0)
        iy1 = next((y for y in range(alto_l - 1, -1, -1) if filas[y] > 2), alto_l - 1)
        limpio = limpio.crop((ix0, iy0, ix1 + 1, iy1 + 1))
        salida.append(
            {
                "nombre": nombre,
                "imagen": limpio,
                "x0": ax + x0,
                "y0": ay + y0,
                "x1": ax + x0 + limpio.width - 1,
                "y1": ay + y0 + limpio.height - 1,
            }
        )
    return salida


def main() -> int:
    parser = argparse.ArgumentParser(description="Separa el dibujo del mapa en piezas.")
    parser.add_argument("--dry-run", action="store_true", help="solo imprime estadísticas")
    args = parser.parse_args()

    imagen = Image.open(ORIGEN).convert("RGBA")
    ancho, alto = imagen.size
    alfa = imagen.getchannel("A").tobytes()
    etiquetas = componentes(ancho, alto, alfa)
    cuantas = max(etiquetas)
    lista = agrupar(cajas(ancho, alto, etiquetas, cuantas))
    props_lista = props(imagen)

    print(f"{ORIGEN.name}: {ancho}x{alto}, {cuantas} componentes -> {len(lista)} piezas + {len(props_lista)} props")
    for i, c in enumerate(lista, 1):
        print(
            f"  {i:02d}: x={c['x0']:4d} y={c['y0']:4d} "
            f"{c['x1'] - c['x0'] + 1:4d}x{c['y1'] - c['y0'] + 1:<4d} area={c['area']}"
        )
    for i, p in enumerate(props_lista, len(lista) + 1):
        print(f"  {i:02d}: {p['nombre']:<8} x={p['x0']:4d} y={p['y0']:4d} "
              f"{p['x1'] - p['x0'] + 1}x{p['y1'] - p['y0'] + 1}")

    if args.dry_run:
        return 0

    DESTINO.mkdir(parents=True, exist_ok=True)
    manifiesto = {"origen": ORIGEN.name, "ancho": ancho, "alto": alto, "piezas": []}
    for i, c in enumerate(lista, 1):
        x0 = max(0, c["x0"] - MARGEN)
        y0 = max(0, c["y0"] - MARGEN)
        x1 = min(ancho - 1, c["x1"] + MARGEN)
        y1 = min(alto - 1, c["y1"] + MARGEN)
        recorte = imagen.crop((x0, y0, x1 + 1, y1 + 1))
        # Borra los props que caen dentro de esta pieza (patio de la muralla).
        for p in props_lista:
            if x0 <= p["x0"] and p["x1"] <= x1 and y0 <= p["y0"] and p["y1"] <= y1:
                recorte.paste(
                    SUELO,
                    (p["x0"] - x0, p["y0"] - y0, p["x1"] - x0 + 1, p["y1"] - y0 + 1),
                )
        nombre = f"pieza_{i:02d}.png"
        recorte.save(DESTINO / nombre)
        manifiesto["piezas"].append(
            {
                "archivo": nombre,
                "x": x0,
                "y": y0,
                "ancho": x1 - x0 + 1,
                "alto": y1 - y0 + 1,
                "area": c["area"],
            }
        )
        print(f"  -> {nombre}  {x1 - x0 + 1}x{y1 - y0 + 1}")

    for i, p in enumerate(props_lista, len(lista) + 1):
        nombre = f"pieza_{i:02d}.png"
        p["imagen"].save(DESTINO / nombre)
        manifiesto["piezas"].append(
            {
                "archivo": nombre,
                "x": p["x0"],
                "y": p["y0"],
                "ancho": p["x1"] - p["x0"] + 1,
                "alto": p["y1"] - p["y0"] + 1,
                "prop": p["nombre"],
            }
        )
        print(f"  -> {nombre}  {p['x1'] - p['x0'] + 1}x{p['y1'] - p['y0'] + 1} ({p['nombre']})")

    (DESTINO / "manifest.json").write_text(json.dumps(manifiesto, indent=2, ensure_ascii=False))

    vista = imagen.copy()
    tenue = Image.new("RGBA", vista.size, (255, 255, 255, 150))
    vista = Image.alpha_composite(vista, tenue)
    dibujo = ImageDraw.Draw(vista)
    for i, c in enumerate(lista, 1):
        dibujo.rectangle([c["x0"], c["y0"], c["x1"], c["y1"]], outline=(200, 30, 30, 255), width=2)
        dibujo.text((c["x0"] + 4, c["y0"] + 4), str(i), fill=(20, 20, 20, 255))
    for i, p in enumerate(props_lista, len(lista) + 1):
        dibujo.rectangle([p["x0"], p["y0"], p["x1"], p["y1"]], outline=(30, 90, 200, 255), width=2)
        dibujo.text((p["x0"], p["y0"] - 12), str(i), fill=(20, 20, 20, 255))
    vista.save(DESTINO / "_preview.png")
    print(f"escrito {DESTINO.relative_to(RAIZ)}/ ({len(lista) + len(props_lista)} piezas)")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
