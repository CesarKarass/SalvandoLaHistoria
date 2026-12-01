# Salvando la Historia — Reglas de desarrollo

Proyecto: `SalvandoLaHistoria/videojuego-historico` (repo `CesarKarass/SalvandoLaHistoria`, ramas `main` y `desarollo`)
Motor: **Godot 4.7 + GDScript**, renderer Mobile · Plataformas: PC (Windows y Linux) y Android
Arte: **Pixelorama** (`.pxo`) · Equipo: 2 programación, 1 arte, 1 documentación y música
Versión de estas reglas: 1-dic-2026, hechas después de revisar el proyecto real

Estas reglas existen para que cuatro personas (y la IA que usen) trabajen igual, sin pisarse y sin rehacer trabajo. Si una regla estorba, se discute en equipo y se cambia aquí; no se ignora en silencio.

---

## 0. Las 10 reglas que no se rompen

1. **El mundo se dibuja con tiles de 16×16 y se ve a escala entera.** La cámara del mundo usa `zoom = Vector2(2, 2)`, nunca 1.85 ni 1.45.
2. **Un pixel del arte = un pixel del juego.** Ningún sprite lleva `scale` distinto de 1 (el Nivel 1 ya lo cumple; en el mapa general todavía hay terreno escalado a 0.78×1.15). Si algo se ve grande, se redibuja más chico.
3. **Una sola tabla de alturas de personajes** (sección 2.1), para que Hidalgo no mida 36 px en un nivel y 61 en otro.
4. **Sólo se usan colores de la paleta oficial del GDD**, guardada en Pixelorama como paleta del proyecto.
5. **Todo GDScript va tipado.** Ya lo cumplen al 100 %: no se pierde.
6. **Guía de estilo oficial de GDScript** (tabs, snake_case, señales en pasado). También se cumple hoy.
7. **Llamadas hacia abajo, señales hacia arriba.** Sin `get_parent().get_parent()` ni rutas a `/root/` fuera de los autoloads.
8. **Nadie trabaja directo en `main`.** Se trabaja en `desarollo` o en una rama propia, con revisión de otro integrante antes de pasar a `main`.
9. **Dos personas no editan la misma escena `.tscn` al mismo tiempo.** La del Nivel 1 (`nivel_01_plaza_dolores.tscn`) es la más grande: es la que más se va a chocar.
10. **Nada está «terminado» sin correr las pruebas de `pruebas/`** y sin probarlo en el juego (sección 9).

---

## 1. Conceptos: píxel, tile, resolución y «16 bits»

| Concepto | Qué es | Valor en este juego |
|---|---|---|
| **Pixel del arte** | El cuadrito más chico que dibuja la diseñadora en Pixelorama. | 1 px |
| **Tile** | El bloque con que se arma el mapa. | 16×16 (`arte/tilesets/tileset_colonial.tres`) |
| **Lienzo del sprite** | El tamaño del archivo. **No es lo que mide el personaje.** | 64×64 por cuadro |
| **Altura real** | Lo que ocupa el dibujo dentro del lienzo. | NPC adulto ~38–44 px (≈ 2.5 tiles) |
| **Viewport** | La resolución con la que Godot arma la pantalla. | 960×540 |
| **Zoom de cámara** | Cuánto se acerca la cámara al mundo. | 2 → se ven 480×270 pixeles del arte |
| **Escala de ventana** | Cuánto se agranda el viewport para llenar el monitor. | Entera: ×1, ×2, ×4 |
| **«16 bits»** | La **era** del SNES y el Genesis y su capacidad de color. **No es un tamaño.** | Estilo: paleta limitada y sombreado cuidado |

**«16 bits» no significa sprites de 16×16.** El SNES usaba sprites de 8×8 hasta 64×64 y mostraba 256 colores a la vez. El «look 16 bits» viene de:

- Una paleta limitada.
- Pocos tonos por sombra.
- Contornos limpios.
- Que **todo comparta el mismo tamaño de pixel**.

