# Nivel 4 — La locomotora en llamas (Nacozari, 1907)

## Integración

La escena se encuentra en `escenas/niveles/nivel_04_nacozari/nivel_04_nacozari.tscn` y su lógica principal en `escenas/niveles/nivel_04_nacozari/nivel_04_nacozari.gd`. Hereda de `EventBase`, desactiva el temporizador clásico y usa la presión de la caldera como condición de derrota.

El nivel conserva el juego cenital original y crea un personaje independiente (`SideRunner`) para el tramo lateral. La cámara lateral mantiene el zoom entero 2. El mapa general incorpora un arco de entrada de prototipo a Nacozari y un punto de regreso. Ese arco es acceso temporal directo al Nivel 4 mientras los niveles 2 y 3 todavía no están implementados.

## Mecánicas implementadas

- Avance de ruta de 0 a 100 %, con un tramo urbano crítico y la salida exterior «El Seis».
- Presión inicial de 28 puntos, aumento continuo de 4.2 puntos por segundo y liberación de 18 puntos al impactar una válvula activa.
- Tres válvulas de vapor con calentamiento amarillo, naranja y rojo; después de un impacto entran en enfriamiento.
- Movimiento lateral, salto y límites horizontales para el corredor.
- Barriles, cajas y durmientes que se pueden destruir o esquivar; un impacto penaliza la presión.
- Condición de victoria al llegar al 100 % con presión inferior a 100; la sobrepresión provoca derrota dentro de la franja urbana. Si el convoy ya salió del caserío pero la presión continúa al máximo al llegar al final, el recorrido también se marca como fallido.
- Pantallas de introducción, victoria y derrota, reintento y retorno al mapa; el retorno usa el marcador `AparicionDesdeNivel4`.

## Controles

| Acción | Teclado | Control táctil |
|---|---|---|
| Correr | A / D o flechas | Flechas izquierda / derecha |
| Saltar | Espacio | SALTO |
| Disparar a la válvula activa | E | VÁLVULA |
| Destruir obstáculos | I | OBSTÁCULO |
| Pausar | Esc | Menú de pausa del juego |

## Arte provisional

El escenario, la locomotora, el fuego, el humo, el corredor, las válvulas y los obstáculos se dibujan con primitivas de GDScript para evitar depender de archivos externos. Son marcadores visuales temporales; deben sustituirse por sprites finales de Pixelorama respetando las reglas del proyecto (nearest, píxel entero, 16 bits y paleta oficial).

## Parámetros iniciales de balanceo

| Parámetro | Valor |
|---|---:|
| Duración de la ruta | 58 s |
| Presión inicial | 28 / 100 |
| Aumento de presión | 4.2 / s |
| Reducción al acertar válvula | 18 puntos |
| Ventana de válvula activa | 4 s |
| Intervalo de obstáculos | 2.55 s |
| Penalización por choque | 12 puntos |

Estos valores son provisionales y requieren pruebas de juego con teclado y pantalla táctil.

## Pruebas

Ejecutar desde la raíz del repositorio, con Godot 4.7 instalado:

```bash
godot --headless --path videojuego-historico res://pruebas/prueba_nivel4_nacozari.tscn
godot --headless --path videojuego-historico res://pruebas/prueba_nivel4_accesible.tscn
```

La primera revisa la estructura, las válvulas y las rutas de derrota/victoria; la segunda comprueba el portal del mapa y que el corredor pueda alcanzar las válvulas y los obstáculos desde el carril.

## Pendiente antes de publicación

Los datos históricos y el diálogo final se tomaron de la especificación de Nivel 4 proporcionada por el equipo. Esa especificación no adjunta fuentes históricas primarias; antes de publicar la versión definitiva hay que verificar fechas, nombres, frases atribuidas y detalles del accidente con fuentes institucionales y añadirlas a `docs/fuentes_historicas.md`.
