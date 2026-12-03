class_name NacozariHUD
extends Control
## HUD lateral: progreso por la ruta, franja urbana, presión y controles táctiles.

signal start_requested
signal retry_requested
signal return_requested
signal pause_requested

const DARK: Color = Color("#18120C")
const GOLD: Color = Color("#D4A024")
const CREAM: Color = Color("#F0E0BA")
const RED: Color = Color("#B94436")

var _progress: float = 0.0
var _pressure: float = 28.0
var _active_valve: String = "POSTERIOR"
var _message: String = ""
var _result_state: int = -1
var _result_title: String = ""
var _result_body: String = ""
var _start_button: Button
var _retry_button: Button
var _return_button: Button
var _pause_button: Button
var _touch_buttons: Array[Button] = []
var _touch_actions: Array[StringName] = []

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_PASS
	_build_buttons()
	queue_redraw()

func _unhandled_input(event: InputEvent) -> void:
	if _start_button.visible and event.is_action_pressed("confirm"):
		_on_start_pressed()
		get_viewport().set_input_as_handled()

func _exit_tree() -> void:
	for action: StringName in _touch_actions:
		Input.action_release(action)

func update_state(progress: float, pressure: float, valve_name: String) -> void:
	_progress = clampf(progress, 0.0, 100.0)
	_pressure = clampf(pressure, 0.0, 100.0)
	_active_valve = valve_name
	queue_redraw()

func show_message(message: String, seconds: float = 2.5) -> void:
	_message = message
	queue_redraw()
	get_tree().create_timer(seconds).timeout.connect(_hide_message.bind(message))

func show_result(victory: bool, title: String, body: String) -> void:
	_result_state = 1 if victory else 0
	_result_title = title
	_result_body = body
	_start_button.visible = false
	_retry_button.visible = true
	_return_button.visible = true
	for button: Button in _touch_buttons:
		button.visible = false
	if _pause_button != null:
		_pause_button.visible = false
	queue_redraw()

func hide_intro() -> void:
	_start_button.visible = false
	for button: Button in _touch_buttons:
		button.visible = true
	if _pause_button != null:
		_pause_button.visible = true
	queue_redraw()

func _hide_message(previous_message: String) -> void:
	if _message == previous_message:
		_message = ""
		queue_redraw()

func _build_buttons() -> void:
	_start_button = _make_button("INICIAR RECORRIDO", Vector2(385.0, 366.0), Vector2(190.0, 48.0))
	_start_button.pressed.connect(_on_start_pressed)
	add_child(_start_button)
	_retry_button = _make_button("REINTENTAR", Vector2(330.0, 360.0), Vector2(145.0, 46.0))
	_retry_button.pressed.connect(func() -> void: retry_requested.emit())
	_retry_button.visible = false
	add_child(_retry_button)
	_return_button = _make_button("VOLVER AL MAPA", Vector2(485.0, 360.0), Vector2(165.0, 46.0))
	_return_button.pressed.connect(func() -> void: return_requested.emit())
	_return_button.visible = false
	add_child(_return_button)

	if DisplayServer.is_touchscreen_available() or OS.has_feature("mobile"):
		_add_touch_button("◀", Vector2(28.0, 430.0), Vector2(72.0, 72.0), &"move_left")
		_add_touch_button("▶", Vector2(108.0, 430.0), Vector2(72.0, 72.0), &"move_right")
		_add_touch_button("SALTO", Vector2(650.0, 430.0), Vector2(82.0, 72.0), &"confirm")
		_add_touch_button("VÁLVULA", Vector2(740.0, 430.0), Vector2(94.0, 72.0), &"interact")
		_add_touch_button("OBSTÁCULO", Vector2(842.0, 430.0), Vector2(106.0, 72.0), &"inventory")
		_pause_button = _make_button("II PAUSA", Vector2(840.0, 118.0), Vector2(106.0, 36.0))
		_pause_button.add_theme_font_size_override("font_size", 12)
		_pause_button.pressed.connect(func() -> void: pause_requested.emit())
		_pause_button.visible = false
		add_child(_pause_button)