Su estilo (sepia, terracota, cempasúchil, obsidiana) y sus personajes de la plaza (18 colores cada uno, dibujados pixel a pixel) ya van por ese camino.

### ¿Y Moonlighter?

No hay datos oficiales públicos de su resolución interna. En internet circula «960×540 con tile 16», pero ese dato es de otro juego (Arclands). Lo que se ve, y lo que ustedes ya hacen:

- Tiles chicos.
- Un protagonista de 2 a 3 tiles de alto.
- Objetos del tamaño real.
- Vista de 3/4.
- Paleta controlada.

Con el zoom de 2, el Nivel 1 enseña 480×270 pixeles del arte, **los típicos de un juego así**. Antes usaba 1.85 (unos 519×292): el tamaño estaba bien, el problema era que 1.85 no es entero (ver sección 3).

Para medir Moonlighter ustedes mismos:

1. Tomen una captura a 1920×1080.
2. Hagan zoom en Pixelorama y cuenten cuántos pixeles de pantalla mide un pixel del arte. Esa es la escala.
3. Midan al personaje en pixeles de pantalla y divídanlo entre la escala.

---

## 2. Estándar de arte

### 2.1 Tamaños (basados en lo que ya existe en el proyecto)

| Elemento | Lienzo | Tamaño real | Hoy en el proyecto |
|---|---|---|---|
| Tile de mapa | 16×16 | 16×16 | ✔ `arte/tilesets/tileset_colonial.tres` (generado con `herramientas/generar_arte_colonial.py`) |
| Protagonista (estudiante, adolescente) | 64×64 | **~38–40 px** de alto | Hoy mide 43–46 px: es más alto que los adultos |
| Adultos (Hidalgo, Juárez, Morales…) | 64×64 | **~40–44 px** | Los de la plaza miden 36–39 ✔ |
| Animación de caminar | 8 cuadros de 64×64 → hoja de 512×64 por dirección | | ✔ Así están los de la plaza y el jugador |
| Objetos chicos (cubeta, bolsa, costal) | Lienzo justo o 32×32 | 12–24 px | ✔ (`arte/objetos/`) |
| Mobiliario (banca, farola, barril) | Múltiplos de 16 | Su tamaño real | ✔ en general |
| Casas e iglesia | 128 de ancho | 128×77 a 128×176 | ✔ (`arte/edificios/`); para la proporción del plano del Nivel 1 harían falta más grandes |
| Retratos de diálogo | 64×64 | Cara y hombros | ✔ `arte/personajes/retratos/` |
| Íconos del maletín | 16×16 de arte por celda | Un objeto de 2×1 celdas = 32×16 | ✖ Hoy sólo hay de bolsa y mapa (`arte/objetos/iconos/`), con tamaños libres |
| Mapa general (overworld) | Una ilustración del tamaño de lo que se ve | Sin deformarla | ✖ Escalada a 0.78×1.15 (aplastada) |

La escala vieja (personajes de ~61 px, tiles de 64×64) ya se retiró del proyecto (diciembre de 2026, ver `docs/renombrado.md`).

**Alturas, una sola tabla:** de los adultos a los niños, de mayor a menor, y el estudiante entre un adulto y un niño. Cada personaje nuevo se compara junto a Hidalgo antes de animarlo.

### 2.2 Paleta

- La paleta del GDD (sepia, terracota, cempasúchil, obsidiana, más verdes y pieles) se guarda como paleta del proyecto en Pixelorama.
- Se exporta también a `arte/paleta/salvando_la_historia.gpl`.
- `herramientas/generar_arte_colonial.py` debe leer esa misma paleta para no tener los colores repetidos en dos lugares.
- Por tono: 3 o 4 pasos (sombra, base, luz y brillo). La luz viene siempre de arriba a la izquierda.
- Los personajes de la plaza usan 18 colores. Uno de 85 colores (como el `Personaje.png` viejo, ya retirado) es señal de que no respeta la paleta.
- Fondo con menos contraste que los personajes y los objetos que se pueden usar. Los objetos interactivos llevan contorno o brillo.

