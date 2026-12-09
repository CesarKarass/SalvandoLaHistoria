# Créditos de assets de terceros

Regla: todo asset que no sea del equipo va en `videojuego-historico/arte/terceros/<nombre_del_pack>/` con su archivo de licencia, y se anota aquí **el mismo día que se agrega**. Lo que pide crédito (CC-BY, OGA-BY, CC-BY-SA) también aparece en la pantalla de créditos del juego. Lo CC-BY-SA va aparte, en `arte/terceros/cc-by-sa/`, y sus derivados llevan la misma licencia.

Catálogo de packs recomendados y sus licencias: `docs/plan_maestro_niveles.md`, sección 4.

Pantalla de créditos del juego: `escenas/interfaz/menus/creditos.tscn`. Su texto lo genera `herramientas/generar_contenido_nivel5.gd`: al agregar un pack aquí, agrégalo también ahí y vuelve a correrlo. `pruebas/prueba_creditos` falla si un pack del Registro no aparece en pantalla.

## Formato

| Asset / pack | Autor | Licencia | Enlace | Carpeta en el proyecto | Dónde se usa | ¿Pide crédito? |
|---|---|---|---|---|---|---|
| Nombre del pack o archivo | Autor tal como lo pide | CC0, CC-BY 4.0… | URL de la página | `arte/terceros/…` | Nivel o escena | Sí / No |

## Registro

| Asset / pack | Autor | Licencia | Enlace | Carpeta en el proyecto | Dónde se usa | ¿Pide crédito? |
|---|---|---|---|---|---|---|
| Roguelike/RPG pack | Kenney (kenney.nl) | CC0 | <https://kenney.nl/assets/roguelike-rpg-pack> | `arte/terceros/kenney_roguelike_rpg/` | Suelos, alfombras, estantes, columnas, puertas y árboles de los niveles 2, 3 y 5 (`arte/tilesets/tileset_niveles.tres`) | No (se agradece) |
| Roguelike Indoors | Kenney (kenney.nl) | CC0 | <https://kenney.nl/assets/roguelike-indoors> | `arte/terceros/kenney_roguelike_indoors/` | Curules, mesa de la presidencia, candelabros, retratos y alfombra del pasillo (niveles 2 y 5) | No (se agradece) |
| Tiny Town | Kenney (kenney.nl) | CC0 | <https://kenney.nl/assets/tiny-town> | `arte/terceros/kenney_tiny_town/` | Iconos de palanca, pala y mango de madera (`datos/objetos/`) | No (se agradece) |
| Tiny Dungeon | Kenney (kenney.nl) | CC0 | <https://kenney.nl/assets/tiny-dungeon> | `arte/terceros/kenney_tiny_dungeon/` | Iconos de martillo y cabeza de hierro (`datos/objetos/`) | No (se agradece) |

## Personajes del generador LPC

El Universal LPC Spritesheet Character Generator mezcla licencias por capa. Por cada personaje exportado, guardar su `CREDITS.csv` junto al PNG (`arte/terceros/lpc/<personaje>/`) y copiar aquí los autores:

| Personaje | Capas usadas | Autores (del `CREDITS.csv`) | Licencias |
|---|---|---|---|
| | | | |

## Pack local no versionado: Duskline (Nivel 2, Nacozari)

`arte/accest_N4/` — **Duskline, 16x16 Sci-Fi Train Platformer Pack**, de
**Whitecoat Pixels**. Su licencia permite usar y modificar los assets en el
juego, pero **prohíbe redistribuir los archivos**: por eso la carpeta está en
`.gitignore` y no se sube al repositorio. Crédito apreciado (no obligatorio):
«Art: Whitecoat Pixels, Duskline».

## Pack del tren del Nivel 4: Kooky Pixel Train

`arte/accest_n4/` — **Pixel Train** de **Kooky** (kooky.itch.io).
Licencia **Creative Commons Attribution 4.0 (CC-BY 4.0)**: permite usar,
modificar y redistribuir con crédito. Crédito obligatorio:
«Pixel Train — Kooky (kooky.itch.io)». Se usa para la locomotora
(`sheet_train_v18.png`), el vagón de carga (`sheet_carriage_v18.png`, car9)
y la vía (`railtrack_v1.png`).
