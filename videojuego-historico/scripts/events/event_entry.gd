class_name EventEntry
extends Area2D
## Zona de entrada a un evento/escena. Cuando el jugador la toca, transiciona.
## Si la escena coloca hijos "Flecha" (flecha_abajo.png) y "Brillo"
## (brillo_arco.png), se animan para señalar la entrada de la misión.

@export var scene_path: String = ""
@export var spawn_id: String = ""

var _flecha: Sprite2D = null
var _brillo: Sprite2D = null
var _label: Label = null
var _flecha_base_y: float = 0.0

func _ready() -> void:
	monitoring = true
	monitorable = false
	collision_layer = 0
	collision_mask = 1  # detecta al jugador (capa 1)
	body_entered.connect(_on_body_entered)
	_flecha = get_node_or_null("Flecha") as Sprite2D
	_brillo = get_node_or_null("Brillo") as Sprite2D
	_label = get_node_or_null("Label") as Label
	_animar_marcador()

## Flecha que sube y baja + halo que respira detrás del arco.
func _animar_marcador() -> void:
	if _flecha != null:
		_flecha_base_y = _flecha.position.y
		var tw := create_tween().set_loops()
		tw.tween_property(_flecha, "position:y", _flecha_base_y + 6.0, 0.55) \
			.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		tw.tween_property(_flecha, "position:y", _flecha_base_y, 0.55) \
			.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	if _brillo != null:
		_brillo.modulate = Color(1, 1, 1, 0.55)
		var glow := create_tween().set_loops()
		glow.tween_property(_brillo, "modulate:a", 0.9, 0.9) \
			.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		glow.parallel().tween_property(_brillo, "scale", Vector2(1.08, 1.08), 0.9)
		glow.tween_property(_brillo, "modulate:a", 0.45, 0.9) \
			.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		glow.parallel().tween_property(_brillo, "scale", Vector2(1.0, 1.0), 0.9)
	if _label != null:
		var label_tw := create_tween().set_loops()
		label_tw.tween_property(_label, "modulate:a", 0.55, 1.0) \
			.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		label_tw.tween_property(_label, "modulate:a", 1.0, 1.0) \
			.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		SceneTransition.change_scene(scene_path, spawn_id)