### 2.3 Reglas de dibujo

- **Nada de *mixels***: todo se dibuja a su tamaño final, y en el juego `scale` es siempre 1.
  - Para que una maceta se vea más chica, se redibuja más chica.
  - El `Destello` a 1.5 se redibuja a su tamaño.
- No se rota un sprite en el juego. Un objeto rotado en el maletín usa su propia versión rotada.
- Contorno consistente en todos los personajes (el mismo tipo que ya usan los de la plaza).
- **Pivote en los pies.** El `offset` del sprite deja los pies en el origen, para que `y_sort_enabled` ordene bien.
- Animaciones a 8–12 cuadros por segundo. Caminar: 8 cuadros (así está). 4 direcciones. Espejear izquierda y derecha sólo si el personaje es simétrico.

### 2.4 Archivos de arte

- El PNG va en su carpeta por tipo (`arte/personajes/npc/`, `arte/edificios/`, `arte/decoracion/`, `arte/objetos/`, `arte/efectos/`, `arte/interfaz/`…) y su fuente **Pixelorama** (`.pxo`), con el mismo nombre, en la subcarpeta `pixelorama/`.
- **Nombres en español, snake_case, sin espacios, acentos ni apóstrofos**, que digan qué es: `casa_oeste_media.png`, `mateo_caminar_8_cuadros.png`. Linux y Android distinguen mayúsculas y los espacios rompen rutas. (Los nombres viejos como `B-J Caminando Derecha.png` o `NPC'S/` ya se corrigieron; tabla en `docs/renombrado.md`.)
- El tipo lo da la carpeta; sólo llevan prefijo:
  - `retrato_` los retratos de diálogo (`retrato_hidalgo.png`)
  - `icono_` los íconos del maletín (`icono_bolsa_monedas.png`)
  - `tileset_` los tilesets

---

## 3. Configuración de Godot

Lo que ya está bien en `project.godot`:

- `default_texture_filter = Nearest`
- `snap_2d_transforms_to_pixel` activado
- Viewport de 960×540
- `stretch/mode = canvas_items`

Lo que falta o hay que cambiar:

| Ajuste | Hoy | Debe ser | Por qué |
|---|---|---|---|
| Zoom de la cámara del mundo (`CAM_ZOOM` del Nivel 1, `camera_zoom` de `codigo/niveles/nivel_base.gd`) | ✔ Ya es **2.0** (antes 1.85) | **2.0** | Con 1.85 unos pixeles medían 2 de pantalla y otros 1: el arte «temblaba» al caminar |
| `display/window/stretch/scale_mode` | (fraccional) | `integer` | 1280×720 no es múltiplo entero de 960×540 (es ×1.33): se deforman los pixeles |
| `display/window/size/window_width_override` / `height` | 1280×720 | 1920×1080, o sin override y ventana maximizada | Escala ×2 exacta en monitores Full HD |
| `rendering/2d/snap/snap_2d_vertices_to_pixel` | — | activado | Complementa el snap de transformaciones |
| `display/window/stretch/aspect` | `expand` | se queda en `expand` | En celulares de 19.5:9 llena la pantalla. La cámara ya tiene límites |

**Monitores de 1366×768** (laptops escolares): con la escala `integer` el juego sale a ×1 (960×540) con un borde. Es preferible a deformar los pixeles. Si molesta, se puede ofrecer en Opciones «pantalla completa estirada» como elección del jugador.

**Fuente:** fuente pixel de altura fija, sin antialiasing, que nunca baje de 8 px del arte.

---

## 4. Estructura del proyecto

Desde diciembre de 2026 todo está en español y agrupado por tipo (lo que cambió y dónde quedó cada cosa: `docs/renombrado.md`):

