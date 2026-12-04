class_name MesaFabricacion
extends Area2D
## Mesa (o artesano) que fabrica una herramienta con materiales del maletín.
## Sólo funciona si el jugador todavía no tiene esa herramienta: si ya la
## obtuvo alguna vez, la mesa se apaga (regla de unicidad). Capa 3, como los
## demás objetos con los que se interactúa.

signal fabricado(item: Item)

## Arte de herramientas/generar_arte_provisional.gd si no hay `sprite_texture`.
const ARTE_MESA := "objetos/mesa_carpintero"

@export var receta: RecetaFabricacion
@export var sprite_texture: Texture2D

var activa: bool = true

@onready var _aviso: Label = $Aviso
@onready var _sprite: Sprite2D = $Sprite2D


func _ready() -> void:
	_aviso.visible = false
	if sprite_texture != null:
		_sprite.texture = sprite_texture
	elif ArteGenerado.textura(ARTE_MESA) != null:
		_sprite.texture = ArteGenerado.textura(ARTE_MESA)
	else:
		_sprite.texture = PlaceholderArt.square(24, Color(0.55, 0.38, 0.22))
	GameManager.herramienta_registrada.connect(_on_herramienta_registrada)
	if not esta_disponible():
		_apagar()
	_actualizar_aviso()


## ¿Todavía hace falta fabricar esta herramienta?
func esta_disponible() -> bool:
	if receta == null or receta.resultado == null:
		return false
	var resultado: Item = receta.resultado
	if resultado.es_unica:
		return not GameManager.herramienta_obtenida(resultado.id)
	return true


func materiales_faltantes() -> Array[StringName]:
	var faltan: Array[StringName] = []
	if receta == null:
		return faltan
	for id: StringName in receta.materiales:
		if not Inventory.has_item(id):
			faltan.append(id)
	return faltan


func puede_fabricar() -> bool:
	return activa and esta_disponible() and materiales_faltantes().is_empty()


func interact() -> void:
	if not puede_fabricar():
		_actualizar_aviso()
		return
	var resultado: Item = receta.resultado
	if receta.consume_materiales:
		for id: StringName in receta.materiales:
			Inventory.remove_item(id)
	if not Inventory.add_item(resultado):
		# Sin espacio: se devuelven los materiales para no perderlos.
		if receta.consume_materiales:
			_devolver_materiales()
		_aviso.text = "Sin espacio en el maletín"
		return
	fabricado.emit(resultado)
	_actualizar_aviso()


func set_prompt_visible(v: bool) -> void:
	_aviso.visible = v and activa
	if v:
		_actualizar_aviso()


func _actualizar_aviso() -> void:
	if receta == null or receta.resultado == null:
		_aviso.text = ""
		return
	var faltan := materiales_faltantes()
	if faltan.is_empty():
		_aviso.text = "Fabricar %s" % receta.resultado.display_name
	else:
		var nombres: Array[String] = []
		for id: StringName in faltan:
			nombres.append(String(id).replace("_", " "))
		_aviso.text = "Falta: %s" % ", ".join(nombres)


func _devolver_materiales() -> void:
	for id: StringName in receta.materiales:
		var material := load("res://datos/objetos/%s.tres" % id) as Item
		if material != null:
			Inventory.add_item(material)


func _on_herramienta_registrada(id: StringName) -> void:
	if receta != null and receta.resultado != null and receta.resultado.id == id:
		_apagar()


func _apagar() -> void:
	activa = false
	modulate = Color(0.45, 0.45, 0.45, 0.7)
	_aviso.visible = false
	set_deferred("monitorable", false)
