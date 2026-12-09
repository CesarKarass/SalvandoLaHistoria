class_name PalancaDesvio
extends Area2D
## SwitchTrack del Nivel 4: bloque/palanca interactivo del entorno.
## Al interactuar avisa al nivel para que cambie `Train.CurrentPath`.

signal accionada

## Cuadro del sprite: 0 = vía principal, 1 = desvío.
@export var cuadro_desvio: int = 1

const RUTA_PACK := "res://arte/objetos/campana_con_cuerda.png"

var _usada: bool = false
var _sprite: Sprite2D
var _textura: Texture2D
var _usar_pack: bool = false


func _ready() -> void:
	collision_layer = 4
	collision_mask = 0
	monitoring = false
	monitorable = true
	_sprite = get_node_or_null("Sprite2D") as Sprite2D
	_textura = ArteNivel4.textura(ArteNivel4.PALANCA)
	if _textura == null and ResourceLoader.exists(RUTA_PACK):
		_textura = load(RUTA_PACK) as Texture2D
		_usar_pack = true
	if _sprite != null and _usar_pack:
		_sprite.position = Vector2(0, -20)
	if _sprite != null and _textura != null:
		_sprite.texture = _textura
		_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		_poner_cuadro(0)
	var aviso := get_node_or_null("Aviso") as Label
	if aviso != null:
		aviso.text = "Palanca"
		aviso.visible = false


func interact() -> void:
	if _usada:
		return
	_usada = true
	_poner_cuadro(cuadro_desvio)
	accionada.emit()


func esta_accionada() -> bool:
	return _usada


func _poner_cuadro(cuadro: int) -> void:
	if _sprite == null or _textura == null:
		return
	var atlas := AtlasTexture.new()
	atlas.atlas = _textura
	if _usar_pack:
		# Campana con cuerda: el sprite completo, sin cuadros.
		_sprite.texture = _textura
		return
	else:
		atlas.region = Rect2(float(cuadro) * 16.0, 0.0, 16.0, 24.0)
	_sprite.texture = atlas
