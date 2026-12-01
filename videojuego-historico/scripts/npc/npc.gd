class_name NPC
extends Area2D
## NPC interactivo: detecta la proximidad del jugador (vía el InteractionArea del
## jugador) y muestra un prompt; al interactuar abre su diálogo.
## Capa de colisión: layer 3 (interactables), monitorable (es detectado por el jugador).
##
## Extras del Nivel 1 (Paso 3):
## - etiqueta flotante con el nombre del personaje;
## - indicador "!" cuando el jugador entra en su rango (`indicator_range`);
## - el sprite voltea hacia el jugador mientras está cerca.

@export var dialogue: Dialogue
## Diálogo que se usa después del rescate. `Event1.interrupt_duel()` lo asigna a
## `dialogue` para que todos los ciudadanos pasen a celebrar la paz.
@export var dialogue_post: Dialogue
@export var sprite_texture: Texture2D
@export var prompt_text: String = "Hablar"
## Texto de la etiqueta flotante. Si está vacío se usa `dialogue.npc_name`.
@export var label_text: String = ""
## Muestra la etiqueta flotante con el nombre del personaje.
@export var show_name_label: bool = true
## Radio del área en la que aparece el indicador "!".
@export var indicator_range: float = 72.0

## Globo pixel art que sustituye al "!" de texto cuando el asset está disponible.
const RUTA_GLOBO := "res://assets/props/globo_alerta.png"

@onready var _prompt: Label = $Prompt
@onready var _sprite: Sprite2D = $Sprite2D

var _name_label: Label = null
var _indicator: Label = null
var _indicator_sprite: Sprite2D = null
var _indicator_tw: Tween = null
var _range: Area2D = null
var _player_near: bool = false

func _ready() -> void:
	_prompt.text = prompt_text
	_prompt.visible = false
	_apply_sprite()
	_build_float_labels()
	_build_indicator_range()

func _process(_delta: float) -> void:
	if not _player_near:
		return
	var player := get_tree().get_first_node_in_group("player") as Node2D
	if player == null:
		return
	# Voltea hacia el jugador al acercarse.
	_sprite.flip_h = player.global_position.x < global_position.x

## Punto de entrada de interacción (convención "IInteractable").
func interact() -> void:
	if dialogue != null:
		DialogueManager.start(dialogue)

func set_prompt_visible(v: bool) -> void:
	_prompt.visible = v

func _apply_sprite() -> void:
	if sprite_texture != null:
		_sprite.texture = sprite_texture
	else:
		var tex := PlaceholderTexture2D.new()
		tex.size = Vector2(64, 64)
		_sprite.texture = tex

## Crea en código la etiqueta flotante y el indicador "!".
func _build_float_labels() -> void:
	_name_label = Label.new()
	_name_label.name = "Nombre"
	_name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_name_label.position = Vector2(-72, -96)
	_name_label.size = Vector2(144, 18)
	_name_label.text = display_name()
	_name_label.visible = show_name_label
	_name_label.add_theme_font_size_override("font_size", 12)
	_name_label.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.85))
	_name_label.add_theme_constant_override("outline_size", 4)
	add_child(_name_label)

	_indicator = Label.new()
	_indicator.name = "Indicador"
	_indicator.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_indicator.position = Vector2(-24, -112)
	_indicator.size = Vector2(48, 26)
	_indicator.text = "!"
	_indicator.visible = false
	_indicator.add_theme_font_size_override("font_size", 24)
	_indicator.add_theme_color_override("font_color", Color(1.0, 0.85, 0.2))
	_indicator.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.9))
	_indicator.add_theme_constant_override("outline_size", 5)
	add_child(_indicator)

	# Globo pixel art (32x32) sobre el nombre; el Label queda como respaldo.
	var globo := load(RUTA_GLOBO) as Texture2D
	if globo != null:
		_indicator_sprite = Sprite2D.new()
		_indicator_sprite.name = "GloboAlerta"
		_indicator_sprite.texture = globo
		_indicator_sprite.position = Vector2(0, -108)
		_indicator_sprite.scale = Vector2(0.8, 0.8)
		_indicator_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		_indicator_sprite.visible = false
		add_child(_indicator_sprite)

## Texto de la etiqueta flotante.
func display_name() -> String:
	if label_text != "":
		return label_text
	if dialogue != null and dialogue.npc_name != "":
		return dialogue.npc_name
	return String(name)

## Área amplia (capa del jugador) que gobierna el indicador "!".
func _build_indicator_range() -> void:
	_range = Area2D.new()
	_range.name = "RangoIndicador"
	_range.collision_layer = 0
	_range.collision_mask = 1  # detecta al jugador (capa 1)
	_range.monitoring = true
	_range.monitorable = false
	var cs := CollisionShape2D.new()
	var circ := CircleShape2D.new()
	circ.radius = indicator_range
	cs.shape = circ
	_range.add_child(cs)
	add_child(_range)
	_range.body_entered.connect(_on_range_entered)
	_range.body_exited.connect(_on_range_exited)

func _on_range_entered(body: Node2D) -> void:
	if body is Player:
		_player_near = true
		_set_indicator_visible(true)

func _on_range_exited(body: Node2D) -> void:
	if body is Player:
		_player_near = false
		_set_indicator_visible(false)
		_sprite.flip_h = false

## Muestra el globo pixel art si existe; el "!" de texto queda como respaldo.
func _set_indicator_visible(v: bool) -> void:
	if _indicator_sprite != null:
		_indicator_sprite.visible = v
		if v:
			_animar_globo()
	if _indicator != null:
		_indicator.visible = v and _indicator_sprite == null

## Rebote suave del globo de alerta mientras el jugador está cerca.
func _animar_globo() -> void:
	if _indicator_sprite == null:
		return
	if _indicator_tw != null and _indicator_tw.is_running():
		_indicator_tw.kill()
	_indicator_sprite.position = Vector2(0, -108)
	_indicator_sprite.scale = Vector2(0.8, 0.8)
	_indicator_tw = create_tween().set_loops()
	_indicator_tw.tween_property(_indicator_sprite, "position:y", -114.0, 0.45) \
		.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_indicator_tw.parallel().tween_property(_indicator_sprite, "scale", Vector2(0.9, 0.9), 0.45)
	_indicator_tw.tween_property(_indicator_sprite, "position:y", -108.0, 0.45) \
		.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_indicator_tw.parallel().tween_property(_indicator_sprite, "scale", Vector2(0.8, 0.8), 0.45)
