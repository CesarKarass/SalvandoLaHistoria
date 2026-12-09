# Nivel 4 — La locomotora en llamas (Nacozari, 7 de noviembre de 1907)

**Side-scroller** construido según el plan actualizado «Desarrollo NV4»:
el tren avanza de izquierda a derecha por la vía superior y el estudiante
galopa por el terraplén inferior **montado a caballo**, disparando a las
válvulas de la locomotora y despejando el camino.

## Archivos

- Escena: `escenas/niveles/nivel_04_nacozari/nivel_04_nacozari_n4.tscn`
- Lógica: `escenas/niveles/nivel_04_nacozari/nivel_04_nacozari_n4.gd` (`NacozariLevel extends EventBase`)
- Jinete: `codigo/niveles/nacozari/corredor_lateral.gd` (`SideRunner`)
- Obstáculos: `codigo/niveles/nacozari/obstaculo_lateral.gd`
- HUD: `escenas/interfaz/nacozari/hud_nacozari_n4.tscn` + `codigo/interfaz/nacozari/hud_nacozari_n4.gd`

## Mecánicas

- **Ruta 0–100** en 55 s: Estación de Patio → Zona Urbana (34–74, franja
  crítica) → Límite Exterior «El Seis» (100). Barra superior con los tres tramos.
- **Presión de caldera** (`BoilerPressure` 0–100): sube sola. Si llega a 100
  dentro de la zona urbana, se pierde. Al cruzar El Seis con presión < 100, se gana
  y se activa `is_nacozari_saved`.
- **Tres válvulas** sobre la locomotora: se calientan y se encienden en orden.
  `E` dispara a la iluminada y alivia **18** puntos; luego pasa a la siguiente.
- **Obstáculos** (barriles) en el carril inferior: se destruyen con `I`; si
  chocan con el jinete, suben la presión.
- **Sin temporizador**: el reloj es la presión. Sin pantalla de introducción.
- HUD con barra de ruta, manómetro y objetivo siempre visible.

## Controles

- `A` / `D` (o flechas): galopar.
- `ESPACIO`: saltar.
- `E`: disparar a la válvula iluminada.
- `I`: destruir el barril más cercano.
- `ESC` / botón de pausa: pausa.

## Arte y créditos

- Caballo y jinete: `arte/accest_n4/caballo/` (idle/galope a izquierda y derecha)
  + `arte/personajes/jugador/jugador_caminar_derecha.png`.
- Tren: *Pixel Train* de **Kooky** (`arte/accest_n4/`, **CC-BY 4.0**), con sus
  animaciones guardadas en `locomotora.tscn` y `vagon_dinamita.tscn`.
- Válvulas: `arte/efectos/destello_espadas.png`; obstáculos: `arte/objetos/barril.png`.
- Crédito obligatorio del pack: «Pixel Train — Kooky (kooky.itch.io)».

## Pruebas

- `pruebas/prueba_nivel4_nacozari.gd`: jinete a caballo, válvulas, presión,
  obstáculos, derrota en la zona urbana y victoria con presión baja.
- `pruebas/prueba_nivel4_accesible.gd`: entrada desde el mapa, jinete/tren/válvulas
  dentro del mundo y cámara con zoom entero 2.
