class_name NacozariDirtRoad
extends Node2D
## Camino de tierra del jinete. Sustituye la segunda vía ferroviaria.

@export var ground_y: float = 246.0
@export var texture_spacing: float = 28.0

var _scroll_offset: float = 0.0
var _running: bool = false

func set_running(running: bool) -> void:
	_running = running

func _process(delta: float) -> void:
	if not _running:
		return
	_scroll_offset = fposmod(_scroll_offset + delta * 72.0, texture_spacing)
	queue_redraw()

func _draw() -> void:
	# Camino ancho y continuo, sin durmientes ni rieles.
	draw_rect(Rect2(-24.0, ground_y - 4.0, 528.0, 32.0), Color("#765034"))
	draw_rect(Rect2(-24.0, ground_y - 4.0, 528.0, 4.0), Color("#B18152"))
	draw_rect(Rect2(-24.0, ground_y, 528.0, 3.0), Color("#9A6A43"))
	draw_rect(Rect2(-24.0, ground_y + 13.0, 528.0, 2.0), Color("#5C3D2A", 0.75))
	draw_rect(Rect2(-24.0, ground_y + 24.0, 528.0, 2.0), Color("#5C3D2A", 0.55))
	# Marcas pequeñas de grava que se desplazan para comunicar avance.
	for index: int in range(-2, 22):
		var x: float = float(index) * texture_spacing - _scroll_offset
		var y: float = ground_y + float((index * 7) % 13) + 5.0
		draw_rect(Rect2(x, y, 5.0, 2.0), Color("#C09260", 0.8))
		draw_rect(Rect2(x + 11.0, y + 7.0, 3.0, 2.0), Color("#493223", 0.65))
	# Borde irregular de tierra en la parte baja del camino.
	draw_rect(Rect2(-24.0, ground_y + 27.0, 528.0, 3.0), Color("#4A3325"))