```
videojuego-historico/
├── addons/      plugins de terceros (Godot exige este nombre)
├── globales/    autoloads: gestor_juego.gd, gestor_dialogos.gd, inventario_global.gd…
├── escenas/
│   ├── niveles/nivel_01_plaza_dolores/   escena y script del Nivel 1
│   ├── mapa_general/                     overworld y su terreno
│   ├── personajes/{jugador,npc}/
│   ├── objetos/                          objeto recogible
│   └── interfaz/{menus,maletin,dialogo,hud,controles_tactiles,transicion}/
├── codigo/      scripts que no van junto a una escena (niveles, personajes, objetos, dialogos, maletin, interfaz)
├── datos/       recursos .tres: dialogos/, objetos/, jugador/, interfaz/
├── arte/        PNG por tipo (personajes, edificios, decoracion, objetos, efectos, tilesets, interfaz) + pixelorama/
├── sonido/      efectos/ y musica/
├── pruebas/     prueba_*.tscn
└── herramientas/ construir_nivel1.gd y scripts de Python
```

- Lo nuevo va **junto a lo de su mismo tipo**:
  - Nivel nuevo en `escenas/niveles/nivel_0N_nombre/`, con su script al lado (como `nivel_01_plaza_dolores.gd`).
  - NPC en `escenas/personajes/npc/`; sus diálogos en `datos/dialogos/<npc>_antes_del_rescate.tres` y `_despues_del_rescate.tres`.
  - Datos de objetos en `datos/objetos/`.
- Los nombres dicen qué es cada cosa: archivos en snake_case (`menu_pausa.tscn`), nodos en PascalCase (`Mercado`, `BancaFuenteSur1`, `ZonaPeligroDuelo`). Nada de `CasaS2B` o `test_phase3`.
- Una escena = una responsabilidad. La del Nivel 1 conviene partirla en sub-escenas (plaza, NPCs, props), para que dos personas puedan trabajar el nivel sin chocar.
- Cada script se llama igual que su escena, en snake_case.

---

## 5. Código GDScript

### 5.1 Estilo (ya se cumple: mantenerlo)

Revisión del 1-dic-2026:

- 60 scripts y 6,075 líneas.
- 368/368 funciones con tipo de retorno y 750/750 variables tipadas.
- Todo con tabs y 28 `class_name`.
- Sólo 3 `get_parent()` y ninguna ruta a `/root/`.

| Elemento | Convención | Ejemplo |
|---|---|---|
| Archivos y carpetas | snake_case, en español | `cuadricula_maletin.gd` |
| Nodos | PascalCase, en español | `CapaEdificios`, `DuelistaA` |
| Clases | PascalCase con `class_name` | `class_name Event1` |
| Variables y funciones | snake_case | `tiempo_restante` |
| Constantes y enums | SCREAMING_SNAKE_CASE | `const CAM_ZOOM := Vector2(2, 2)` |
| Señales | snake_case en pasado | `item_entregado` |
| Privado | guion bajo | `var _duel_tw: Tween` |

- Activar en la configuración `debug/gdscript/warnings/untyped_declaration` = *Warn*, para que lo nuevo siga tipado sin depender de la memoria de nadie.
- **Idioma:** carpetas, archivos y nodos en español. Las clases y los autoloads que ya existían conservan su nombre en inglés (`Player`, `Event1`, `GameManager`…) para no reescribir todo el código; en `docs/renombrado.md` está en qué archivo vive cada uno. En código nuevo: términos del juego en español (`maletin`, `barricada`, `duelo`) y términos técnicos de Godot en inglés.
- Sin números mágicos: zoom, tiempos, velocidades (`speed = 150.0`) y tamaños como constantes o `@export`.

### 5.2 Arquitectura

