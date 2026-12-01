class_name BenchZone
extends Area2D
## Zona de banco de la plaza: al pisarla el personaje se sienta (animación
## breve del sprite) y al salir de la zona vuelve a ponerse de pie.
## Detecta al jugador (capa 1) con su propia máscara; no es interactuable.

## Dirección a la que mira el personaje al sentarse.
@export var facing: String = "down"

func _ready() -> void:
	monitoring = true
	monitorable = false
	collision_layer = 0
	collision_mask = 1  # detecta al jugador (capa 1)
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)

func _on_body_entered(body: Node2D) -> void:
	if body is Player and body.has_method("sit_on"):
		body.sit_on(global_position, facing)

func _on_body_exited(body: Node2D) -> void:
	if body is Player and body.has_method("stand_up"):
		body.stand_up()
