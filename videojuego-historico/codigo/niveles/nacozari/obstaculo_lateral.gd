class_name ObstaculoLateral
extends Area2D
## Obstáculo del terraplén (barril, caja o durmiente) que rueda hacia el
## jinete. Se destruye de un disparo (I) o al chocar con el jugador.

signal choco

@export var velocidad: float = 95.0

var _destruido: bool = false


func _ready() -> void:
	collision_layer = 0
	collision_mask = 1
	monitoring = true
	monitorable = true
	body_entered.connect(_on_body_entered)


func _process(delta: float) -> void:
	position.x -= velocidad * delta
	if position.x < -50.0:
		queue_free()


func recibir_disparo() -> void:
	if _destruido:
		return
	_destruido = true
	queue_free()


func _on_body_entered(body: Node2D) -> void:
	if _destruido or not body is SideRunner:
		return
	_destruido = true
	choco.emit()
	queue_free()
