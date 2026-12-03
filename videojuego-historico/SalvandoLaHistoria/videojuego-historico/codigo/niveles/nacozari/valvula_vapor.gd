class_name SteamValve
extends Area2D
## Válvula de alivio con calentamiento por etapas y enfriamiento tras el impacto.

signal hit

const COOLING_DURATION: float = 2.25

var is_active: bool = false
var is_cooling: bool = false
var heat: float = 0.0
var _cooldown_remaining: float = 0.0
var _steam_remaining: float = 0.0

func _ready() -> void:
	collision_layer = 2
	collision_mask = 0
	monitoring = true
	monitorable = true
	queue_redraw()

func set_active(active: bool) -> bool:
	if active and is_cooling:
		return false
	is_active = active
	if active:
		heat = maxf(heat, 0.08)
	queue_redraw()
	return true

func receive_shot() -> void:
	if not is_active or is_cooling:
		return
	is_active = false
	is_cooling = true
	_cooldown_remaining = COOLING_DURATION
	_steam_remaining = 0.7
	heat = 0.0
	hit.emit()
	queue_redraw()

func _process(delta: float) -> void:
	_steam_remaining = maxf(0.0, _steam_remaining - delta)
	if is_active:
		heat = minf(1.0, heat + delta / 4.0)
	elif is_cooling:
		_cooldown_remaining -= delta
		if _cooldown_remaining <= 0.0:
			is_cooling = false
			heat = 0.0
	else:
		heat = move_toward(heat, 0.0, delta * 0.55)
	queue_redraw()

func heat_stage() -> int:
	if not is_active:
		return 0
	if heat < 0.34:
		return 1
	if heat < 0.68:
		return 2
	return 3

func _draw() -> void:
	var outer: Color = Color("#514237")
	var metal: Color = Color("#A9A49A")
	var glow: Color = Color("#E4C64D")
	if is_active:
		match heat_stage():
			1:
				glow = Color("#F1D75A")
			2:
				glow = Color("#E98A35")
			_:
				glow = Color("#D94C36")
	elif is_cooling:
		glow = Color("#6A9A9A")
	draw_circle(Vector2.ZERO, 11.0, outer)
	draw_circle(Vector2.ZERO, 8.0, metal)
	draw_circle(Vector2.ZERO, 4.0, glow)
	draw_rect(Rect2(-2.0, -15.0, 4.0, 5.0), metal)
	draw_rect(Rect2(-7.0, 10.0, 14.0, 3.0), outer)
	if is_active:
		draw_arc(Vector2.ZERO, 16.0, -PI * 0.8, -PI * 0.2, 16, glow, 3.0)
	if _steam_remaining > 0.0:
		var steam_alpha: float = _steam_remaining / 0.7
		for index: int in range(4):
			var puff_y: float = -12.0 - float(index) * 6.0 - (0.7 - _steam_remaining) * 13.0
			var puff_x: float = float(index % 2) * 5.0 - 2.5
			var puff_color: Color = Color(0.88, 0.91, 0.87, steam_alpha * (0.34 - float(index) * 0.055))
			draw_circle(Vector2(puff_x, puff_y), 3.0 + float(index), puff_color)
