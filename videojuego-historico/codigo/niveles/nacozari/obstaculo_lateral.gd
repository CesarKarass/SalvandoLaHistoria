class_name ObstaculoLateral
extends Area2D
## Caja del terraplén (Nivel 4). Está clavada en el camino: el jinete la salta
## o, si la toca, sube la presión de la caldera.

signal choco

## Textura de la caja (se asigna desde el nivel).
var textura: Texture2D

var _destruido: bool = false


func _ready() -> void:
	collision_layer = 0
	collision_mask = 1
	monitoring = true
	monitorable = true
	body_entered.connect(_on_body_entered)
	var sprite := Sprite2D.new()
	sprite.name = "Sprite2D"
	sprite.texture = textura
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	add_child(sprite)
	var forma := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(20, 20)
	forma.shape = rect
	add_child(forma)


func _on_body_entered(body: Node2D) -> void:
	if _destruido or not body is SideRunner:
		return
	_destruido = true
	choco.emit()
	queue_free()