- **Autoloads actuales:** `GameManager`, `UISkin`, `Settings`, `DialogueManager`, `Inventory` y `SceneTransition`. No se agregan más sin acordarlo; lo nuevo va como nodo o recurso.
- **Maletín (inventario):** ya está separado en estado (`globales/inventario_global.gd`, cuadrícula de 8×6) y vista (`escenas/interfaz/maletin/`, `codigo/maletin/`), según `docs/maletin_integracion.md`. Mantener esa separación y sus pruebas (`prueba_maletin_cuadricula`, `prueba_maletin_interfaz`, `prueba_maletin_mejoras`).
- **Datos fuera del código:** objetos como `Resource` en `datos/objetos/` (id, tamaño en celdas, si rota, resiste fuego…). Diálogos como recursos en `datos/dialogos/` y no como textos dentro de los scripts.
- **Niveles:** heredan de `codigo/niveles/nivel_base.gd`. Las condiciones de victoria y derrota viven en el script del nivel y avisan a `GameManager`.
- **Máquinas de estados** (el Pípila, el tren): `enum` + `match`. Nada de cadenas de `if` con banderas.
- **Entrada:** sólo acciones del Input Map (`move_*`, `interact`, `inventory`, `confirm`, `cancel`, `quick_1..4`) y sus equivalentes táctiles.
- **Guardado** en `user://`.

### 5.3 Del GDD (escrito en términos de Unity) a Godot 4

El GDD describe la técnica con nombres de Unity. El proyecto ya usa los de Godot; el GDD debe decir lo mismo:

| En el GDD (Unity) | En el proyecto (Godot 4) |
|---|---|
| `SceneManager.LoadSceneAsync` | Autoload `SceneTransition` (`ResourceLoader.load_threaded_request`) |
| GameManager Singleton | Autoload `GameManager` |
| ScriptableObject | `Resource` `.tres` (`datos/objetos/`) |
| `BoxCollider2D` con `isTrigger` / `OnTriggerStay2D` | `Area2D` + `body_entered` / `Timer` |
| `Destroy(gameObject)` | `queue_free()` |
| `IPointerDownHandler` / `IDragHandler` | `_gui_input` y `_get_drag_data` / `_can_drop_data` / `_drop_data` (`codigo/maletin/cuadricula_maletin.gd`) |
| `IEnumerator` / corrutinas | `await get_tree().create_timer(t).timeout` / `Timer` / `Tween` |
| `NavMeshAgent` / A* | `AStarGrid2D` o `NavigationAgent2D` |
| `Input.GetButtonDown("Interact")` | `Input.is_action_just_pressed("interact")` |
| Animator Controller | `AnimatedSprite2D` + `SpriteFrames` (`datos/jugador/animaciones_jugador.tres`) |
| `transform.Translate` por waypoints | `Path2D` + `PathFollow2D` (el tren del nivel 4) |
| Tilemap por capas | `TileMapLayer` (`CapaSuelo`, …) |

---

## 6. Calidad y pruebas

- **Las pruebas actuales se quedan.** Son escenas en `pruebas/` que se corren con:
  ```
  godot --headless --path videojuego-historico res://pruebas/prueba_nivel1_rutas.tscn
  ```
  Hay 17, que cubren maletín, diálogos, menús, controles táctiles, fases y el Nivel 1.
- Regla: **cada nivel nuevo trae su `prueba_nivelN_rutas.gd`** con sus rutas de victoria y derrota, y una `prueba_nivelN_accesible.gd` que compruebe que todo se alcanza desde la entrada, igual que el Nivel 1.
- **Siguiente paso recomendado:** un script `pruebas/correr_todo` (o un pequeño runner) que ejecute todas las pruebas y diga cuáles fallan, para no correrlas una por una. Más adelante pueden migrar a GUT o gdUnit4 si quieren reportes; no es obligatorio.
- **Formato y lint:** gdtoolkit (`pip install "gdtoolkit==4.*"`), con `gdformat` sobre lo que se tocó y `gdlint` sin errores antes de pasar a `main`.
- **Prueba de juego** semanal: alguien que no hizo el nivel lo juega completo, en PC y en un celular Android.
- El juego no se entrega con errores ni advertencias en la consola.

---

## 7. Git y trabajo en equipo

