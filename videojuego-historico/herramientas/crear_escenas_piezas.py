#!/usr/bin/env python3
"""Genera las escenas de las piezas del dibujo y la hoja de referencia.

Lee `arte/mapa_piezas/manifest.json` y escribe:

  escenas/mapa_piezas/<Nombre>.tscn          una escena por pieza, con el
                                             pivote en los pies
  escenas/mapa_general/dibujo_referencia.tscn  todas las piezas en sus
                                             coordenadas originales

Uso: python3 herramientas/crear_escenas_piezas.py
"""
from __future__ import annotations

import json
import sys
from pathlib import Path

RAIZ = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(Path(__file__).resolve().parent))
from crear_tileset_edificios import NOMBRES  # noqa: E402

PIEZAS = RAIZ / "arte" / "mapa_piezas"
ESCENAS = RAIZ / "escenas" / "mapa_piezas"
REFERENCIA = RAIZ / "escenas" / "mapa_general" / "dibujo_referencia.tscn"


def escena_pieza(nombre: str, textura: str, alto: float) -> str:
    return "\n".join(
        [
            "[gd_scene load_steps=2 format=3]",
            "",
            f'[ext_resource type="Texture2D" path="res://arte/mapa_piezas/{textura}" id="1_textura"]',
            "",
            f'[node name="{nombre}" type="Node2D"]',
            "",
            '[node name="Sprite" type="Sprite2D" parent="."]',
            f"offset = Vector2(0, {-alto / 2:g})",
            'texture = ExtResource("1_textura")',
            "",
        ]
    )


def main() -> int:
    datos = json.loads((PIEZAS / "manifest.json").read_text())
    ESCENAS.mkdir(parents=True, exist_ok=True)
    for viejo in ESCENAS.glob("*.tscn"):
        viejo.unlink()

    ext: list[str] = []
    nodos: list[str] = []
    for i, p in enumerate(datos["piezas"], 1):
        base = Path(p["archivo"]).stem
        nombre = NOMBRES.get(base, base)
        alto = float(p["alto"])
        (ESCENAS / f"{nombre}.tscn").write_text(escena_pieza(nombre, p["archivo"], alto))
        ext.append(
            f'[ext_resource type="Texture2D" path="res://arte/mapa_piezas/{p["archivo"]}" '
            f'id="{i}_tex"]'
        )
        x = p["x"] + p["ancho"] / 2
        y = p["y"] + alto
        nodos.append(
            "\n".join(
                [
                    f'[node name="{nombre}" type="Sprite2D" parent="."]',
                    f"position = Vector2({x:g}, {y:g})",
                    f"offset = Vector2(0, {-alto / 2:g})",
                    f'texture = ExtResource("{i}_tex")',
                ]
            )
        )
        print(f"{p['archivo']} -> escenas/mapa_piezas/{nombre}.tscn")

    REFERENCIA.write_text(
        "\n".join(
            ["[gd_scene load_steps={} format=3]".format(len(ext) + 1), ""]
            + ext
            + [""]
            + ["[node name=\"DibujoReferencia\" type=\"Node2D\"]", ""]
            + nodos
            + [""]
        )
    )
    print("escrito", REFERENCIA.relative_to(RAIZ))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
