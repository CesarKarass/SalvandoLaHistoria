extends Area2D
## Proyectil provisional: la dirección la calcula el nivel según el objetivo.

@export var speed: float = 470.0
@export var lifetime: float = 1.6

var direction: Vector2 = Vector2.RIGHT
var _remaining: float = 0.0

func _ready() -> void:
	collision_layer = 0
	monitoring = true
	monitorable = false
	area_entered.connect(_on_area_entered)
	_remaining = lifetime
	queue_redraw()

func launch(target_position: Vector2, target_mask: int) -> void:
	var delta: Vector2 = target_position - global_position
	direction = delta.normalized() if delta.length_squared() > 0.001 else Vector2.RIGHT
	collision_mask = target_mask

func _physics_process(delta: float) -> void:
	global_position += direction * speed * delta
	_remaining -= delta
	if _remaining <= 0.0:
		queue_free()

func _on_area_entered(area: Area2D) -> void:
	if area.has_method("receive_shot"):
		area.call("receive_shot")
	elif area.has_method("recibir_disparo"):
		area.call("recibir_disparo")
	queue_free()

func _draw() -> void:
	draw_circle(Vector2.ZERO, 3.0, Color("#F5D66B"))
	draw_circle(Vector2.ZERO, 1.4, Color("#FFF4C2"))
