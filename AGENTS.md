# AGENTS.md — Salvando la Historia (Godot 4.7 + GDScript)

Instrucciones para cualquier IA que programe en este repositorio: DeepSeek Harness, Claude Code, Codex, Cursor, Copilot, etc.
Juego 2D cenital educativo (historia de México, 12 a 15 años), pixel art estilo «16 bits», PC y Android.
Proyecto Godot en `videojuego-historico/`: **las rutas de este archivo son relativas a esa carpeta** (o `res://`), salvo `docs/` y `AGENTS*.md`, que están en la raíz del repositorio. Reglas completas del equipo: `docs/reglas_de_desarrollo.md`; si algo aquí lo contradice, manda ese documento.
No crear un `CLAUDE.md` ni otro archivo de reglas aparte: este es el único. Reglas personales, en `AGENTS.local.md` (no se versiona).

## Idioma
- Respuestas, commits y descripciones de PR en español.
- Lo nuevo: términos del juego en español (`maletin`, `duelo`, `barricada`) y términos técnicos de Godot en inglés. No renombrar lo existente sólo por idioma.

## Escala y arte (no cambiar sin acuerdo del equipo)
- Tiles de **16×16** (`assets/tilesets/colonial_tileset.tres`). No usar `village_tileset` (64×64, otra escala).
- Viewport 960×540, `canvas_items`, filtro Nearest, snap a pixel. **Cámara del mundo con zoom entero 2** (no 1.85).
- Personajes en lienzo de 64×64. Hoja de caminar de 8 cuadros (512×64) por dirección. Adultos de ~40–44 px de alto, estudiante ~38–40, con pivote en los pies.
- **Nunca** `scale` distinto de 1 ni `rotation` en sprites del mundo. Si algo se ve grande, se pide redibujarlo.
- Sólo colores de la paleta del proyecto. No generar ni reemplazar arte, audio o paleta sin que lo pida quien es responsable.
- Archivos nuevos en snake_case, sin espacios, acentos ni apóstrofos. Para renombrar existentes, avisar: se hace desde el editor de Godot para que se actualicen las referencias.

## GDScript (el proyecto ya lo cumple: no romperlo)
- Tipado estático en todo: variables, parámetros y `-> tipo` en cada función.
- Tabs, snake_case, PascalCase en `class_name`, SCREAMING_SNAKE_CASE en constantes, señales en pasado.
- Llamadas hacia abajo, señales hacia arriba. No agregar `get_parent()` encadenados ni rutas a `/root/`.
- Autoloads existentes: `GameManager`, `UISkin`, `Settings`, `DialogueManager`, `Inventory`, `SceneTransition`. No crear otros sin preguntar.
- Niveles heredan de `scripts/level_base.gd`. Objetos como `Resource` en `resources/items/`.
- Inventario: estado en `autoload/inventory.gd` (8×6), vista en `inventario/UI` y `inventario/data/inventory_grid.gd`. No mezclar la lógica con la vista.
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
1. Correr las pruebas de `tests/` relacionadas:
   `godot --headless --path videojuego-historico res://tests/<prueba>.tscn`
2. Un nivel nuevo trae su `tests/test_eventN_*.gd` con rutas de victoria y derrota, como `test_event1_rutas.gd`.
3. Si cambia la lógica, ajustar la prueba y verla fallar primero.
4. `gdformat` y `gdlint` (gdtoolkit) sin errores en lo tocado.
5. Sin errores ni advertencias en la consola. Reportar lo que no se pudo probar; nunca decir «terminado» sin verificar.

## Git
- Ramas: `main` (entrega), `desarollo` (integración; el nombre se queda así), ramas cortas `feature/…`, `fix/…`, `arte/…`, `docs/…` desde `desarollo`.
- Commits en español con prefijo: `feat(nivel1): …`, `fix(maletin): …`, `arte(npc): …`.
- No hacer commit, push, PR, merge, `reset --hard` ni `push --force` sin que el usuario lo pida.
- No editar una `.tscn` que otro integrante tenga tomada. `event1.tscn` es grande: preferir sub-escenas.
- No versionar `.godot/`, `/android/`, builds, `*.apk`, `*.idsig`, `__pycache__/`, `*.pyc`, `addons/godot_ai/` ni `AGENTS.local.md`.
- Godot 4.7 para todos.

## Contenido histórico
- No inventar datos históricos: cada dato nuevo lleva su fuente en `docs/fuentes_historicas.md`.
- Las anomalías a propósito (Pancho Villa en 1810) se presentan como anomalía dentro del juego.
- Los objetos del juego son de la época del GDD (bolsa de monedas, mapa, martillo, cubeta, pala), no armas modernas.
