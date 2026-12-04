class_name MarcadorNivel
extends Area2D
## Sello del mapa general que abre la ficha de un destino cuando el jugador
## pasa por encima. Se crea por código desde `mapa_mexico.gd` con su FichaMapa.

signal ficha_tocada(ficha: FichaMapa, marcador: MarcadorNivel)

const TEXTURA_ABIERTO := "res://arte/mapa/marcador.png"
const TEXTURA_CERRADO := "res://arte/mapa/marcador_bloqueado.png"
const TEXTO_BLOQUEADO := " · bloqueado"

## En el recuadro del Bajío el nombre va en un rótulo fijo de la escena.
@export var mostrar_etiqueta: bool = true

## Datos del destino. Se asigna antes de añadir el marcador al árbol.
var ficha: FichaMapa

var _icono: Sprite2D
var _etiqueta: Label
var _esperando_salida: bool = false


func _ready() -> void:
	collision_layer = 0
	collision_mask = 1
	monitoring = true
	if ficha == null:
		push_error("MarcadorNivel sin ficha")
		return
	var forma := CollisionShape2D.new()
	forma.name = "Colision"
	var circulo := CircleShape2D.new()
	circulo.radius = 14.0
	forma.shape = circulo
	add_child(forma)

	_icono = Sprite2D.new()
	_icono.name = "Sello"
	_icono.texture = load(TEXTURA_ABIERTO if Desbloqueos.esta_desbloqueada(ficha) else TEXTURA_CERRADO)
	_icono.position = Vector2(0, -10)
	add_child(_icono)

	if not mostrar_etiqueta:
		body_entered.connect(_on_body_entered)
		body_exited.connect(_on_body_exited)
		return

	_etiqueta = Label.new()
	_etiqueta.name = "Etiqueta"
	_etiqueta.text = ficha.nombre
	if not Desbloqueos.esta_desbloqueada(ficha):
		_etiqueta.text += TEXTO_BLOQUEADO
	_etiqueta.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_etiqueta.position = Vector2(-70, 8)
	_etiqueta.size = Vector2(140, 20)
	_etiqueta.add_theme_font_size_override("font_size", 12)
	_etiqueta.add_theme_color_override("font_color", Color("#3b2a1a"))
	_etiqueta.add_theme_color_override("font_outline_color", Color("#e8d5a8"))
	_etiqueta.add_theme_constant_override("outline_size", 4)
	add_child(_etiqueta)

	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)


func _on_body_entered(body: Node2D) -> void:
	if _esperando_salida or body == null or not body.is_in_group("player"):
		return
	_esperando_salida = true
	ficha_tocada.emit(ficha, self)


func _on_body_exited(body: Node2D) -> void:
	if body != null and body.is_in_group("player"):
		_esperando_salida = false


## Vuelve a mostrar el sello con el estado de desbloqueo actual.
func refrescar() -> void:
	if _icono == null or ficha == null:
		return
	var abierto := Desbloqueos.esta_desbloqueada(ficha)
	_icono.texture = load(TEXTURA_ABIERTO if abierto else TEXTURA_CERRADO)
	if _etiqueta != null:
		_etiqueta.text = ficha.nombre if abierto else ficha.nombre + TEXTO_BLOQUEADO
