# Integración del inventario espacial

El inventario de `codigo/maletin/cuadricula_maletin.gd` ahora se utiliza en las escenas reales del videojuego, sin sustituir la API que consumen los sistemas del equipo.

## Cambios

- `globales/inventario_global.gd`: estado persistente del inventario, cuadrícula de 8 × 6; posiciones, colisiones, rotación, selección, apilamiento y capacidad. `add_item`, `remove_item`, `has_item`, `count`, `select`, `get_selected` se mantienen.
- `codigo/objetos/objeto.gd`: `grid_size`, `can_rotate`, `grid_color`, conservando los atributos de juego.
- `codigo/maletin/cuadricula_maletin.gd`: dibuja el inventario real y permite mover, rotar y seleccionar objetos. Controles de ratón y táctiles.
- `codigo/maletin/maletin_interfaz.gd`: ventana de mochila integrada; la usa la escena `escenas/interfaz/maletin/maletin.tscn`.
- `codigo/interfaz/menu_pausa.gd`: ESC cierra primero el inventario.
- `datos/objetos/`: bolsa y mapa tienen tamaños diferentes.

## Uso

- `I` o botón táctil `Inv`: mostrar/ocultar la mochila.
- Clic o toque: seleccionar el objeto (el evento 1 usa el seleccionado).
- Arrastrar con ratón o dedo: mover dentro de la cuadrícula.
- `R` o botón **Rotar**: girar el objeto seleccionado; durante el arrastre, `R` gira la vista previa.
- `1`–`4`: seleccionar por índice los primeros cuatro objetos.
- `Esc`: cierra la mochila antes de abrir el menú de pausa.

## Pruebas

Desde `videojuego-historico/`:

```bash
godot --headless --path . --import
godot --headless --path . res://pruebas/prueba_maletin_cuadricula.tscn
godot --headless --path . res://pruebas/prueba_fase5_objetos.tscn
```

Abrir el proyecto en Godot 4.7+ y ejecutar `F5` (menú → jugar). (La demo aislada con objetos de plantilla se retiró en diciembre de 2026.)

## Consideraciones

- El sistema evita recoger una cantidad si no cabe completamente; el Pickup permanece en el mundo y muestra un aviso de espacio insuficiente.
- Se preservan las escenas existentes de Overworld, Evento 1 y el sistema de selección para la condición de victoria.
- Los borradores del prototipo original (`item_ui.gd`, `inventory_item.gd`, `item_data.gd`) ya se retiraron.
- No se implementa guardado permanente en disco entre sesiones; la persistencia es entre escenas (el autoload se reinicia al comenzar una partida).
