class_name NacozariObstacle
extends Area2D
## Obstáculos destructibles del terraplén: barril, caja o durmiente.

signal collided_with_runner
signal destroyed

@export_enum("barril", "caja", "durmiente") var obstacle_type: String = "barril"
@export var travel_speed: float = 95.0

var _removed: bool = false

func _ready() -> void:
	collision_layer = 4
	collision_mask = 1
	monitoring = true
	monitorable = true
	body_entered.connect(_on_body_entered)
	queue_redraw()

func _process(delta: float) -> void:
	position.x -= travel_speed * delta
	if position.x < -35.0:
		queue_free()

func recibir_disparo() -> void:
	if _removed:
		return
	_removed = true
	destroyed.emit()
	queue_free()

func _on_body_entered(body: Node2D) -> void:
	if _removed or not body is SideRunner:
		return
	_removed = true
	collided_with_runner.emit()
	queue_free()

func _draw() -> void:
	match obstacle_type:
		"caja":
			draw_rect(Rect2(-11, -25, 22, 24), Color("#865234"))
			draw_rect(Rect2(-11, -25, 22, 4), Color("#C28A51"))
			draw_line(Vector2(-9, -22), Vector2(9, -4), Color("#4A3025"), 2.0)
			draw_line(Vector2(9, -22), Vector2(-9, -4), Color("#4A3025"), 2.0)
		"durmiente":
			draw_rect(Rect2(-19, -12, 38, 12), Color("#5D3B2B"))
			draw_rect(Rect2(-17, -12, 34, 3), Color("#9B7048"))
			for x: float in [-13.0, 0.0, 13.0]:
				draw_rect(Rect2(x, -5, 3, 5), Color("#392A22"))
		_:
			draw_rect(Rect2(-10, -25, 20, 24), Color("#85502E"))
			draw_rect(Rect2(-10, -23, 20, 3), Color("#C18A4D"))
			draw_rect(Rect2(-10, -12, 20, 3), Color("#C18A4D"))
			draw_rect(Rect2(-3, -23, 6, 21), Color("#533625"))
