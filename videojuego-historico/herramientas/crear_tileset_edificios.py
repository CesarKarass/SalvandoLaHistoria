#!/usr/bin/env python3
"""Genera el juego único de piezas alineadas a 16 px y su TileSet.

Lee `arte/mapa_piezas/manifest.json` (recortes al ras), rellena cada pieza a un
lienzo múltiplo de 16 con el edificio pegado abajo, y escribe:

  arte/mapa_piezas/alineado/pieza_NN.png     piezas con rejilla
  arte/mapa_piezas/alineado/manifest_alineado.json
  arte/tilesets/tileset_edificios_dibujo.tres  TileSet de 16 px, un tile
                                                multi-celda por edificio

Uso: python3 herramientas/crear_tileset_edificios.py
"""
from __future__ import annotations

import json
from pathlib import Path

from PIL import Image

RAIZ = Path(__file__).resolve().parent.parent
PIEZAS = RAIZ / "arte" / "mapa_piezas"
ALINEADO = PIEZAS / "alineado"
TILESET = RAIZ / "arte" / "tilesets" / "tileset_edificios_dibujo.tres"
LADO = 16

# Nombre de cada pieza, en el orden de los recortes (pieza_01..pieza_14).
NOMBRES = {
    "pieza_01": "MercadoGeneral",
    "pieza_02": "Farmacia",
    "pieza_03": "CasaPiedra",
    "pieza_04": "LaCantina",
    "pieza_05": "CasaMadera",
    "pieza_06": "ArcoFortaleza",
    "pieza_07": "FachadaMostaza",
    "pieza_08": "FachadaTerracotaA",
    "pieza_09": "FachadaTerracotaPuerta",
    "pieza_10": "FachadaBaja",
    "pieza_11": "Muralla",
    "pieza_12": "FachadaMostazaPuerta",
    "pieza_13": "FachadaTerracotaB",
    "pieza_14": "FachadaTerracotaPuertaB",
    "pieza_15": "BarrilPatio1",
    "pieza_16": "BarrilPatio2",
    "pieza_17": "BarrilPatio3",
    "pieza_18": "FiguraSacerdote",
    "pieza_19": "BarrilMuro1",
    "pieza_20": "BarrilMuro2",
}


def redondear(valor: int) -> int:
    return ((valor + LADO - 1) // LADO) * LADO


def main() -> int:
    datos = json.loads((PIEZAS / "manifest.json").read_text())
    ALINEADO.mkdir(parents=True, exist_ok=True)

    ext: list[str] = []
    sub: list[str] = []
    fuentes: list[str] = []
    manifiesto = {"lado": LADO, "piezas": []}

    for i, p in enumerate(datos["piezas"], 1):
        origen = PIEZAS / p["archivo"]
        base = origen.stem
        imagen = Image.open(origen).convert("RGBA")
        ancho, alto = imagen.size
        celdas = (redondear(ancho) // LADO, redondear(alto) // LADO)
        lienzo = Image.new("RGBA", (celdas[0] * LADO, celdas[1] * LADO), (0, 0, 0, 0))
        lienzo.paste(imagen, ((lienzo.width - ancho) // 2, lienzo.height - alto))
        destino = ALINEADO / f"{base}.png"
        lienzo.save(destino)

        ext.append(
            f'[ext_resource type="Texture2D" path="res://arte/mapa_piezas/alineado/{base}.png" '
            f'id="{i}_tex"]'
        )
        sub.append(
            "\n".join(
                [
                    f'[sub_resource type="TileSetAtlasSource" id="fuente_{i}"]',
                    f'resource_name = "{NOMBRES.get(base, base)}"',
                    f'texture = ExtResource("{i}_tex")',
                    f"0:0/size_in_atlas = Vector2i({celdas[0]}, {celdas[1]})",
                    f"0:0/y_sort_origin = {celdas[1] * LADO - 8}",
                    "0:0/0 = 0",
                ]
            )
        )
        fuentes.append(f'sources/{i} = SubResource("fuente_{i}")')
        manifiesto["piezas"].append(
            {
                "archivo": f"arte/mapa_piezas/alineado/{base}.png",
                "nombre": NOMBRES.get(base, base),
                "ancho": celdas[0] * LADO,
                "alto": celdas[1] * LADO,
                "celdas": [celdas[0], celdas[1]],
                "origen_x": p["x"],
                "origen_y": p["y"],
            }
        )
        print(f"{p['archivo']} -> alineado/{base}.png  {celdas[0]}x{celdas[1]} celdas")

    contenido = "\n".join(
        ['[gd_resource type="TileSet" format=3]', ""]
        + ext
        + [""]
        + sub
        + ["", "[resource]", "tile_size = Vector2i(16, 16)", *fuentes, ""]
    )
    TILESET.write_text(contenido)
    (ALINEADO / "manifest_alineado.json").write_text(
        json.dumps(manifiesto, indent=2, ensure_ascii=False)
    )
    print("escrito", TILESET.relative_to(RAIZ))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
