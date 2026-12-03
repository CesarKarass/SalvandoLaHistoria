extends Node2D
## Dibuja una vía de rieles de estilo provisional en coordenadas de mundo.

@export var rail_y: float = 175.0
@export var sleeper_spacing: float = 24.0
@export var lower_lane: bool = false

var _scroll_offset: float = 0.0
var _running: bool = false

func set_running(running: bool) -> void:
	_running = running

func _process(delta: float) -> void:
	if not _running:
		return
	_scroll_offset = fposmod(_scroll_offset + delta * 72.0, sleeper_spacing)
	queue_redraw()

func _draw() -> void:
	var sleeper_color: Color = Color("#57402F") if not lower_lane else Color("#654831")
	var rail_color: Color = Color("#8C8F89")
	for index: int in range(-2, 24):
		var x: float = float(index) * sleeper_spacing - _scroll_offset
		draw_rect(Rect2(x, rail_y - 4.0, 15.0, 12.0), sleeper_color)
	draw_rect(Rect2(-24.0, rail_y - 2.0, 528.0, 3.0), Color("#373A3C"))
	draw_rect(Rect2(-24.0, rail_y + 5.0, 528.0, 3.0), rail_color)
	draw_rect(Rect2(-24.0, rail_y + 8.0, 528.0, 2.0), Color("#4D4D48"))
