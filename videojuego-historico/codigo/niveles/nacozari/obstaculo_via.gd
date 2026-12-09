class_name ObstaculoVia
extends Area2D
## Obstáculo destructible de la vía (colliders del plan). El jugador lo rompe
## interactuando; si el tren lo alcanza antes, choca.

signal destruido

## Ruta a la que pertenece: "principal" o "desvio".
@export_enum("principal", "desvio") var ruta: String = "desvio"
## Golpes necesarios para despejarlo.
@export var golpes: int = 2

var _golpes_restantes: int = 0
var _destruido: bool = false
var _sprite: Sprite2D


func _ready() -> void:
	collision_layer = 4
	collision_mask = 0
	monitoring = false
	monitorable = true
	_golpes_restantes = maxi(1, golpes)
	_sprite = get_node_or_null("Sprite2D") as Sprite2D
	if _sprite != null:
		var textura := ArteNivel4.textura(ArteNivel4.OBSTACULO)
		if textura == null:
			var ruta_pack := "res://arte/objetos/barril.png"
			if ResourceLoader.exists(ruta_pack):
				textura = load(ruta_pack) as Texture2D
		if textura != null:
			_sprite.texture = textura
			_sprite.position = Vector2(0, -10)
			_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST


func interact() -> void:
	if _destruido:
		return
	_golpes_restantes -= 1
	if _golpes_restantes > 0:
		return
	_destruido = true
	visible = false
	monitorable = false
	destruido.emit()
	queue_free()


func esta_destruido() -> bool:
	return _destruido


## ¿Este obstáculo bloquea a un tren que va por `ruta_tren` y ya pasó su x?
func bloquea(ruta_tren: String, x_tren: float) -> bool:
	return not _destruido and ruta == ruta_tren and x_tren >= global_position.x - 8.0