func _make_button(text_value: String, button_position: Vector2, button_size: Vector2) -> Button:
	var button := Button.new()
	button.text = text_value
	button.position = button_position
	button.size = button_size
	button.add_theme_font_size_override("font_size", 15)
	button.add_theme_color_override("font_color", CREAM)
	button.add_theme_color_override("font_hover_color", Color.WHITE)
	button.add_theme_stylebox_override("normal", _button_style(Color("#3A2B20"), GOLD))
	button.add_theme_stylebox_override("hover", _button_style(Color("#59402A"), Color("#F0C64D")))
	button.add_theme_stylebox_override("pressed", _button_style(Color("#201812"), GOLD))
	return button

func _button_style(background_color: Color, border_color: Color) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = background_color
	style.border_color = border_color
	style.set_border_width_all(2)
	style.set_corner_radius_all(4)
	style.content_margin_left = 8.0
	style.content_margin_right = 8.0
	style.content_margin_top = 5.0
	style.content_margin_bottom = 5.0
	return style

func _add_touch_button(label_text: String, button_position: Vector2, button_size: Vector2,
		action: StringName) -> void:
	var button := _make_button(label_text, button_position, button_size)
	button.add_theme_font_size_override("font_size", 12)
	button.button_down.connect(_press_action.bind(action))
	button.button_up.connect(_release_action.bind(action))
	button.tree_exiting.connect(_release_action.bind(action))
	add_child(button)
	_touch_buttons.append(button)
	_touch_actions.append(action)
	button.visible = false

func _press_action(action: StringName) -> void:
	Input.action_press(action)

func _release_action(action: StringName) -> void:
	Input.action_release(action)

func _on_start_pressed() -> void:
	_start_button.visible = false
	for button: Button in _touch_buttons:
		button.visible = true
	start_requested.emit()
	queue_redraw()

