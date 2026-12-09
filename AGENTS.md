# AGENTS.md — Salvando la Historia (Godot 4.7 + GDScript)

Instrucciones para cualquier IA que programe en este repositorio: DeepSeek Harness, Claude Code, Codex, Cursor, Copilot, etc.
Juego 2D cenital educativo (historia de México, 12 a 15 años), pixel art estilo «16 bits», PC y Android.
Proyecto Godot en `videojuego-historico/`: **las rutas de este archivo son relativas a esa carpeta** (o `res://`), salvo `docs/` y `AGENTS*.md`, que están en la raíz del repositorio. Reglas completas del equipo: `docs/reglas_de_desarrollo.md`; si algo aquí lo contradice, manda ese documento.
**Antes de trabajar en los niveles, lee la sección «0. Estado del trabajo» de `docs/plan_maestro_niveles.md`**: dice qué está hecho, qué falta y cuál es el siguiente paso. Al terminar un paso, actualízala en el mismo PR.
No crear un `CLAUDE.md` ni otro archivo de reglas aparte: este es el único. Reglas personales, en `AGENTS.local.md` (no se versiona).

## Dónde está cada cosa
| Carpeta | Qué guarda |
|---|---|
| `escenas/niveles/nivel_01_plaza_dolores/` | Nivel 1 (escena y su script) |
| `escenas/niveles/nivel_03_congreso_1857/`, `nivel_04_alhondiga_granaditas/`, `nivel_05_convergencia/` | Niveles 3, 4 y 5: mapas generados con `herramientas/construir_mapas_niveles.gd` (no editar la escena a mano); el contenido de cada uno lo arma su script en runtime |
| `escenas/niveles/nivel_02_nacozari/` | Nivel 2 (persecución a caballo; arte propio, no lo genera el constructor) |
| `escenas/mapa_general/` | Mapa general (overworld) y su terreno |
| `escenas/personajes/{jugador,npc}/` | Escenas del jugador y del NPC base |
| `escenas/objetos/` | Objeto recogible |
| `escenas/interfaz/{menus,maletin,dialogo,hud,controles_tactiles,transicion,mapa}/` | Interfaz (en `menus/` también la pantalla de créditos) |
| `codigo/{niveles,personajes,objetos,dialogos,maletin,interfaz,mundo}/` | Scripts que no van junto a una escena |
| `globales/` | Autoloads (singletons) |
| `codigo/niveles/convergencia/` | Piezas del Nivel 5 (fuego, barricada, aliado, estación de respaldo) y `ObjetivoMundo`, que arma un `InteractTarget` creado por código |
| `codigo/misiones/` | Recursos de misión: `Mision`, `DebateHistorico` (+ `RondaDebate`, `DebateEnCurso`), `RecetaFabricacion`, `IntrusoTemporal` |
| `datos/{dialogos,objetos,recetas,misiones,debates,intrusos,jugador,interfaz}/` | Recursos `.tres`: diálogos, objetos, recetas de fabricación, misiones de NPC, debates, intrusos temporales, animaciones, estilo |
| `arte/{personajes,edificios,decoracion,objetos,efectos,tilesets,interfaz}/` | PNG; la fuente `.pxo` de Pixelorama va en su subcarpeta `pixelorama/` |
| `sonido/{efectos,musica}/` | Audio |
| `arte/terceros/<pack>/` | Assets de otros autores, cada pack con su `LICENSE.txt` (registro en `docs/creditos_assets.md`) |
| `arte/generado/` | Arte provisional de los niveles 2, 3 y 5; lo escribe `herramientas/generar_arte_provisional.gd` (ver `docs/inventario_arte.md`) |
| `pruebas/` | Pruebas (`prueba_*.tscn`) |
| `herramientas/` | Scripts para generar o revisar contenido (`construir_nivel1.gd`, `generar_edificios_nivel1.gd`, `construir_mapas_niveles.gd` con su base `constructor_mapas_base.gd`, `construir_mapa_mexico.gd` y `generar_contenido_nivel2/3/5.gd`) |

## Idioma y nombres
- Respuestas, commits y descripciones de PR en español.
- **Carpetas, archivos y nodos en español**, en snake_case para archivos y PascalCase para nodos, y que digan qué son (`Mercado`, `BancaFuenteSur1`, `datos/dialogos/mateo_antes_del_rescate.tres`). Nada de nombres como `CasaS2B` o `test_phase3`.
- Las **clases y autoloads conservan su nombre** (`Player`, `NPC`, `Event1`, `GameManager`, `Inventory`…) aunque su archivo esté en español; la tabla está en `docs/renombrado.md`. En código nuevo, términos del juego en español (`maletin`, `duelo`, `barricada`).
- Los nodos que son un tipo de Godot sin más (`Sprite2D`, `CollisionShape2D`, `Camera2D`) se quedan con ese nombre; una forma creada por código se llama `Colision`.
- Archivos nuevos sin espacios, acentos ni apóstrofos. Para mover o renombrar existentes, hacerlo desde el editor de Godot (actualiza las referencias) o actualizar todas las rutas `res://` y correr las pruebas.

