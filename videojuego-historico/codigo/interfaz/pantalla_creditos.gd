class_name PantallaCreditos
extends Control
## Créditos del juego: se muestran al terminar el Nivel 5 (`juego_terminado`).
## El texto sube solo; «Volver al menú» (o confirmar / cancelar / interactuar)
## regresa al menú principal. El texto viene de `datos/interfaz/creditos.tres`.

const MENU_PRINCIPAL := "res://escenas/interfaz/menus/menu_principal.tscn"
const VELOCIDAD := 28.0
const TAMANO_TITULO := 22
const TAMANO_TEXTO := 14
const ESPACIO := 12.0
const COLOR_FONDO := Color(0.07, 0.06, 0.09)
const COLOR_TITULO := Color(0.95, 0.82, 0.52)
const MARGEN_BOTON := 16.0

@export var datos: DatosCreditos

## Sube hasta que el último renglón sale por arriba; luego se queda quieto.
var terminado: bool = false

var _lista: VBoxContainer = null
var _boton: Button = null


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	var fondo := ColorRect.new()
	fondo.name = "Fondo"
	fondo.color = COLOR_FONDO
	fondo.set_anchors_preset(Control.PRESET_FULL_RECT)
	fondo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(fondo)
	_lista = VBoxContainer.new()
	_lista.name = "Lista"
	_lista.alignment = BoxContainer.ALIGNMENT_CENTER
	add_child(_lista)
	for linea: String in lineas():
		_lista.add_child(_crear_renglon(linea))
	_boton = Button.new()
	_boton.name = "BotonVolver"
	_boton.text = "Volver al menú"
	_boton.pressed.connect(volver)
	add_child(_boton)
	_acomodar()
	get_viewport().size_changed.connect(_acomodar)
	_lista.position.y = get_viewport_rect().size.y
	_boton.call_deferred("grab_focus")


func lineas() -> Array[String]:
	return datos.lineas if datos != null else ([] as Array[String])


func _process(delta: float) -> void:
	if terminado or _lista == null:
		return
	_lista.position.y -= VELOCIDAD * delta
	if _lista.position.y + _lista.size.y < 0.0:
		_lista.position.y = get_viewport_rect().size.y
		terminado = true


func _unhandled_input(event: InputEvent) -> void:
	for accion: String in ["confirm", "cancel", "interact"]:
		if InputMap.has_action(accion) and event.is_action_pressed(accion):
			get_viewport().set_input_as_handled()
			volver()
			return


func volver() -> void:
	SceneTransition.change_scene(MENU_PRINCIPAL, "")


func _crear_renglon(linea: String) -> Control:
	if linea.is_empty():
		var espacio := Control.new()
		espacio.custom_minimum_size = Vector2(0, ESPACIO)
		return espacio
	var texto := Label.new()
	texto.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	texto.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	if linea.begins_with("# "):
		texto.text = linea.substr(2)
		texto.add_theme_font_size_override("font_size", TAMANO_TITULO)
		texto.add_theme_color_override("font_color", COLOR_TITULO)
	else:
		texto.text = linea
		texto.add_theme_font_size_override("font_size", TAMANO_TEXTO)
	return texto


func _acomodar() -> void:
	var vista := get_viewport_rect().size
	_lista.size = Vector2(vista.x, 0)
	_lista.position.x = 0.0
	_boton.reset_size()
	_boton.position = vista - _boton.size - Vector2(MARGEN_BOTON, MARGEN_BOTON)
