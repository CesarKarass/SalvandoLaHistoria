class_name DialogueBox
extends CanvasLayer
## Bocadillo de diálogo construido con el asset
## `assets/Accest_Dialago_Prueba1/png/caja_dialogo_512x139.png`.
##
## El asset ya dibuja el marco del retrato (izquierda) y el panel de texto
## (derecha); aquí solo se colocan encima el retrato, el nombre, el texto con
## máquina de escribir y las alternativas. La opción de salida
## "Adiós, nos vemos" NO es un botón: es una alternativa más que aparece
## SOLO al final de la lista cuando la línea tiene opciones (como en Sally
## Face), así que en las líneas normales no hay ningún botón de salida.
## Todo se dimensiona a partir del ancho de la caja con la proporción
## 512x139 del asset, así que la caja se adapta a cualquier pantalla sin
## deformarse (móvil incluido).
##
## Sin flechas, sin números ni ayuda de teclado: las alternativas se muestran
## solo con su texto (la marcada en rojo y las ya usadas en gris), y
## "Adiós, nos vemos" aparece como una alternativa más al final de la lista
## para salir del cuadro cuando queramos. Tocar cualquier parte de la caja
## avanza la línea. Mantiene la API de siempre (show_line / show_choices /
## hide_choices / open / close y la señal line_typed), así que
## DialogueManager no cambia.

signal line_typed

const RUTA_CAJA := "res://assets/Accest_Dialago_Prueba1/png/caja_dialogo_512x139.png"

## Tamaño natural del asset.
const ANCHO_ASSET := 512.0
const ALTO_ASSET := 139.0

## Regiones medidas sobre el PNG de 512x139 (píxeles del asset):
## marco del retrato (interior), zona del nombre y zona del texto.
const MARCO_RETRATO := Rect2(33, 27, 85, 86)
const ZONA_NOMBRE := Rect2(136, 19, 348, 17)
const ZONA_TEXTO := Rect2(136, 37, 348, 70)

## Colores sobre el panel crema del asset. El texto y el nombre van en negro
## puro (#000000) para máximo contraste y legibilidad en PC y móvil.
const COL_TEXT := Color(0, 0, 0)                 # texto negro
const COL_NOMBRE := Color(0, 0, 0)               # nombre negro
const COL_SELECTED := Color(0.45, 0.05, 0.02)    # alternativa marcada (rojo oscuro)
const COL_USED := Color(0.45, 0.45, 0.45)        # alternativa ya usada (gris)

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
## Velocidad del efecto máquina de escribir (caracteres por segundo).
var _type_speed: float = 60.0

var _bg: Panel
var _textura: TextureRect
var _portrait_frame: Panel
var _portrait: TextureRect
var _name_label: Label
var _text_label: RichTextLabel
var _choices_box: VBoxContainer
var _choice_labels: Array[Label] = []
var _choice_texts: Array[String] = []
var _choice_used: Array[bool] = []
var _selected_choice: int = 0
## Captador de toques a pantalla completa (avanzar diálogo); se oculta mientras
## se elige una alternativa para no tapar los clics/touches sobre las opciones.
var _catcher: Control
## Escala actual del asset (1 px de asset = _e px de pantalla).
var _e := 1.0
## Índice (dentro de `_choice_labels`) de la opción de salida cuando se
## muestra una lista: es el último elemento visible, tras las alternativas
## reales. -1 si no hay lista visible.
var _salir_index := -1


func _ready() -> void:
	layer = 20
	_build_ui()
	visible = false
	get_viewport().size_changed.connect(_ajustar_layout)
	_ajustar_layout()


func _process(delta: float) -> void:
	if _typing:
		_visible_chars = mini(_full_text.length(), _visible_chars + int(_type_speed * delta))
		_text_label.visible_characters = _visible_chars
		if _visible_chars >= _full_text.length():
			_typing = false
			line_typed.emit()


