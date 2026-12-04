class_name Saboteador
extends Area2D
## Intruso temporal del Nivel 3: un bombero fuera de época con extintor.
##
## Apaga las teas y cubre de chispas la cuesta. El jugador lo frena con la
## cubeta de agua; al frenarlo, su zona de fuego queda cubierta.

signal frenado
signal sin_agua

const RADIO := 14.0
const COLOR_ACTIVO := Color(0.45, 0.55, 0.95)
const COLOR_FRENADO := Color(0.45, 0.55, 0.95, 0.35)

## Texto del aviso flotante.
@export var prompt_text: String = "Frenar"
@export var activo: bool = true

var _marca: Sprite2D
var _aviso: Label


func _ready() -> void:
	collision_layer = 4
	collision_mask = 0
	monitoring = false
	monitorable = true
	var forma := CollisionShape2D.new()
	forma.name = "Colision"
	var circulo := CircleShape2D.new()
	circulo.radius = RADIO
	forma.shape = circulo
	add_child(forma)
	_marca = Sprite2D.new()
	_marca.name = "Sprite"
	_marca.texture = PlaceholderArt.circle(int(RADIO), COLOR_ACTIVO)
	_marca.position = Vector2(0, -18)
	var tex := ArteGenerado.textura("personajes/saboteador")
	if tex != null:
		ArteGenerado.colocar(_marca, tex)
	add_child(_marca)
	_aviso = Label.new()
	_aviso.name = "Aviso"
	_aviso.text = prompt_text
	_aviso.position = Vector2(-30, 12)
	_aviso.add_theme_color_override("font_color", Color(1, 1, 1))
	_aviso.add_theme_color_override("font_outline_color", Color(0.1, 0.1, 0.1))
	_aviso.add_theme_constant_override("outline_size", 4)
	_aviso.visible = false
	add_child(_aviso)


func interact() -> void:
	if not activo:
		return
	if Inventory.has_item(&"cubeta_agua"):
		activo = false
		_marca.modulate = COLOR_FRENADO
		_aviso.text = "Frenado"
		frenado.emit()
	else:
		sin_agua.emit()


func set_prompt_visible(v: bool) -> void:
	if _aviso != null:
		_aviso.visible = v
