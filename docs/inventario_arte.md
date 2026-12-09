# Inventario de arte — Salvando la Historia

Qué arte usa el juego, de quién es, de dónde sale y cómo se reemplaza. Léelo **antes** de cambiar cualquier dibujo, junto con `AGENTS.md` («Escala y arte») y `docs/reglas_de_desarrollo.md` (sección 2).

Última actualización: 4-dic-2026 (`desarollo` en `f8c68a0`). Rutas relativas a `videojuego-historico/`.

## 1. Cómo se cambia un dibujo

1. **Busca el archivo en la tabla de la sección 3** y fíjate en la columna «Sale de»:
   - **A mano (PNG):** basta con reemplazar el PNG por otro **con el mismo nombre y el mismo tamaño**. Ninguna escena ni script cambia.
   - **Script:** el PNG lo escribe un script de `herramientas/`. Si sólo cambias el PNG, la próxima vez que alguien corra el script **se pierde tu cambio**. Cambia el script, o quita del script la parte que dibuja ese archivo y anótalo aquí.
   - **Código:** no hay PNG; se dibuja en GDScript (`_draw()`, cuadros de color). Para usar un dibujo hay que tocar el script que se indica.
2. **Respeta la escala** (regla del equipo, no cambiar sin acuerdo):
   - Tiles de 16×16.
   - Personajes en lienzo de 64×64; adultos de ~40-44 px de alto, con los pies en la fila 62-63.
   - Caminar: 8 cuadros de 64×64 en una hoja de 512×64 por dirección.
   - Nunca `scale` distinto de 1 ni `rotation` en el mundo. Si algo se ve grande, se redibuja más chico.
3. **Arte de un integrante:** según `AGENTS.md`, no se reemplaza sin que lo pida su responsable (columna «Autor»). Si el responsable lo pide, se reemplaza el archivo; si no, el arte nuevo va en un archivo nuevo.
4. **Assets libres:**
   - Sólo CC0 o CC-BY, en `arte/terceros/<pack>/` con su `LICENSE.txt`.
   - Registrarlos en `docs/creditos_assets.md`; los CC-BY con crédito.
   - Nada de licencias «no comercial» ni de packs que prohíban redistribuir (el repo puede ser público).
5. **Comprueba:**
   - Correr el script que corresponda y `godot --headless --path . --import`.
   - Toda la suite de `pruebas/` en verde; `prueba_recorrido_juego` falla si vuelve a aparecer un cuadro de color en los niveles 2, 3 y 5.
   - Abrir cada nivel tocado y revisar una captura.
6. **Rama y commit:** `arte/<tema>` desde `desarollo`, commits `arte(<tema>): …`, PR a `desarollo`.

## 2. Scripts que generan arte

| Script | Qué escribe | Cuándo volver a correrlo |
|---|---|---|
| `herramientas/generar_arte_provisional.gd` | `arte/generado/` completo (personajes, objetos e iconos de los niveles 2, 3 y 5) y el `icon` de los `.tres` de esos objetos | Al cambiar el dibujo de algo de `arte/generado/` desde el script. Se corre, se importa y se corre otra vez (la 2.ª vuelta pone los iconos) |
| `herramientas/construir_mapa_mexico.gd` | `arte/mapa/` (pergamino de México, recuadro del Bajío, sellos y postales) | Al cambiar el mapa general. Después correr `generar_costas_mapa.gd` |
| `herramientas/generar_costas_mapa.gd` | `datos/mapa/contorno_tierra.tres` (por dónde camina el jugador en el mapa; no es arte) | Cada vez que cambie `arte/mapa/mapa_mexico.png` |
| `herramientas/generar_edificios_nivel1.gd` | `arte/edificios/casa_del_curato.png` y `carcel.png` (se arman con `casa_adobe.png` y el tileset colonial) | Si cambian esas fuentes |
| `herramientas/construir_nivel1.gd` | La escena del Nivel 1: suelo, construcciones de tiles, posición de edificios y salida. No escribe PNG | Si cambia el tileset colonial o la distribución del pueblo |
| `herramientas/construir_mapas_niveles.gd` (+ `constructor_mapas_base.gd`) | Las escenas de los niveles 2, 3 y 5 con `arte/tilesets/tileset_niveles.tres`. No escribe PNG | Si cambia el tileset de niveles o la distribución |
| `herramientas/separar_piezas_mapa.py` | `arte/mapa_piezas/pieza_01..20.png`, `manifest.json` y `_preview.png`: recorta el dibujo grande en edificios y props sueltos | Si cambia `arte/edificios/pixelorama/Mapa Slavando la historia.pxo.png`. Después correr `crear_tileset_edificios.py` y `crear_escenas_piezas.py` |
| `herramientas/crear_tileset_edificios.py` | `arte/mapa_piezas/alineado/`, `manifest_alineado.json` y `arte/tilesets/tileset_edificios_dibujo.tres` (lienzos múltiplo de 16, `size_in_atlas` y `y_sort_origin` por pieza) | Después de `separar_piezas_mapa.py` o al cambiar nombres |
| `herramientas/crear_escenas_piezas.py` | `escenas/mapa_piezas/<Nombre>.tscn` (pivote en los pies) y `escenas/mapa_general/dibujo_referencia.tscn` | Después de `separar_piezas_mapa.py` |

