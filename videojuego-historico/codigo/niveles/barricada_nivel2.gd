class_name BarricadaNivel2
extends Area2D
## Bloque de mobiliario de la barricada del Congreso (Nivel 2, ruta 1).
## Es un Area2D para que el jugador pueda interactuar y un StaticBody2D hijo
## para bloquear el paso. Sólo se retira con martillo o palanca en el maletín.

signal retirado
signal sin_herramienta

const HERRAMIENTAS: Array[StringName] = [&"martillo", &"palanca"]

@export var tamano: Vector2 = Vector2(24, 24)
@export var color: Color = Color("#6b4a2f")

var _aviso: Label


func _ready() -> void:
	collision_layer = 4
	collision_mask = 0
	monitoring = false
	monitorable = true
	_construir_cuerpo()
	_construir_sprite()
	_aviso = Label.new()
	_aviso.name = "Aviso"
	_aviso.text = "Quitar"
	_aviso.position = Vector2(0, -tamano.y - 14.0)
	_aviso.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_aviso.visible = false
	add_child(_aviso)


func interact() -> void:
	if tiene_herramienta():
		retirado.emit()
		queue_free()
	else:
		sin_herramienta.emit()


func set_prompt_visible(visible_aviso: bool) -> void:
	if _aviso != null:
		_aviso.visible = visible_aviso


func tiene_herramienta() -> bool:
	for id: StringName in HERRAMIENTAS:
		if Inventory.has_item(id):
			return true
	return false


func _construir_cuerpo() -> void:
	var cuerpo := StaticBody2D.new()
	cuerpo.name = "Cuerpo"
	cuerpo.collision_layer = 2
	cuerpo.collision_mask = 0
	var forma := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = tamano
	forma.shape = rect
	cuerpo.add_child(forma)
	add_child(cuerpo)


func _construir_sprite() -> void:
	var sprite := Sprite2D.new()
	sprite.name = "Sprite2D"
	sprite.texture = PlaceholderArt.square(int(tamano.x), color)
	sprite.position = Vector2(0, -tamano.y * 0.5)
	var tex := ArteGenerado.textura("objetos/barricada_muebles")
	if tex != null:
		# Encima de su colisión (centrada en el origen).
		sprite.texture = tex
		sprite.position = Vector2.ZERO
	add_child(sprite)