func show_line(speaker: String, portrait: Texture2D, text: String) -> void:
	_name_label.text = speaker
	_portrait.texture = portrait
	_portrait.visible = portrait != null
	_portrait_frame.visible = portrait != null
	_full_text = text
	# --- Mostrar el texto de inmediato, sin frames en blanco al cambiar de línea.
	# Fijamos visible_characters a la longitud total así el texto es visible
	# desde el primer milisegundo, pero mantenemos _typing = true para que el
	# DialogueManager (que pone state = TYPING después de llamar a show_line())
	# pueda emitir line_typed en el próximo _process y avanzar al estado WAITING/CHOOSING.
	_text_label.text = text
	_text_label.visible = true
	_text_label.visible_characters = _full_text.length()
	_visible_chars = _full_text.length()
	_typing = true  # Permite que _process ejecute el typing y emita line_typed
	# Una línea normal nunca arrastra las alternativas de la anterior.
	hide_choices()


func is_typing() -> bool:
	return _typing


func complete_line() -> void:
	_visible_chars = _full_text.length()
	_text_label.visible_characters = _visible_chars
	_typing = false


## Muestra las alternativas DENTRO del bocadillo (misma forma siempre):
## se oculta el texto anterior y solo se ven las opciones de respuesta (más
## "Adiós, nos vemos" como última opción para salir), con la opción
## `selected` en rojo y las ya usadas en gris. Sin flechas, sin números ni
## ayuda de teclado: solo el texto de cada alternativa.
func show_choices(texts: Array[String], selected: int, used: Array[bool] = []) -> void:
	_choice_texts = texts.duplicate()
	_choice_used.resize(texts.size())
	_choice_used.fill(false)
	for i: int in mini(texts.size(), used.size()):
		_choice_used[i] = used[i]
	# Se ven las alternativas reales + la opción de salida al final.
	_salir_index = texts.size()
	for i: int in _choice_labels.size():
		_choice_labels[i].visible = i <= _salir_index
	# Solo se ven las alternativas: el texto de la línea anterior se oculta
	# (el bocadillo no cambia de forma ni de tamaño).
	_text_label.visible = false
	_choices_box.visible = true
	_catcher.visible = false
	set_selected_choice(clampi(selected, 0, maxi(texts.size() - 1, 0)))


## Cambia la alternativa marcada (gris = ya usada, rojo = marcada).
func set_selected_choice(index: int) -> void:
	_selected_choice = index
	for i: int in _choice_labels.size():
		if not _choice_labels[i].visible:
			continue
		if i == _salir_index:
			# Opción de salida: como una alternativa más (sin enumeración),
			# siempre en su color para no confundirla con la marcada.
			_choice_labels[i].text = TEXTO_SALIR
			_choice_labels[i].add_theme_color_override("font_color", COL_TEXT)
			continue
		# Sin enumeración: solo el texto de la alternativa; la marcada se
		# distingue por el color (rojo) y las ya usadas en gris.
		_choice_labels[i].text = _choice_texts[i]
		var color := COL_TEXT
		if i < _choice_used.size() and _choice_used[i]:
			color = COL_USED       # opción ya usada → gris
		elif i == _selected_choice:
			color = COL_SELECTED   # opción marcada → rojo
		_choice_labels[i].add_theme_color_override("font_color", color)


func hide_choices() -> void:
	_choices_box.visible = false
	_salir_index = -1
	_catcher.visible = true
	_text_label.visible = true


func open() -> void:
	visible = true
	# Recalcular al abrir por si el viewport cambió (móvil, rotación, resize).
	_ajustar_layout()


func close() -> void:
	hide_choices()
	visible = false


