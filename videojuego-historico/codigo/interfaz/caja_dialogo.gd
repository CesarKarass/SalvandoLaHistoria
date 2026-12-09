class_name DialogueBox
extends CanvasLayer
## Bocadillo de diálogo construido con el asset del equipo
## `arte/interfaz/dialogo/caja_dialogo.png` (512x139): el PNG dibuja el marco
## del retrato (izquierda) y el panel de texto (derecha); encima se colocan el
## retrato, el nombre, el texto con máquina de escribir y las alternativas.
##
## La opción de salida «Adiós, nos vemos» es una alternativa más al final de
## la lista cuando la línea tiene opciones. Se mantiene la API de siempre
## (show_line / show_choices / hide_choices / open / close y line_typed).

signal line_typed

const RUTA_CAJA := "res://arte/interfaz/dialogo/caja_dialogo.png"

## Tamaño natural del asset.
const ANCHO_ASSET := 512.0
const ALTO_ASSET := 139.0

## Zonas medidas sobre el PNG de 512x139 (píxeles del asset).
const MARCO_RETRATO := Rect2(33, 27, 85, 86)
const ZONA_NOMBRE := Rect2(136, 19, 348, 17)
const ZONA_TEXTO := Rect2(136, 37, 348, 70)
const ZONA_INDICADOR := Rect2(472, 108, 14, 14)

## Colores sobre el panel crema del asset (texto oscuro, alto contraste).
const COL_TEXT := Color(0.08, 0.05, 0.03)
const COL_NOMBRE := Color(0.08, 0.05, 0.03)
const COL_SELECTED := Color(0.45, 0.05, 0.02)
const COL_USED := Color(0.45, 0.45, 0.45)
const COL_INDICADOR := Color(0.35, 0.22, 0.06)

## Texto de la opción que sale del cuadro de diálogo.
const TEXTO_SALIR := "Adiós, nos vemos"

## Ocupación de la pantalla (la caja casi toca los bordes laterales).
const ANCHO_PANTALLA := 0.94
const ALTO_PANTALLA := 0.46
const MARGEN_ABAJO := 0.045

## Máximo de alternativas mostradas (coincide con quick_1..quick_4).
const MAX_CHOICES := 4

var _typing: bool = false
var _full_text: String = ""
var _visible_chars: int = 0
var _progreso_tecleo: float = 0.0
var _type_speed: float = 55.0

var _bg: Panel
var _textura: TextureRect
var _portrait_frame: Panel
var _portrait: TextureRect
var _name_label: Label
var _text_label: RichTextLabel
var _indicador: Label
var _choices_box: VBoxContainer
var _choice_labels: Array[Label] = []
var _choice_texts: Array[String] = []
var _choice_used: Array[bool] = []
var _selected_choice: int = 0
var _catcher: Control
var _e: float = 1.0
var _salir_index: int = -1


func _ready() -> void:
	layer = 20
	_build_ui()
	visible = false
	get_viewport().size_changed.connect(_ajustar_layout)
	_ajustar_layout()


func _process(delta: float) -> void:
	if _typing:
		# Se acumula en flotante: sumar int(velocidad*delta) daba 0 por frame y
		# el texto nunca aparecía en pantallas de 60 fps.
		_progreso_tecleo += _type_speed * delta
		_visible_chars = mini(_full_text.length(), int(_progreso_tecleo))
		_text_label.visible_characters = _visible_chars
		if _visible_chars >= _full_text.length():
			_terminar_tecleo(true)


func _terminar_tecleo(avisar: bool) -> void:
	_typing = false
	_visible_chars = _full_text.length()
	_progreso_tecleo = float(_full_text.length())
	_text_label.visible_characters = _visible_chars
	_actualizar_indicador()
	if avisar:
		line_typed.emit()


func _actualizar_indicador() -> void:
	if _indicador == null:
		return
	_indicador.visible = (
		not _typing
		and not _full_text.is_empty()
		and not _choices_box.visible
	)