**No correr** `herramientas/generar_arte_colonial.py` ni `herramientas/construir_mapas_coloniales.py`: son de antes del renombrado. Escriben en carpetas que ya no existen (`assets/`) y la segunda sobrescribiría la escena del Nivel 1. Se conservan como referencia de cómo se hizo el tileset colonial.

## 3. Inventario por carpeta

Autores según el primer commit de cada archivo (siguiendo los renombres).

| Carpeta | Contenido | Autor | Sale de | Dónde se usa |
|---|---|---|---|---|
| `arte/tilesets/tileset_colonial.png` (+ `.tres`) | Suelos, muros de adobe y piedra, techos, agua, vía (16×16) | Yami678 | A mano | Nivel 1 y, mezclado, niveles 2, 3 y 5 |
| `arte/tilesets/tileset_niveles.tres` | Tileset de los niveles 2, 3 y 5: mezcla el colonial con dos packs de Kenney | AlanGandD | `.tres` a mano | Niveles 2, 3 y 5 |
| `arte/edificios/` (12) | Iglesia, casas, taller, arco de entrada… | Yami678 | A mano | Nivel 1 y niveles 2, 3 y 5 |
| `arte/edificios/casa_del_curato.png`, `carcel.png` | Edificios de época del Nivel 1 | AlanGandD | Script (`generar_edificios_nivel1.gd`) | Nivel 1 |
| `arte/decoracion/` (10) | Árboles, cactus, rocas, fuente, barriles, madera | Yami678 | A mano | Todos los niveles cenitales |
| `arte/objetos/` (8) | Banca, barril, campana, costal, cubeta, farola, macetas | Yami678 | A mano | Nivel 1 y decoración de los demás |
| `arte/objetos/iconos/` (2) | Iconos de bolsa de monedas y mapa | Cesar Karass | A mano | Maletín |
| `arte/efectos/` (3) | Destello de espadas, flecha, globo de alerta | Yami678 | A mano | Nivel 1, entradas de misión |
| `arte/personajes/jugador/` | Hojas de caminar del jugador (4 direcciones) y respaldos | AlanGandD (6), Yami678 (boceto) | A mano | Jugador en todos los niveles cenitales |
| `arte/personajes/npc/` (18) | NPC del Nivel 1, quietos y hoja de caminar de 8 cuadros | Yami678 | A mano | Nivel 1; Hidalgo también en N3 y N5; son la **base** de los personajes de `arte/generado/` |
| `arte/personajes/nivel1/` (4) | Villa, Allende, Aldama y el opositor del Nivel 1 | DeepSeek (generado) | `herramientas/generar_personajes_nivel1.py` | Sprites propios de esos cuatro; se generan de `npc/` con cambios de paleta y accesorios |
| `arte/personajes/npc/npc_por_defecto_hidalgo.png` | Sprite por defecto de `npc.tscn` | AlanGandD | A mano | NPC sin sprite propio |
| `arte/personajes/retratos/` (10) | Retratos de diálogo 64×64 | Yami678 | A mano | Caja de diálogo |
| `arte/interfaz/menu/` (14) | Fondo, título, textos y viñetas de botones | Yami678 | A mano | Menú principal (**no tocar** sin su responsable) |
| `arte/interfaz/dialogo/caja_dialogo.png` | Caja de diálogo 512×139 | Yami678 | A mano | Todos los diálogos |
| `arte/interfaz/maletin/` (3) | Bandeja y tapas del maletín | Cesar Karass | A mano | Maletín |
| `arte/mapa/` (9) | Pergamino de México, Bajío, sellos, postales | AlanGandD | Script (`construir_mapa_mexico.gd`) | Mapa general y fichas |
| `arte/generado/personajes/` (10) | Gómez Farías, Comonfort, oidor, Juárez, Pípila, barretero, tendero, aguador, saboteador, Jesús García | AlanGandD (provisional) | Script (`generar_arte_provisional.gd`) | Niveles 2, 3 y 5 |
| `arte/generado/objetos/` (17) | Fuegos, barricadas, cantera, fogón, trinchera, reliquias, portal, fuente, estación, mesa, cajas de documentos | AlanGandD (provisional) | Script | Niveles 2, 3 y 5 |
| `arte/generado/iconos/` (17) | Documentos del N2, materiales del N3, reliquias, gallo, recado (16×16) | AlanGandD (provisional) | Script | Maletín |
| `arte/mapa_piezas/` (20 + `alineado/`) | Edificios, muros, fachadas, barriles y la figura del patio, recortados del dibujo grande; `manifest.json` dice de dónde sale cada uno | Yami678 (dibujo) / AlanGandD (recortes) | Script (`separar_piezas_mapa.py`) | `tileset_edificios_dibujo.tres`, `escenas/mapa_piezas/` y la capa `EdificiosDibujo` del Nivel 1 |
| `arte/terceros/kenney_*` (4 packs) | Roguelike/RPG, Roguelike Indoors, Tiny Town, Tiny Dungeon | Kenney (CC0), los bajó AlanGandD | Descargado | Ver `docs/creditos_assets.md` |