func _build_ui() -> void:
	# --- Plato: panel transparente con el tamaño exacto de la caja.
	_bg = Panel.new()
	_bg.add_theme_stylebox_override("panel", _transparente())
	_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_bg)

	# --- El asset de la caja, dibujado a escala sin deformarse.
	_textura = TextureRect.new()
	_textura.texture = load(RUTA_CAJA)
	_textura.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_textura.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_textura.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_bg.add_child(_textura)

	# --- Retrato dentro del marco que ya trae el asset.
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

	# --- Nombre del hablante.
	_name_label = Label.new()
	_name_label.add_theme_color_override("font_color", COL_NOMBRE)
	_name_label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	_bg.add_child(_name_label)

	# --- Texto de la línea (máquina de escribir).
	_text_label = RichTextLabel.new()
	_text_label.bbcode_enabled = false
	_text_label.scroll_active = false
	_text_label.fit_content = false
	_text_label.add_theme_color_override("default_color", COL_TEXT)
	_text_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_bg.add_child(_text_label)

	# --- Alternativas: misma zona que el texto (el bocadillo no cambia).
	# MAX_CHOICES reales + 1 para la opción de salida "Adiós, nos vemos"
	# que se muestra como una alternativa más al final de la lista.
	_choices_box = VBoxContainer.new()
	_choices_box.add_theme_constant_override("separation", 2)
	_choices_box.visible = false
	_bg.add_child(_choices_box)

	for i: int in MAX_CHOICES + 1:
		var choice_label := Label.new()
		choice_label.add_theme_color_override("font_color", COL_TEXT)
		choice_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		# Toca/tap sobre la opción entera (objetivo grande para el dedo).
		choice_label.mouse_filter = Control.MOUSE_FILTER_STOP
		choice_label.gui_input.connect(_on_choice_gui_input.bind(i))
		choice_label.visible = false
		_choices_box.add_child(choice_label)
		_choice_labels.append(choice_label)

	# Captador de toques (encima): tocar en cualquier parte avanza el diálogo.
	_catcher = Control.new()
	_catcher.set_anchors_preset(Control.PRESET_FULL_RECT)
	_catcher.mouse_filter = Control.MOUSE_FILTER_STOP
	_catcher.gui_input.connect(_on_catcher_input)
	add_child(_catcher)


## Coloca la caja en pantalla y reescala todos sus elementos al tamaño real.
## Se ejecuta al abrir y cada vez que cambia el tamaño de la ventana.
func _ajustar_layout() -> void:
	var vp := get_viewport().get_visible_rect().size
	if vp.x < 1.0 or vp.y < 1.0:
		return

	# Proporción fija del asset: primero por ancho, recortado por alto.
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

	# Escala del asset -> pantalla (uniforme en los dos ejes).
	var e := ancho / ANCHO_ASSET
	_e = e

	_recolocar(_portrait_frame, MARCO_RETRATO, e)
	_portrait.position = Vector2.ZERO
	_portrait.size = _portrait_frame.size

	_recolocar(_name_label, ZONA_NOMBRE, e)
	_recolocar(_text_label, ZONA_TEXTO, e)
	_recolocar(_choices_box, ZONA_TEXTO, e)

	# Tipografía proporcional a la caja: legible en PC y en móvil.
	var f_nombre := maxi(12, roundf(e * 15.0))
	# El texto va algo más compacto para que un párrafo largo (4 líneas) no
	# quede pegado a la opción de salida de abajo.
	var f_texto := maxi(11, roundf(e * 11.0))
	var f_opcion := maxi(10, roundf(e * 11.0))
	# Cada opción (alternativas y "Adiós, nos vemos") es una fila holgada:
	# sirve de objetivo de toque.
	var alto_opcion := maxf(f_opcion * 1.7, vp.y * 0.055)

	_name_label.add_theme_font_size_override("font_size", f_nombre)
	_text_label.add_theme_font_size_override("normal_font_size", f_texto)
	# Interlineado compacto: un párrafo largo debe caber en la zona de texto.
	_text_label.add_theme_constant_override("line_spacing", 0)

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


## Clic/tap directo sobre una alternativa: la elige al instante (en escritorio
## y en móvil, sin necesidad de flechas ni teclado). Si se toca la opción de
## salida "Adiós, nos vemos" (la que va al final de la lista), se cierra el
## diálogo en vez de elegir una rama.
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
	## Fondo totalmente transparente: el asset (PNG 512x139) dibuja su propio
	## marco y panel interno. No se añade ningún tintado ni borde que tapen
	## el texto; los colores de COL_TEXT/COL_NOMBRE tienen alto contraste
	## sobre el fondo crema nativo del activo.
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.0, 0.0, 0.0, 0.0)
	sb.set_border_width_all(0)
	return sb
