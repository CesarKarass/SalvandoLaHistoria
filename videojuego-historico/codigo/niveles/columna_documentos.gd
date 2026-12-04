class_name ColumnaDocumentos
extends Area2D
## Columna de clasificación del Nivel 2: recibe el documento seleccionado en el
## maletín y comprueba si corresponde a su época. El nivel decide cuáles son
## correctos con `configurar()`.

signal acertado(item: Item)
signal fallado(item: Item)
signal sin_documento

const VALIDO_PARA := &"documento_nivel2"

@export var titulo: String = "Ley de 1857"
## Si es true, acepta los documentos de la Constitución; si no, los anacrónicos.
@export var espera_correctos: bool = true
@export var color: Color = Color("#8c6a3f")

var ids_correctos: Array[StringName] = []

var _aviso: Label


func _ready() -> void:
	collision_layer = 4
	collision_mask = 0
	monitoring = false
	monitorable = true
	_construir_cuerpo()
	_construir_sprite()
	var etiqueta := Label.new()
	etiqueta.name = "Titulo"
	etiqueta.text = titulo
	etiqueta.position = Vector2(0, -52)
	etiqueta.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	etiqueta.add_theme_font_size_override("font_size", 11)
	add_child(etiqueta)
	_aviso = Label.new()
	_aviso.name = "Aviso"
	_aviso.text = "Clasificar"
	_aviso.position = Vector2(0, -34)
	_aviso.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_aviso.visible = false
	add_child(_aviso)


func configurar(correctos: Array[StringName]) -> void:
	ids_correctos = correctos


func interact() -> void:
	var item := Inventory.get_selected()
	if item == null or not item.valid_for.has(VALIDO_PARA):
		sin_documento.emit()
		return
	var es_correcto: bool = item.id in ids_correctos
	if es_correcto == espera_correctos:
		Inventory.remove_item(item.id)
		acertado.emit(item)
	else:
		fallado.emit(item)


func set_prompt_visible(visible_aviso: bool) -> void:
	if _aviso != null:
		_aviso.visible = visible_aviso


func _construir_cuerpo() -> void:
	var forma := CollisionShape2D.new()
	var circulo := CircleShape2D.new()
	circulo.radius = 18.0
	forma.shape = circulo
	add_child(forma)


func _construir_sprite() -> void:
	var sprite := Sprite2D.new()
	sprite.name = "Sprite2D"
	sprite.texture = PlaceholderArt.square(20, color)
	sprite.position = Vector2(0, -20)
	var tex := ArteGenerado.textura(
		"objetos/caja_documentos_" + ("ley" if espera_correctos else "epoca")
	)
	if tex != null:
		ArteGenerado.colocar(sprite, tex)
	add_child(sprite)
