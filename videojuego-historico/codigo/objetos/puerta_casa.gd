class_name HouseDoor
extends Area2D
## Puerta de una casa de la Plaza de Dolores. Al interactuar muestra un
## mensaje (la casa todavía no tiene interior); más adelante cambiará a la
## escena de la casa. Va en la capa 3 (interactuable) para que el jugador
## la detecte con su área de interacción.

@export var prompt_text: String = "Entrar"
@export var message: String = "La puerta está cerrada. Podrás entrar en otra visita."
## Etiqueta de ayuda "Entrar" que flota sobre la puerta.
var _prompt: Label

func _ready() -> void:
	_prompt = Label.new()
	_prompt.name = "Aviso"
	_prompt.text = prompt_text
	_prompt.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_prompt.position = Vector2(-64, -84)
	_prompt.size = Vector2(128, 24)
	_prompt.visible = false
	add_child(_prompt)

func interact() -> void:
	AudioManager.play_sfx("puerta", -2.0)
	_mostrar_mensaje(message)

func set_prompt_visible(v: bool) -> void:
	_prompt.visible = v

## Muestra el mensaje en el HUD del evento si existe (en pruebas sin HUD no
## hace nada). Se oculta solo a los pocos segundos.
func _mostrar_mensaje(texto: String) -> void:
	var escena := get_tree().current_scene
	var hud := escena.get_node_or_null("HUD") as HUD if escena != null else null
	if hud == null:
		return
	hud.show_message(texto, 3.0)
