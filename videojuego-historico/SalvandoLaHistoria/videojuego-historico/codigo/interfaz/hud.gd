class_name HUD
extends CanvasLayer
## HUD del evento: cuenta atrás y mensaje de resultado.
## Estilo: marco oscuro #18120C con borde dorado #D4A024 (paleta del GDD).
##
## No hay hotbar ni iconos flotantes: los objetos recogidos viven únicamente
## en el inventario (tecla I / botón Inv), nunca como iconos fijos en pantalla.

const DARK := Color("#18120C")
const GOLD := Color("#D4A024")
const GOLD_LIGHT := Color("#F2CE44")

var _timer_panel: PanelContainer
var _time_label: Label
var _result_label: Label

func _ready() -> void:
	_build_ui()
	_result_label.visible = false
	# El temporizador solo aparece si el evento lo pide (EventBase.use_timer).
	_timer_panel.visible = false

func set_time(remaining: float) -> void:
	if not _timer_panel.visible:
		return
	var secs := ceili(maxf(remaining, 0.0))
	_time_label.text = "Tiempo: " + str(secs) + "s"
	_time_label.add_theme_color_override("font_color",
			Color("#F1731E") if secs <= 10 else GOLD_LIGHT)

## Muestra/oculta el contador (eventos sin temporizador, use_timer = false).
func set_timer_visible(visible: bool) -> void:
	_timer_panel.visible = visible

func show_result(text: String) -> void:
	_result_label.text = text
	_result_label.visible = true

## Oculta el mensaje de resultado actual.
func hide_result() -> void:
	_result_label.visible = false

## Mensaje temporal (pistas, puertas, NPC): se oculta solo a los `seconds`.
func show_message(text: String, seconds: float = 3.0) -> void:
	show_result(text)
	var timer := get_tree().create_timer(seconds)
	timer.timeout.connect(_on_message_timeout.bind(text))

func _on_message_timeout(text: String) -> void:
	# Solo lo oculta si nadie ha escrito otro mensaje encima.
	if _result_label.text == text:
		_result_label.visible = false

# -------------------------------------------------------------------- build

func _build_ui() -> void:
	_timer_panel = PanelContainer.new()
	_timer_panel.name = "PanelTiempo"
	_timer_panel.position = Vector2(16, 12)
	var timer_sb := StyleBoxFlat.new()
	timer_sb.bg_color = Color(DARK, 0.94)
	timer_sb.border_color = GOLD
	timer_sb.set_border_width_all(2)
	timer_sb.set_corner_radius_all(4)
	timer_sb.content_margin_left = 14.0
	timer_sb.content_margin_right = 14.0
	timer_sb.content_margin_top = 6.0
	timer_sb.content_margin_bottom = 6.0
	_timer_panel.add_theme_stylebox_override("panel", timer_sb)
	add_child(_timer_panel)

	_time_label = UISkin.label("Tiempo: 0s", "HudLabel")
	_time_label.add_theme_font_size_override("font_size", 20)
	_timer_panel.add_child(_time_label)

	_result_label = UISkin.label("", "TitleLabel")
	_result_label.anchor_left = 0.0
	_result_label.anchor_right = 1.0
	_result_label.anchor_top = 0.32
	_result_label.anchor_bottom = 0.32
	_result_label.offset_top = -28.0
	_result_label.offset_bottom = 28.0
	_result_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(_result_label)
