class_name ValvulaPresion
extends Area2D
## Válvula de alivio del Nivel 4: al interactuar suelta vapor y baja la
## presión de la caldera. Cada válvula se usa una vez.

signal abierta

var _abierta: bool = false
var _sprite: Sprite2D


func _ready() -> void:
	collision_layer = 4
	collision_mask = 0
	monitoring = false
	monitorable = true
	_sprite = get_node_or_null("Sprite2D") as Sprite2D
	if _sprite != null:
		var textura := ArteNivel4.textura(ArteNivel4.VALVULA)
		if textura == null:
			var ruta_farol := "res://arte/objetos/farola.png"
			if ResourceLoader.exists(ruta_farol):
				textura = load(ruta_farol) as Texture2D
		if textura != null:
			_sprite.texture = textura
			_sprite.position = Vector2(0, -30)
			_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST


func interact() -> void:
	if _abierta:
		return
	_abierta = true
	if _sprite != null:
		_sprite.modulate = Color(0.72, 0.72, 0.72)
	abierta.emit()


func esta_abierta() -> bool:
	return _abierta
