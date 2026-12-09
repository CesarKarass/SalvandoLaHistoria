# Nivel 4 — La locomotora en llamas (Nacozari, Sonora · 7 de noviembre de 1907)

> Reconstruido desde cero el 8-dic-2026. Es un nivel **cenital**, con la misma
> cámara (zoom 2) y la misma estética pixel art que el resto del juego. La
> carpeta conserva el nombre `nivel_04_nacozari` para no romper el mapa, las
> fichas ni las pruebas.

## Cómo está armado

Escena: `escenas/niveles/nivel_04_nacozari/nivel_04_nacozari_n4.tscn`
Lógica: `escenas/niveles/nivel_04_nacozari/nivel_04_nacozari_n4.gd` (`NacozariLevel extends EventBase`).
HUD: `escenas/interfaz/nacozari/hud_nacozari_n4.tscn` + `codigo/interfaz/nacozari/hud_nacozari_n4.gd`.
(Los archivos `*_n4` existen para que el editor no pueda sobrescribirlos con una
versión vieja abierta en otra pestaña; la ficha del mapa ya apunta ahí.)

| Nodo | Qué hace |
|---|---|
| `Mapa/CapaSuelo` | `TileMapLayer` con el `tileset_colonial.tres` del juego: aquí se pinta el pueblo |
| `Mapa/Fondo` | `Sprite2D` para un fondo opcional pintado a mano |
| `Mapa/Decorado` | capa libre para props (casas, postes, vallas) |
| `ViaPrincipal` / `ViaDesvio` | dos `Path2D`; la lógica les crea la `Curve2D` desde `puntos_principal` y `puntos_desvio` |
| `Tren` | `TrenNacozari`: avanza por la ruta activa y guarda `current_path` y `progreso` |
| `Tren/Locomotora`, `Tren/Vagon` | `Sprite2D` vacíos, listos para el arte |
| `Tren/Vapor`, `Tren/Explosion` | `AnimatedSprite2D` para humo y explosión |
| `Tren/Cuerpo` | `Area2D` (capa 2) que detecta la salida |
| `PalancaDesvio` | `SwitchTrack`: `Area2D` en capa 3 con `interact()` |
| `Obstaculos/*` | `ObstaculoVia`: dos en la vía alterna y uno en la principal |
| `Valvulas/*` | `ValvulaPresion`: alivio de presión (una vez cada una) |
| `SalidaElSeis` | `Exit_Trigger`: `Area2D` al borde derecho que detecta el tren |
| `Jugador` | instancia del jugador cenital del juego |
| `HUDNacozari` | barra de presión, objetivo, intro y resultado |
| `MenuPausa`, `ControlesTactiles` | sistemas globales del proyecto |

## Mecánicas y conexión

- **Train (spline/waypoints).** `TrenNacozari` recorre la `Curve2D` de su ruta a
  `velocidad` constante (42 px/s por defecto) y expone `progreso` (0..1).
  `desviar(nueva_ruta)` cambia `current_path` conservando la fracción de
  recorrido: es el `Train.CurrentPath = Track_Desvio` del plan.
- **BoilerTemp.** `NacozariLevel.boiler_temp` arranca en `presion_inicial` (22) y
  sube `presion_por_segundo` (2.6/s). Se muestra en la barra del HUD. A **100**
  se llama `_explotar_caldera()`: el tren reproduce su animación de explosión y
  se ejecuta `lose()` (Game Over con `REINTENTAR` / `VOLVER AL MAPA`).
- **SwitchTrack.** `PalancaDesvio.interact()` emite `accionada`; el nivel llama
  a `_tren.desviar(_via_desvio)` y cambia el objetivo del HUD.
- **Obstáculos/colliders.** `ObstaculoVia` tiene `ruta` (`principal`/`desvio`) y
  `golpes` (2). El jugador los rompe con `E`; si el tren llega a uno que sigue
  en pie, `_on_choque()` detiene el tren y pierde.
- **Exit_Trigger.** Cuando el tren cruza `SalidaElSeis` (o su `progreso` llega a
  1), `comprobar_salida()` gana si `boiler_temp < 100`; si no, pierde.
- **Victoria.** `_on_win()` pone `GameManager.set_flag("is_nacozari_saved", true)`,
  muestra «¡NACOZARI ESTÁ A SALVO!» y vuelve al mapa con
  `AparicionDesdeNivel4`.

## Personajes y diálogos

El nivel tiene dos personajes con los que hablar (usan la caja de diálogo con el
asset `arte/interfaz/dialogo/caja_dialogo.png`):

- **Jesús García** (220, 306): explica el incendio, las válvulas, la palanca y El Seis.
- **Fogonero Romero** (60, 330): avisa de la vía bloqueada y de cómo despejarla.
- **Jefe de Estación** (330, 330): resume el objetivo y las válvulas.

Diálogos en `datos/dialogos/nivel4/`, con retrato y sprite propios:
`arte/personajes/retratos/retrato_jesus_garcia.png`,
`retrato_fogonero_romero.png`, y los sprites en
`arte/personajes/npc/nivel4/`. Son arte provisional creado para el prototipo;
se pueden rehacer en Pixelorama sin tocar la lógica.

El HUD muestra un panel **OBJETIVO** con el paso actual (PASO 1/2/3) y una
**flecha amarilla** en el mundo que señala dónde ir: la palanca, luego cada
barril y al final la salida. No hay temporizador.

## Dificultad y tiempo

- Sin temporizador (`tiempo_limite = 0`): el reloj es la presión de la caldera.
- Tren a 26 px/s, presión inicial 15 y +1.1/s, cada válvula alivia 22 y los
  obstáculos se rompen de un golpe, para que el recorrido sea resoluble.
