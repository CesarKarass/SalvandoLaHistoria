# Nivel 4 — La locomotora en llamas (Nacozari, 7 de noviembre de 1907)

> **Ojo con el número:** por el reordenamiento del recorrido (8-dic-2026) este
> nivel es el **segundo** que juega el jugador (N1 Dolores → **N2 Nacozari** →
> N3 Congreso → N4 Alhóndiga → N5 Convergencia). La carpeta y el `nivel_id`
> siguen diciendo `nivel_04_nacozari` para no romper escenas, pruebas ni
> guardados.

**Persecución lateral a caballo.** El estudiante sale **detrás del tren** en el
patio de la estación y galopa a su lado **avivando el fogón**: la locomotora
pierde presión sola y, si se queda sin vapor, el fuego alcanza la dinamita. Hay
que sacar el tren del pueblo y cruzar **El Seís**.

## Cómo se juega (una carrera)

1. **Patio.** El tren arranca; el jinete sale detrás, en el borde izquierdo.
2. **Alcance.** Galopa más rápido que el tren (240 contra 200 px/s) y lo empareja.
3. **Fogón.** La presión baja **2.4 por segundo**. Cada **Palada** (E o el botón
   *Palear*) sube **26** y tiene 0.9 s de espera. Si la presión baja de 40 el
   tren pierde velocidad; si llega a **0**, se detiene y el incendio llega a los
   vagones.
4. **Cajas.** En el terraplén aparecen cajas; se saltan con **Salta**. Un golpe
   cuesta **14** de presión (te retrasa y dejas el fogón).
5. **El Seís.** Cuando el tren cruza el final de la vía (El Seís), Nacozari se
   salvó y el nivel termina.

## Decisiones de diseño

| Tema | Decisión |
|---|---|
| Recorrido | **12000 px** de mundo, ~**57 s** a velocidad media |
| Velocidad del jinete | **240 px/s** (galope) |
| Velocidad del tren | **200 px/s** (sale antes, se deja alcanzar) |
| Tamaño del tren | **×1.5** del original (`scale` 0.5 → **0.75**): vagón de **96 px** de alto en pantalla |
| Ruedas | giran siempre; la locomotora lleva el émbolo animado |
| Presión | empieza en **60**, baja sola; **≤40 frena el tren**, **0 = derrota** |
| Palada | **+26** de presión, espera de **0.9 s** |
| Cajas | **−14** de presión al chocar; se saltan, no se disparan |
| Caballo | **75 px** de alto (`scale` 2.35) |
| Jinete | **56 px** (`scale` 0.875), **sentado**: la cadera sobre la silla y el caballo dibujado **después** para taparle las piernas |
| Cámara | sigue al jinete con zoom entero 2; sin zona muerta |

## HUD

- **Barra principal arriba y al centro**, **3/4 del ancho** (752 de 960 px), con
  los tramos **PATIO · ZONA URBANA · EL SEÍS** y dos marcas: el jinete (punto) y
  el tren (rectángulo).
- **Presión** debajo de la barra, como barra fina; se pone **roja por debajo de
  40** (el tren empieza a frenarse).
- **Objetivo:** panel con las instrucciones que sale **3 segundos** al empezar el
  nivel y se desvanece; no vuelve a aparecer durante la partida. En un reintento
  cuenta como entrada nueva y se muestra otra vez.
- **Pausa:** arriba a la derecha.

## Controles

- Teclado: `A`/`D` o flechas para galopar; `ESPACIO` saltar; `E` palear;
  `ESC` pausa.
- Táctil: joystick a la izquierda; botones **Salta** y **Palear** a la derecha;
  pausa arriba.
- Entrada sólo por acciones del Input Map y sus controles táctiles.

## Victoria y derrota

- **Victoria:** el tren cruza **El Seís**. Marca `is_nacozari_saved`, muestra el
  epílogo histórico y vuelve al mapa general.
- **Derrota:** la presión llega a **0** (la locomotora se detiene y el fuego
  alcanza la dinamita).

## Fidelidad histórica

La carrera a caballo y el fogón son la parte jugable; el desenlace es el real.

| En el juego | En la historia |
|---|---|
| El jinete acompaña y aviva el fogón | Jesús García Corona y su fogonero **José Romero Moreno** reavivaron el fuego hasta **140–150 libras** de presión para mover el tren |
| El tren debe cruzar **El Seís** | El Seís es real: a seis millas de Pilares, con almacenes y casas de trabajadores |
| Romero salta y se salva | José Romero saltó por orden de García y rodó a la maleza |
| «Nacozari se salvó… Jesús murió» | García llevó la locomotora fuera del pueblo y murió en la explosión; la onda se oyó a 16 km |

Ficción declarada: el estudiante viajero del tiempo, el caballo propio y las
cajas del camino. Nada de eso se presenta como hecho histórico.

Fuentes: [Wikipedia — Jesús García Corona](https://es.wikipedia.org/wiki/Jes%C3%BAs_Garc%C3%ADa_Corona),
[CNDH — efeméride 7 de noviembre](https://www.cndh.org.mx/sites/default/files/documentos/2023-10/FRN_NOV_07-1.pdf),
[gob.mx — El héroe de Nacozari](https://www.gob.mx/agricultura%7cdgsiap/es/articulos/el-heroe-de-nacozari),
[Senado — Gaceta](https://www.senado.gob.mx/66/gaceta_del_senado/documento/27833),
[La Jornada (2007)](https://www.jornada.com.mx/2007/11/07/index.php?article=041n2est&section=estados).
Detalle y fechas de consulta en `docs/fuentes_historicas.md`.

## Archivos

- Escena: `escenas/niveles/nivel_04_nacozari/nivel_04_nacozari_n4.tscn`
- Lógica: `escenas/niveles/nivel_04_nacozari/nivel_04_nacozari_n4.gd` (`NacozariLevel extends EventBase`)
- Jinete: `codigo/niveles/nacozari/corredor_lateral.gd` (`SideRunner`)
- Tren: `escenas/niveles/nivel_04_nacozari/locomotora.tscn` + `vagon_dinamita.tscn`
- HUD: `escenas/interfaz/nacozari/hud_nacozari_n4.tscn` + `codigo/interfaz/nacozari/hud_nacozari_n4.gd`
- Cajas: `codigo/niveles/nacozari/obstaculo_lateral.gd`

## Arte y créditos

- Caballo y jinete: `arte/accest_n4/caballo/` (idle/galope a izquierda y derecha)
  + `arte/personajes/jugador/jugador_caminar_derecha.png`.
- Tren: *Pixel Train* de **Kooky** (`arte/accest_n4/`, **CC-BY 4.0**).
- Cajas: `arte/objetos/caja_n4.png`.
- Crédito obligatorio: «Pixel Train — Kooky (kooky.itch.io)».

## Pendiente

1. Sonido propio del fogón (hoy usa `objeto_usar`).
2. Variar el decorado del camino (hoy es una hilera de árboles y un color plano).
3. Repasar el ritmo con el equipo: si la espera en El Seís se siente larga.

## Pruebas

- `pruebas/prueba_nivel4_nacozari.gd`: jinete montado, presión que baja, palear,
  cajas, frenado sin presión, derrota a presión 0 y victoria al cruzar El Seís.
- `pruebas/prueba_nivel4_accesible.gd`: entrada desde el mapa, jinete/tren/cajas
  dentro del mundo y cámara con zoom entero 2.