- **Ramas:**
  - `main`: lo que se entrega; siempre jugable.
  - `desarollo`: integración (el nombre se queda así para no romper lo de nadie).
  - Ramas cortas `feature/…`, `fix/…`, `arte/…` que salen de `desarollo`.
- **Commits** en español, que digan qué cambió: `feat(nivel1): …`, `fix(maletin): …`, `arte(npc): …`. Ya escriben buenos mensajes; sólo agregar el prefijo.
- **Pull Request de `desarollo` a `main`** con qué cambia y cómo se probó, revisado por otro integrante.
- **Escenas `.tscn`:** una persona por escena; se avisa en el grupo.
- **No versionar:**
  - `.godot/` (ya está).
  - `/android/` (ya está).
  - `builds/`, `*.apk`, `*.apk.idsig` (hoy `VideojuegoHistorico.apk.idsig` está en el repo).
  - `__pycache__/` y `*.pyc` (hoy hay un `.pyc` versionado).
  - `*.pkl` salvo que el juego lo use.
- **Git LFS** para `*.png`, `*.pxo`, `*.wav`, `*.ogg` y `*.mp3`, si el repo empieza a crecer. Hoy no lo usan; activarlo después requiere que todos instalen LFS, así que se decide en equipo.
- El plugin de IA (`addons/godot_ai/`) se queda local, como ya está documentado en `.gitignore`.
- **La versión de Godot es la misma para todos: 4.7.** Se anota en el README.

---

## 8. Audio, accesibilidad y contenido

**Audio:**
- Música en `.ogg` (el `menu.mp3` funciona, pero `.ogg` hace mejor bucle) y efectos en `.wav`.
- Buses `Master`, `Musica`, `Efectos` y `UI`, con volumen en `Settings`.

**Accesibilidad** (público de 12 a 15 años):
- El Nivel 1 ya desactivó el reloj (`use_timer = false`). Si regresa, que sea ajustable o que el maletín abierto lo pause.
- Controles remapeables y táctiles. Texto de 8 px de arte o más, con buen contraste.
- No transmitir información sólo con el color.

**Contenido histórico:**
- Cada dato (fechas, lugares, frases) se verifica en una fuente y se anota en `docs/fuentes_historicas.md`.
- Las anomalías a propósito (Pancho Villa en 1810) se presentan claramente como anomalía.
- Los íconos del inventario de ejemplo (pistola, escopeta, munición, radio, botiquín) no son de la época ni del GDD: reemplazarlos por los objetos reales (bolsa de monedas, mapa, martillo, cubeta, pala).

---

## 9. Cuándo una tarea está «terminada»

- [ ] Funciona en el juego, probado de principio a fin, en PC y si aplica en Android.
- [ ] Sin errores ni advertencias en la consola.
- [ ] Las pruebas de `pruebas/` relacionadas pasan, y si es un nivel nuevo, trae la suya.
- [ ] Todo tipado; `gdformat` y `gdlint` limpios.
- [ ] El arte respeta la escala (tile 16, alturas de la tabla, `scale = 1`) y la paleta.
- [ ] Nombres de archivo en snake_case.
- [ ] Revisado por otro integrante antes de llegar a `main`.
- [ ] Si cambió el diseño, el GDD está actualizado.

---

## 10. Uso de inteligencia artificial

- Ya usan IA (el plugin `godot_ai` y los generadores de `herramientas/`): bien, con estas reglas.
- **Todo lo que genera la IA se revisa, se entiende y se prueba** antes de subirlo. Nadie sube código que no pueda explicar.
- La IA sigue este documento: por eso existe `AGENTS.md` en la raíz del repositorio.
  - Lo leen DeepSeek Harness, Claude Code, Codex, Cursor, Copilot y la mayoría de las herramientas de IA para programar.
  - **No se crea un `CLAUDE.md` aparte**: Claude Code lo leería en lugar de `AGENTS.md`, y tendríamos dos copias de las reglas que se desfasan.
  - Si alguien necesita reglas sólo para su máquina, usa `AGENTS.local.md` (lo lee DeepSeek Harness), sin versionarlo.