func show_line(speaker: String, portrait: Texture2D, text: String) -> void:
	_name_label.text = speaker
	_portrait.texture = portrait
	_portrait.visible = portrait != null
	_portrait_frame.visible = portrait != null
	hide_choices()
	_text_label.text = text
	_text_label.visible = true
	_text_label.visible_characters = 0
	_full_text = text
	_visible_chars = 0
	_progreso_tecleo = 0.0
	_typing = true
	_actualizar_indicador()


func is_typing() -> bool:
	return _typing


func complete_line() -> void:
	_terminar_tecleo(false)


## Muestra las alternativas dentro del bocadillo, con «Adiós, nos vemos» al final.
func show_choices(texts: Array[String], selected: int, used: Array[bool] = []) -> void:
	_choice_texts = texts.duplicate()
	_choice_used.resize(texts.size())
	_choice_used.fill(false)
	for i: int in mini(texts.size(), used.size()):
		_choice_used[i] = used[i]
	_salir_index = texts.size()
	for i: int in _choice_labels.size():
		_choice_labels[i].visible = i <= _salir_index
	_text_label.visible = false
	_choices_box.visible = true
	_catcher.visible = false
	_actualizar_indicador()
	set_selected_choice(clampi(selected, 0, maxi(texts.size() - 1, 0)))


func set_selected_choice(index: int) -> void:
	_selected_choice = index
	for i: int in _choice_labels.size():
		if not _choice_labels[i].visible:
			continue
		if i == _salir_index:
			_choice_labels[i].text = TEXTO_SALIR
			_choice_labels[i].add_theme_color_override("font_color", COL_NOMBRE)
			continue
		_choice_labels[i].text = _choice_texts[i]
		var color := COL_TEXT
		if i < _choice_used.size() and _choice_used[i]:
			color = COL_USED
		elif i == _selected_choice:
			color = COL_SELECTED
		_choice_labels[i].add_theme_color_override("font_color", color)


func hide_choices() -> void:
	_choices_box.visible = false
	_salir_index = -1
	_catcher.visible = true
	_text_label.visible = true
	_actualizar_indicador()


func open() -> void:
	visible = true
	_ajustar_layout()


func close() -> void:
	hide_choices()
	if _indicador != null:
		_indicador.visible = false
	visible = false


func _build_ui() -> void:
	# Plato transparente del tamaño de la caja: el PNG dibuja el marco.
	_bg = Panel.new()
	_bg.add_theme_stylebox_override("panel", _transparente())
	_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_bg)

	_textura = TextureRect.new()
	_textura.texture = load(RUTA_CAJA)
	_textura.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_textura.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_textura.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_bg.add_child(_textura)

	_portrait_frame = Panel.new()
	_portrait_frame.add_theme_stylebox_override("panel", _transparente())
	_portrait_frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_bg.add_child(_portrait_frame)

	_portrait = TextureRect.new()
	_portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_portrait.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_portrait.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_portrait_frame.add_child(_portrait)

	_name_label = Label.new()
	_name_label.add_theme_color_override("font_color", COL_NOMBRE)
	_name_label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	_bg.add_child(_name_label)

	_text_label = RichTextLabel.new()
	_text_label.bbcode_enabled = false
	_text_label.scroll_active = false
	_text_label.fit_content = false
	_text_label.add_theme_color_override("default_color", COL_TEXT)
	_text_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_bg.add_child(_text_label)

	_indicador = Label.new()
	_indicador.text = "▼"
	_indicador.add_theme_color_override("font_color", COL_INDICADOR)
	_indicador.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_indicador.visible = false
	_bg.add_child(_indicador)

	_choices_box = VBoxContainer.new()
	_choices_box.add_theme_constant_override("separation", 2)
	_choices_box.visible = false
	_bg.add_child(_choices_box)

	for i: int in MAX_CHOICES + 1:
		var choice_label := Label.new()
		choice_label.add_theme_color_override("font_color", COL_TEXT)
		choice_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		choice_label.mouse_filter = Control.MOUSE_FILTER_STOP
		choice_label.gui_input.connect(_on_choice_gui_input.bind(i))
		choice_label.visible = false
		_choices_box.add_child(choice_label)
		_choice_labels.append(choice_label)

	_catcher = Control.new()
	_catcher.set_anchors_preset(Control.PRESET_FULL_RECT)
	_catcher.mouse_filter = Control.MOUSE_FILTER_STOP
	_catcher.gui_input.connect(_on_catcher_input)
	add_child(_catcher)