## Escala y arte (no cambiar sin acuerdo del equipo)
- Tiles de **16×16** (`arte/tilesets/tileset_colonial.tres`).
- Viewport 960×540, `canvas_items`, filtro Nearest, snap a pixel. **Cámara del mundo con zoom entero 2** (no 1.85).
- Personajes en lienzo de 64×64. Hoja de caminar de 8 cuadros (512×64) por dirección. Adultos de ~40–44 px de alto, estudiante ~38–40, con pivote en los pies.
- **Nunca** `scale` distinto de 1 ni `rotation` en sprites del mundo. Si algo se ve grande, se pide redibujarlo.
- **Se puede generar arte nuevo y usar assets libres** cuando el plan lo necesite (autorizado por el equipo el 3-dic-2026), con estas condiciones:
  - Respetar la escala de esta sección.
  - Usar colores de la paleta del proyecto. Mientras no exista `arte/paleta/salvando_la_historia.gpl`, tomarlos del arte que ya está en `arte/`.
  - De preferencia, generarlo con un script reproducible en `herramientas/`.
  - Los assets de otros autores van en `arte/terceros/<pack>/`, con su `LICENSE.txt` y registrados en `docs/creditos_assets.md`; sólo CC0 o CC-BY, y los CC-BY con crédito.
- **No** reemplazar ni modificar arte que ya hizo un integrante, ni audio ni la paleta, sin que lo pida su responsable: el arte nuevo va en archivos nuevos.
- **Antes de cambiar cualquier arte, leer `docs/inventario_arte.md`**: dice de quién es cada archivo, si es un PNG a mano o lo genera un script de `herramientas/` (entonces se cambia el script, no sólo el PNG) y cómo se reemplaza. Al cambiar arte, actualizarlo en el mismo PR.

## GDScript (el proyecto ya lo cumple: no romperlo)
- Tipado estático en todo: variables, parámetros y `-> tipo` en cada función.
- Tabs, snake_case, PascalCase en `class_name`, SCREAMING_SNAKE_CASE en constantes, señales en pasado.
- Llamadas hacia abajo, señales hacia arriba. No agregar `get_parent()` encadenados ni rutas a `/root/`.
- Autoloads existentes (en `globales/`): `GameManager`, `UISkin`, `Settings`, `DialogueManager`, `Inventory`, `SceneTransition`. No crear otros sin preguntar.
- Niveles heredan de `codigo/niveles/nivel_base.gd`. Objetos como `Resource` en `datos/objetos/`.
- Todo lo interactuable va en la **capa 3** (`collision_layer = 4`): el área de interacción del jugador sólo ve esa capa. Un `InteractTarget` creado por código se arma con `ObjetivoMundo.preparar()`; si no, existe en las pruebas pero el jugador no puede usarlo.
- Maletín: estado en `globales/inventario_global.gd` (8×6), vista en `escenas/interfaz/maletin/` con `codigo/maletin/`. No mezclar la lógica con la vista.
- Entrada sólo por acciones del Input Map (`move_*`, `interact`, `inventory`, `confirm`, `cancel`, `quick_1..4`) y sus controles táctiles.
- Sin números mágicos: zoom, tiempos y velocidades como constantes o `@export`.
- Guardado en `user://`.

## El GDD está escrito con términos de Unity
Traducir siempre a Godot:
- ScriptableObject → `Resource`
- LoadSceneAsync → `SceneTransition`
- BoxCollider2D trigger → `Area2D`
- `Destroy` → `queue_free()`
- Drag handlers → `_get_drag_data` / `_can_drop_data` / `_drop_data`
- Corrutinas → `await` / `Timer` / `Tween`
- NavMeshAgent → `AStarGrid2D` / `NavigationAgent2D`
- Waypoints → `Path2D` + `PathFollow2D`

## Pruebas (antes de decir «listo»)
1. Correr las pruebas de `pruebas/` relacionadas:
   `godot --headless --path videojuego-historico res://pruebas/<prueba>.tscn`
2. Un nivel nuevo trae su `pruebas/prueba_nivelN_*.gd` con rutas de victoria y derrota (como `prueba_nivel1_rutas.gd`) y que todo sea alcanzable (como `prueba_nivel1_accesible.gd`).
3. Si cambia la lógica, ajustar la prueba y verla fallar primero.
4. `gdformat` y `gdlint` (gdtoolkit) sin errores en lo tocado.
5. Sin errores ni advertencias en la consola. Reportar lo que no se pudo probar; nunca decir «terminado» sin verificar.

## Git
- Ramas: `main` (entrega), `desarollo` (integración; el nombre se queda así), ramas cortas `feature/…`, `fix/…`, `arte/…`, `docs/…` desde `desarollo`.
- Commits en español con prefijo: `feat(nivel1): …`, `fix(maletin): …`, `arte(npc): …`.
- No hacer commit, push, PR, merge, `reset --hard` ni `push --force` sin que el usuario lo pida.
- No editar una `.tscn` que otro integrante tenga tomada. El Nivel 1 es grande: preferir sub-escenas.
- No versionar `.godot/`, `/android/`, builds, `*.apk`, `*.idsig`, `__pycache__/`, `*.pyc`, `addons/godot_ai/` ni `AGENTS.local.md`.
- Godot 4.7 para todos.

## Contenido histórico
- No inventar datos históricos: cada dato nuevo lleva su fuente en `docs/fuentes_historicas.md`.
- Las anomalías a propósito (Pancho Villa en 1810) se presentan como anomalía dentro del juego.
- Los objetos del juego son de la época del GDD (bolsa de monedas, mapa, martillo, cubeta, pala), no armas modernas.