### 3.1 Arte provisional de `arte/generado/`

Todo es provisional y está pensado para reemplazarse. `ArteGenerado` (`codigo/mundo/arte_generado.gd`) busca `arte/generado/<carpeta>/<nombre>.png`; si no existe, el juego dibuja un cuadro de color.

**Para reemplazar uno:**
1. Pon tu PNG con el mismo nombre.
2. Quita ese nombre de la lista correspondiente del script (`PERSONAJES`, `_objetos()` o `ICONOS`), para que no lo vuelva a dibujar encima.

**Tamaños:**
- Personajes: 64×64, pies abajo (`ArteGenerado.colocar` los sube 24 px).
- Objetos: 24×24 a 48×48; se apoyan en su base.
- Iconos: 16×16 (el maletín los escala a la celda).

### 3.2 Piezas del dibujo grande

`arte/edificios/pixelorama/Mapa Slavando la historia.pxo.png` es una hoja de edificios sobre transparente. `separar_piezas_mapa.py` la parte por componentes conexas (hueco de 4 px), saca los barriles y la figura del patio de la muralla con recortes a mano y deja en el manifiesto la coordenada original de cada pieza.

Hay dos formas de usarlas:
- **Pintar en rejilla:** `arte/tilesets/tileset_edificios_dibujo.tres` trae un tile multi-celda por pieza (16 px). Se pinta en una capa `TileMapLayer` como la `EdificiosDibujo` del Nivel 1 o la `Edificios` del mapa general.
- **Colocar suelta:** `escenas/mapa_piezas/<Nombre>.tscn`, con el pivote en los pies para que el `y_sort` funcione.

Ojo: los tiles de una `TileMapLayer` sólo se ordenan entre ellos; no se intercalan con el jugador. Para que un edificio tape al personaje hay que colocar la escena de la pieza, no el tile.

Para no repetir el trabajo, `herramientas/convertir_edificios_pintados.gd` (EditorScript) pasa lo pintado en `EdificiosDibujo` a escenas dentro de `EdificiosColocados`, que sí hace y-sort; se deshace con Ctrl+Z.

## 4. Lo que todavía se dibuja con código (sin PNG)

| Qué | Script | Para cambiarlo |
|---|---|---|
| Nivel 4 (Nacozari): paisaje, camino, tren, obstáculos, proyectiles, jinete y HUD | `codigo/niveles/nacozari/*.gd`, `escenas/niveles/nivel_02_nacozari/nivel_02_nacozari_n2.gd`, `codigo/interfaz/nacozari/hud_nacozari_n4.gd` (Cesar Karass) | Ya usa `Sprite2D`/`AnimatedSprite2D` con los packs de `arte/accest_n4` y `arte/` |
| Zonas de fuego del Nivel 3 (el área translúcida; la fogata ya es PNG) | `codigo/niveles/zona_fuego.gd` | Es un indicador de juego; se puede dejar |
| Botones táctiles, joystick y botones del menú | `codigo/interfaz/boton_tactil.gd`, `joystick_flotante.gd`, `boton_menu.gd` | `boton_menu.gd` usa el arte del menú; los táctiles se dibujan con círculos |
| Cuadrícula del maletín | `codigo/maletin/cuadricula_maletin.gd` | Celdas dibujadas; los objetos usan su `icon` |
| Cuadros de color de respaldo | `codigo/mundo/arte_provisional.gd` (`PlaceholderArt`) | Sólo aparecen si falta un PNG |

## 5. Pendientes de arte conocidos

- **Sprites provisionales del Nivel 1:**
  - Villa usa el del testigo; el opositor y Aldama, el de Vargas; Allende, el de Morales.
  - Faltan sprites propios (plan maestro, sección 0.2).
- **Animación de caminar:** los personajes de `arte/generado/` no tienen hoja de 8 cuadros, porque no caminan.
- **Parroquia de Dolores:** tiene una torre; la real tiene dos.
- **Paleta:** no existe todavía `arte/paleta/salvando_la_historia.gpl`. Mientras tanto, se toman los colores del arte que ya está en `arte/`.
- **Packs del catálogo no descargados:** Ninja Adventure (CC0) y el generador de personajes LPC (licencias mezcladas; crédito por autor). Ver el plan maestro, sección 4.

## 6. Prompt de ejemplo para un agente

```
Lee AGENTS.md y docs/inventario_arte.md. Quiero cambiar <qué> por <mi arte en <carpeta> / el pack <nombre y enlace>>.
Autorizo reemplazar ese arte (soy su responsable).
Antes de tocar nada, dame la lista de archivos que cambian, de dónde sale cada uno
(a mano, script o código, según el inventario) y con qué los vas a reemplazar; espera mi visto bueno.
Al terminar: actualiza docs/inventario_arte.md, suite de pruebas/ en verde, capturas de los niveles
y PR a desarollo desde una rama arte/....
```