func _ajustar_layout() -> void:
	var vp := get_viewport().get_visible_rect().size
	if vp.x < 1.0 or vp.y < 1.0:
		return

	var ancho := vp.x * ANCHO_PANTALLA
	var alto := ancho * ALTO_ASSET / ANCHO_ASSET
	var alto_max := vp.y * ALTO_PANTALLA
	if alto > alto_max:
		alto = alto_max
		ancho = alto * ANCHO_ASSET / ALTO_ASSET

	var pos := Vector2(
		roundf((vp.x - ancho) * 0.5),
		roundf(vp.y - alto - vp.y * MARGEN_ABAJO)
	)
	_bg.position = pos
	_bg.size = Vector2(ancho, alto)
	_textura.position = Vector2.ZERO
	_textura.size = Vector2(ancho, alto)

	var e := ancho / ANCHO_ASSET
	_e = e

	_recolocar(_portrait_frame, MARCO_RETRATO, e)
	_portrait.position = Vector2.ZERO
	_portrait.size = _portrait_frame.size

	_recolocar(_name_label, ZONA_NOMBRE, e)
	_recolocar(_text_label, ZONA_TEXTO, e)
	_recolocar(_choices_box, ZONA_TEXTO, e)
	_recolocar(_indicador, ZONA_INDICADOR, e)

	var f_nombre := maxi(12, roundf(e * 15.0))
	var f_texto := maxi(11, roundf(e * 11.0))
	var f_opcion := maxi(10, roundf(e * 11.0))
	var f_indicador := maxi(10, roundf(e * 12.0))
	var alto_opcion := maxf(f_opcion * 1.7, vp.y * 0.055)

	_name_label.add_theme_font_size_override("font_size", f_nombre)
	_text_label.add_theme_font_size_override("normal_font_size", f_texto)
	_text_label.add_theme_constant_override("line_spacing", 0)
	_indicador.add_theme_font_size_override("font_size", f_indicador)

	for choice_label in _choice_labels:
		choice_label.add_theme_font_size_override("font_size", f_opcion)
		choice_label.custom_minimum_size = Vector2(0.0, alto_opcion)


func _on_catcher_input(event: InputEvent) -> void:
	if not visible:
		return
	var pressed := false
	if event is InputEventMouseButton:
		pressed = event.pressed and event.button_index == MOUSE_BUTTON_LEFT
	elif event is InputEventScreenTouch:
		pressed = event.pressed
	if pressed:
		DialogueManager.advance()


func _on_choice_gui_input(event: InputEvent, index: int) -> void:
	var pressed := false
	if event is InputEventMouseButton:
		pressed = event.pressed and event.button_index == MOUSE_BUTTON_LEFT
	elif event is InputEventScreenTouch:
		pressed = event.pressed
	if not pressed:
		return
	if index < _choice_texts.size():
		DialogueManager.choose(index)
	elif index == _salir_index:
		DialogueManager.close_now()


func _recolocar(c: Control, r: Rect2, e: float) -> void:
	c.position = r.position * e
	c.size = r.size * e


func _transparente() -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.0, 0.0, 0.0, 0.0)
	sb.set_border_width_all(0)
	return sb
