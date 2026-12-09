# Nivel 4 — La locomotora en llamas (Nacozari, 7 de noviembre de 1907)

> **Ojo con el número:** por el reordenamiento del recorrido (8-dic-2026) este
> nivel es el **segundo** que juega el jugador (N1 Dolores → **N2 Nacozari** →
> N3 Congreso → N4 Alhóndiga → N5 Convergencia). La carpeta y el `nivel_id`
> siguen diciendo `nivel_04_nacozari` para no romper escenas, pruebas ni
> guardados.

**Persecución lateral a caballo.** El estudiante sale **detrás del tren** en el
patio de la estación y lo persigue por la vía, disparando a las válvulas de la
caldera y saltando los obstáculos, hasta llegar a la **palanca de desvío** antes
que la locomotora.

## Cómo se juega (una carrera)

1. **Patio.** El tren arranca; el jinete va detrás, fuera de la pantalla o en el
   borde izquierdo.
2. **Alcance.** Galopa más rápido que el tren y lo empareja; puede correr a la
   altura de cada vagón.
3. **Válvulas.** Hay **tres** (una por vagón y la locomotora). Se ilumina una a
   la vez; el jinete dispara la iluminada para aliviar presión.
4. **Cajas.** En el terraplén aparecen cajas que ruedan hacia él (150–170 px/s
   relativos). Se saltan con **Salta**.
5. **Desviación.** Al final de la vía hay una palanca. Si el jinete llega y la
   acciona **antes** de que el tren la pase, gana; si el tren pasa de frente, la
   caldera revienta y pierde.

## Decisiones de diseño (acordadas)

| Tema | Decisión |
|---|---|
| Recorrido | **12000 px** de mundo, ~**47 s** a velocidad media |
| Velocidad del jinete | **240 px/s** (galope) |
| Velocidad del tren | **200 px/s** (sale antes, se deja alcanzar) |
| Tamaño del tren | **×1.5** del actual (`scale` 0.5 → **0.75**): el vagón pasa de 64 a **96 px** de alto en pantalla |
| Ruedas | giran siempre; la locomotora lleva el émbolo animado |
| Válvulas | **3** (vagón 2, vagón 1 y locomotora), una iluminada a la vez |
| Alcance del disparo | **≤ 230 px** de distancia al punto de mira |
| Alivio por válvula | **18** de presión |
| Presión | sube sola; **100 = derrota** (la caldera revienta) |
| Daño por tocar el tren | **no** (el jinete no ataca a quien ayuda) |
| Cajas | **150–170 px/s** relativas al suelo; se saltan, no se disparan |
| Caballo | **75 px** de alto (`scale` 2.35) |
| Jinete | **56 px** (`scale` 0.875), **sentado**: la cadera sobre la silla y el caballo dibujado **después** para taparle las piernas |
| Cámara | sigue al jinete con zoom entero 2; sin zona muerta |

## HUD

- **Barra principal arriba y al centro**, **3/4 del ancho** (752 de 960 px), con
  los tramos **PATIO · ZONA URBANA · EL SEÍS · DESVIACIÓN** y dos marcas: el
  jinete (punto) y el tren (rectángulo).
- **Presión** debajo de la barra, como barra fina; se pone roja a partir de 70.
- **Objetivo:** panel con las instrucciones que sale **3 segundos** al empezar el
  nivel y se desvanece; no vuelve a aparecer durante la partida. En un reintento
  cuenta como entrada nueva y se muestra otra vez.
- **Pausa:** arriba a la derecha.

## Controles

- Teclado: `A`/`D` o flechas para galopar; `ESPACIO` saltar; `E` disparar;
  `ESC` pausa.
- Táctil: joystick a la izquierda; botones **Salta** y **Dispara** a la derecha;
  pausa arriba.
- Entrada sólo por acciones del Input Map y sus controles táctiles.

## Victoria y derrota

- **Victoria:** el jinete acciona la palanca antes de que el tren la pase.
  Marca `is_nacozari_saved` y vuelve al mapa general.
- **Derrota:** la presión llega a 100 (la caldera revienta) o el tren pasa la
  palanca antes de que el jinete llegue.

## Archivos

- Escena: `escenas/niveles/nivel_04_nacozari/nivel_04_nacozari_n4.tscn`
- Lógica: `escenas/niveles/nivel_04_nacozari/nivel_04_nacozari_n4.gd` (`NacozariLevel extends EventBase`)
- Jinete: `codigo/niveles/nacozari/corredor_lateral.gd` (`SideRunner`)
- Tren: `escenas/niveles/nivel_04_nacozari/locomotora.tscn` + `vagon_dinamita.tscn`
- Palanca: `codigo/niveles/nacozari/palanca_desvio.gd`
- HUD: `escenas/interfaz/nacozari/hud_nacozari_n4.tscn` + `codigo/interfaz/nacozari/hud_nacozari_n4.gd`
- Cajas: `codigo/niveles/nacozari/obstaculo_lateral.gd`

## Arte y créditos

- Caballo y jinete: `arte/accest_n4/caballo/` (idle/galope a izquierda y derecha)
  + `arte/personajes/jugador/jugador_caminar_derecha.png`.
- Tren: *Pixel Train* de **Kooky** (`arte/accest_n4/`, **CC-BY 4.0**).
- Válvulas: `arte/efectos/destello_espadas.png`; cajas: `arte/objetos/caja.png`.
- Crédito obligatorio: «Pixel Train — Kooky (kooky.itch.io)».

## Pendiente de implementar

1. Separar la persecución del temporizador global (ritmo propio del nivel).
2. HUD nuevo: barra al centro con marcas, presión fina y objetivo de 3 s.
3. Tren a `scale` 0.75 y móvil en la vía, con ruedas girando.
4. Jinete/caballo con los tamaños y el orden de dibujo de la tabla.
5. Palanca al final: victoria si se acciona antes que el tren, derrota si pasa.
6. Cajas a 150–170 px/s relativos.
7. Controles táctiles: joystick + Salta + Dispara + pausa.
8. Actualizar `prueba_nivel4_nacozari` y `prueba_nivel4_accesible`.

## Pruebas

- `pruebas/prueba_nivel4_nacozari.gd`: jinete a caballo, válvulas, presión,
  cajas, derrota por presión y derrota por dejar pasar el tren.
- `pruebas/prueba_nivel4_accesible.gd`: entrada desde el mapa, jinete/tren/válvulas
  dentro del mundo y cámara con zoom entero 2.
