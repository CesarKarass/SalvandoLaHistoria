class_name HUD
extends CanvasLayer
## HUD del evento: cuenta atrás y mensaje de resultado (estilado por UISkin).

var _time_label: Label
var _result_label: Label

func _ready() -> void:
	_build_ui()
	_result_label.visible = false

func set_time(remaining: float) -> void:
	if not _time_label.visible:
		return
	_time_label.text = "Tiempo: " + str(ceili(maxf(remaining, 0.0))) + "s"

## Muestra/oculta el contador (eventos sin temporizador, use_timer = false).
func set_timer_visible(visible: bool) -> void:
	_time_label.visible = visible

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

func _build_ui() -> void:
	_time_label = UISkin.label("Tiempo: 0s", "HudLabel")
	_time_label.position = Vector2(20, 16)
	add_child(_time_label)

	_result_label = UISkin.label("", "TitleLabel")
	_result_label.anchor_left = 0.0
	_result_label.anchor_right = 1.0
	_result_label.anchor_top = 0.32
	_result_label.anchor_bottom = 0.32
	_result_label.offset_top = -28.0
	_result_label.offset_bottom = 28.0
	_result_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(_result_label)