- **Arte generado por script o IA:**
  - Usa la paleta oficial y la escala de 16 px.
  - Se revisa junto al arte hecho a mano.
  - No se mezcla si se nota distinto.
- En la entrega escolar se declara qué partes se hicieron con ayuda de IA, según lo que pida el docente.

---

## 11. Lo que hay que corregir

### En el GDD

| Sección | Dice | Problema | Propuesta |
|---|---|---|---|
| 1 y 2 «Estándares gráficos» | Personajes y objetos 64×64, escenarios 128×128, Overworld 512×512 | Confunde el lienzo con el tamaño real y con el mapa. El proyecto ya usa otra cosa | «Tiles de 16×16; personajes en lienzo de 64×64 (adultos de ~40–44 px de alto); viewport 960×540 con cámara ×2 (se ven 480×270 pixeles de arte); escala entera» |
| 4 y 4.4 | Escenario de 128×128 px con bloques de 64 | Sólo cabrían 2×2 bloques. El Nivel 1 real mide 2752×1536 px = 172×96 tiles | Medir los escenarios en tiles |
| 4.5 | Todos los objetos a 64×64 | Una bolsa del tamaño de una persona | Objetos según su tamaño real |
| 4.2 | Maletín de 8×5 | El código usa 8×6 | Igualar el GDD al juego |
| 4 y 5 | Términos de Unity | El proyecto usa Godot | Tabla de la sección 5.3 |
| 1 «Plataformas» | Sólo PC | Hay export para Android y controles táctiles | Agregar Android, o quitarlo del proyecto |
| 5, nivel 1 | Contrarreloj de 10 s y entregar a Pancho Villa | El juego ya quitó el reloj; Villa nació en 1878 | Describir el nivel como quedó; Villa explícitamente como anomalía |

### En el proyecto (por prioridad)

1. `scale_mode = integer` en `project.godot`. (La cámara ya usa zoom 2.)
2. Quitar los `scale` que quedan en el mapa general (terreno a 0.78×1.15, casas y props a 0.8–0.9) y redibujar lo que haga falta. (El Nivel 1 ya no tiene.)
3. Bajar al estudiante a la altura de la tabla (hoy es más alto que los adultos).
4. Íconos del maletín de la época y con tamaño por celda.
5. Construcciones del Nivel 1 dibujadas (hoy son bloques de tiles) y edificios más grandes para la proporción del plano.

Ya hechos (diciembre de 2026): zoom entero 2; sin `scale` en el Nivel 1; escala vieja de 61 px y tileset de 64 retirados; archivos, carpetas y nodos renombrados en español; `.apk.idsig`, `.pyc`, respaldos y demos fuera del repo y `.gitignore` ampliado.

---

## Fuentes

- Godot, *Multiple resolutions*: https://docs.godotengine.org/en/stable/tutorials/rendering/multiple_resolutions.html
- GDQuest, *Setting up pixel art graphics in Godot 4*: https://www.gdquest.com/library/pixel_art_setup_godot4/
- Godot, *GDScript style guide*: https://docs.godotengine.org/en/stable/tutorials/scripting/gdscript/gdscript_styleguide.html
- Godot, *Project organization*: https://docs.godotengine.org/en/stable/tutorials/best_practices/project_organization.html
- gdtoolkit (gdformat, gdlint): https://github.com/Scony/godot-gdscript-toolkit
- SLYNYRD, *Pixelblog 22 — Top Down Character Sprites*: https://www.slynyrd.com/blog/2019/10/21/pixelblog-22-top-down-character-sprites
- Wikipedia, *Pixel art*: https://en.wikipedia.org/wiki/Pixel_art
- 80.lv, *Moonlighter: Building Pixel Art & Preparing for Switch*: https://80.lv/articles/moonlighter-building-pixel-art-preparing-for-switch/