- `ExplicacionNivel` (AnimationPlayer + Sprite2D) queda como espacio para la
  animación que explique cómo ganar.

## Controles

| Acción | Teclado | Táctil |
|---|---|---|
| Moverse | WASD / flechas | joystick |
| Interactuar (palanca, obstáculo, válvula) | E | botón E |
| Maletín | I | Inv |
| Pausa | Esc | PAUSA |

## Arte: qué exportar de Pixelorama

Todo va en **`arte/accest_N4/nivel4/`** (el cargador también acepta los PNG en
la raíz de `arte/accest_N4/`). Formato: PNG con transparencia, filtro Nearest,
paleta cálida/terracota del juego.

| Archivo | Uso | Tamaño sugerido |
|---|---|---|
| `tren_locomotora.png` | `Tren/Locomotora` | 32×64 o 48×96 (cenital) |
| `tren_vagon.png` | `Tren/Vagon` | 32×48 |
| `tren_vapor.png` | `Tren/Vapor` (tira de 4 cuadros) | 64×16 (4 × 16×16) |
| `tren_explosion.png` | `Tren/Explosion` (tira de 5 cuadros) | 160×32 (5 × 32×32) |
| `palanca_desvio.png` | `PalancaDesvio` (2 cuadros: principal/desvío) | 32×24 (2 × 16×24) |
| `obstaculo_via.png` | `Obstaculos/*` | 16×16 o 22×22 |
| `valvula_presion.png` | `Valvulas/*` | 16×16 |
| `suelo_nacozari.png` | `Mapa/CapaSuelo` (opcional; también vale pintar con `tileset_colonial.tres`) | tileset 16×16 |
| `via_nacozari.png` | rieles (opcional; si no, se pintan en `Decorado`) | tileset 16×16 |

La **locomotora y el vagón ya están construidos** con el pack *Pixel Train* de
Kooky (`arte/accest_n4/`, CC-BY 4.0): la locomotora anima
`sheet_train_v18.png` (16 cuadros de 256×64) y el vagón de carga usa
`sheet_carriage_v18.png` (fila 8, el car9), con la vía `railtrack_v1.png`
repetida. Las animaciones están guardadas dentro de `locomotora.tscn` y
`vagon_dinamita.tscn` (se ven y reproducen también en el editor) y el tren va a
escala 0.5 para que el mapa de 800×600 no se vea diminuto. Crédito:
«Pixel Train — Kooky (kooky.itch.io)».

La versión anterior se componía con tiles:
`escenas/niveles/nivel_04_nacozari/locomotora.tscn` (21 tiles de
`tiles_car_body` + 4 ruedas animadas de `tiles_animated`) y
`vagon_dinamita.tscn` (12 tiles + 2 ruedas + fuego animado). Son escenas
normales: cada pieza es un `Sprite2D` con su `AtlasTexture`, editable en el
editor. Si algún día exportas un PNG completo `tren_locomotora.png` /
`tren_vagon.png`, el nivel lo usa automáticamente en lugar de la composición.

Mientras un PNG de válvula/obstáculo no exista, se usan respaldos del pack
(poste de señales para la palanca y caja de carga para los obstáculos) y las
válvulas muestran su etiqueta; no hay errores.

## Decoración y assets reutilizados

- **Suelo**: la `CapaSuelo` se pinta al cargar con el `tileset_colonial.tres`
  (tierra base, plaza de piedra y calle de ladrillo).
- **Tren**: `locomotora.tscn` y `vagon_dinamita.tscn` se componen con
  `tiles_car_body` (carrocería, ventanas, cabina, quitapiedras) y
  `tiles_animated` (ruedas animadas y fuego del vagón).
- **Rieles**: tres tramos de `bg4_railbed.png` por vía. Es la pieza de **vía**
  del pack, no el cielo/fondo de paisaje; si no gusta, se cambia por arte
  propio sin tocar la lógica.
- **Edificios y props del proyecto**: `taller`, `casa_adobe`, `iglesia`,
  `carcel`, `casa_blanca`, `edificio_dos_pisos`, `fuente`, `Oak_Tree`,
  `Oak_Tree_Small`, `arbusto`, `barril_a`, `cajas_y_barriles`, `rocas` y
  `Fences`, con colisiones en `Mapa/Edificios`.
- **Palanca y obstáculos**: si no existe `palanca_desvio.png`/`obstaculo_via.png`,
  se usan el poste de señales y la caja de carga del pack como respaldo.

## Los archivos COLLADA (.dae)

Los `.dae` son **modelos 3D**: no se cargan en la escena 2D ni se convierten
automáticamente, porque al meterlos en un nivel cenital romperían la estética
pixel art. Quedan fuera del 2D. Si quieres usar algo de ellos:

1. Ábrelos en Blender (o en el visor 3D que prefieras) y encuadra la pieza.
2. Renderiza una vista ortográfica sobre **fondo transparente** (sin el fondo
   del pack) a 32–64 px.
3. Pásalo por Pixelorama para reducirlo a la paleta y al tamaño de la tabla de
   arriba (nearest, sin suavizado).
4. Exporta el PNG con el nombre exacto de la tabla. El nivel lo tomará solo.

## Pruebas

- `pruebas/prueba_nivel4_nacozari.gd`: ruta del tren, presión, válvulas,
  SwitchTrack, obstáculos, choque, explosión y victoria con bandera.
- `pruebas/prueba_nivel4_accesible.gd`: aparición, palanca, obstáculos,
  válvulas, salida y rutas dentro del mapa; cámara con zoom 2 y límites.