func _draw() -> void:
	var font: Font = get_theme_default_font()
	# Panel superior y ruta del tren.
	draw_rect(Rect2(14.0, 12.0, 650.0, 96.0), Color(DARK.r, DARK.g, DARK.b, 0.94))
	draw_rect(Rect2(14.0, 12.0, 650.0, 96.0), GOLD, false, 2.0)
	draw_string(font, Vector2(28.0, 34.0), "NACOZARI  ·  7 DE NOVIEMBRE DE 1907", HORIZONTAL_ALIGNMENT_LEFT, -1, 16, CREAM)
	var bar: Rect2 = Rect2(28.0, 48.0, 616.0, 18.0)
	draw_rect(bar, Color("#4D3C2D"))
	var urban_start: float = bar.position.x + bar.size.x * 0.34
	var urban_width: float = bar.size.x * 0.40
	draw_rect(Rect2(urban_start, bar.position.y, urban_width, bar.size.y), Color(RED.r, RED.g, RED.b, 0.88))
	draw_rect(Rect2(bar.position.x, bar.position.y, bar.size.x * (_progress / 100.0), bar.size.y), Color("#E6B84B"))
	draw_rect(bar, Color("#E5D2A4"), false, 2.0)
	draw_string(font, Vector2(28.0, 86.0), "PATIO", HORIZONTAL_ALIGNMENT_LEFT, -1, 11, CREAM)
	draw_string(font, Vector2(urban_start + 24.0, 86.0), "ZONA URBANA", HORIZONTAL_ALIGNMENT_LEFT, -1, 11, Color("#FFD8C4"))
	draw_string(font, Vector2(571.0, 86.0), "EL SEIS", HORIZONTAL_ALIGNMENT_LEFT, -1, 11, CREAM)
	draw_string(font, Vector2(592.0, 101.0), "%03d%%" % int(_progress), HORIZONTAL_ALIGNMENT_RIGHT, -1, 12, GOLD)
	# Presión de caldera.
	draw_rect(Rect2(690.0, 12.0, 256.0, 96.0), Color(DARK.r, DARK.g, DARK.b, 0.94))
	draw_rect(Rect2(690.0, 12.0, 256.0, 96.0), GOLD, false, 2.0)
	draw_string(font, Vector2(706.0, 34.0), "PRESIÓN DE CALDERA", HORIZONTAL_ALIGNMENT_LEFT, -1, 15, CREAM)
	var pressure_color: Color = Color("#79A98C")
	if _pressure >= 70.0:
		pressure_color = Color("#D94E38")
	elif _pressure >= 42.0:
		pressure_color = Color("#E58C3B")
	draw_rect(Rect2(706.0, 48.0, 222.0, 19.0), Color("#49352A"))
	draw_rect(Rect2(706.0, 48.0, 222.0 * (_pressure / 100.0), 19.0), pressure_color)
	draw_rect(Rect2(706.0, 48.0, 222.0, 19.0), Color("#E5D2A4"), false, 2.0)
	draw_string(font, Vector2(706.0, 91.0), "VÁLVULA ACTIVA: " + _active_valve, HORIZONTAL_ALIGNMENT_LEFT, -1, 12, GOLD)
	draw_string(font, Vector2(928.0, 91.0), "%03d" % int(_pressure) + "/100", HORIZONTAL_ALIGNMENT_RIGHT, -1, 13, CREAM)
	# Mensajes temporales; no se dibuja una franja fija abajo para no
	# tapar al corredor ni los obstáculos de la vía inferior.
	if not _message.is_empty() and _result_state == -1:
		draw_rect(Rect2(250.0, 122.0, 460.0, 34.0), Color(DARK.r, DARK.g, DARK.b, 0.9))
		draw_rect(Rect2(250.0, 122.0, 460.0, 34.0), GOLD, false, 1.0)
		draw_string(font, Vector2(265.0, 144.0), _message, HORIZONTAL_ALIGNMENT_LEFT, 425.0, 14, CREAM)
	# Portada con contexto histórico y objetivo.
	if _start_button.visible:
		draw_rect(Rect2(0.0, 0.0, 960.0, 540.0), Color(0.05, 0.035, 0.025, 0.77))
		draw_rect(Rect2(190.0, 150.0, 580.0, 285.0), Color("#211810"))
		draw_rect(Rect2(190.0, 150.0, 580.0, 285.0), GOLD, false, 3.0)
		draw_string(font, Vector2(480.0, 195.0), "LA LOCOMOTORA EN LLAMAS", HORIZONTAL_ALIGNMENT_CENTER, -1, 27, GOLD)
		draw_string(font, Vector2(480.0, 230.0), "Nacozari, Sonora · 1907", HORIZONTAL_ALIGNMENT_CENTER, -1, 18, CREAM)
		draw_string(font, Vector2(235.0, 275.0), "El vagón de dinamita está ardiendo. La caldera acumula presión.", HORIZONTAL_ALIGNMENT_LEFT, 490.0, 15, CREAM)
		draw_string(font, Vector2(235.0, 302.0), "Corre junto al tren, salta los obstáculos y dispara a las válvulas", HORIZONTAL_ALIGNMENT_LEFT, 490.0, 15, CREAM)
		draw_string(font, Vector2(235.0, 326.0), "calientes para liberar vapor. ¡Alcanza El Seis antes de que reviente!", HORIZONTAL_ALIGNMENT_LEFT, 490.0, 15, CREAM)
		draw_string(font, Vector2(235.0, 352.0), "A/D mover · ESPACIO saltar · E válvula · I obstáculo", HORIZONTAL_ALIGNMENT_LEFT, 490.0, 13, GOLD)
	# Pantalla de victoria o derrota.
	if _result_state != -1:
		draw_rect(Rect2(0.0, 0.0, 960.0, 540.0), Color(0.04, 0.025, 0.018, 0.82))
		draw_rect(Rect2(180.0, 150.0, 600.0, 275.0), Color("#211810"))
		draw_rect(Rect2(180.0, 150.0, 600.0, 275.0), GOLD if _result_state == 1 else RED, false, 3.0)
		var title_color: Color = GOLD if _result_state == 1 else Color("#F07A5B")
		draw_string(font, Vector2(480.0, 205.0), _result_title, HORIZONTAL_ALIGNMENT_CENTER, -1, 25, title_color)
		var body_lines: PackedStringArray = _result_body.split("\n")
		for line_index: int in range(mini(body_lines.size(), 3)):
			draw_string(font, Vector2(230.0, 258.0 + float(line_index) * 23.0),
					body_lines[line_index], HORIZONTAL_ALIGNMENT_CENTER, 500.0, 16, CREAM)
		if _result_state == 1:
			draw_string(font, Vector2(480.0, 320.0), "El pueblo queda a salvo. La historia continúa.", HORIZONTAL_ALIGNMENT_CENTER, -1, 14, GOLD)
		else:
			draw_string(font, Vector2(480.0, 320.0), "Reintenta: libera vapor en cada válvula activa.", HORIZONTAL_ALIGNMENT_CENTER, -1, 14, Color("#F3B39C"))
