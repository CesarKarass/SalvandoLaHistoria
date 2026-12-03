class_name SideRunner
extends CharacterBody2D
## Protagonista lateral provisional del Nivel 4.
## Reutiliza acciones existentes del Input Map para no alterar los controles globales:
## confirm = saltar, interact = disparar a válvula, inventory = disparar a obstáculos.

signal valve_shot_requested
signal obstacle_shot_requested

const GRAVITY: float = 1250.0
const JUMP_VELOCITY: float = -470.0
const MIN_X: float = 38.0
const MAX_X: float = 205.0
const SHOT_COOLDOWN: float = 0.28

@export var run_speed: float = 142.0

var input_enabled: bool = false
var _shot_cooldown: float = 0.0
var _animation_time: float = 0.0
var _hurt_time: float = 0.0

func _ready() -> void:
	add_to_group("player")
	collision_layer = 1
	collision_mask = 1
	queue_redraw()

func set_input_enabled(enabled: bool) -> void:
	input_enabled = enabled
	if not enabled:
		velocity.x = 0.0

func apply_hit_flash() -> void:
	_hurt_time = 0.24
	queue_redraw()

func _physics_process(delta: float) -> void:
	_animation_time += delta
	_shot_cooldown = maxf(0.0, _shot_cooldown - delta)
	_hurt_time = maxf(0.0, _hurt_time - delta)
	if not input_enabled:
		velocity.x = move_toward(velocity.x, 0.0, run_speed * 8.0 * delta)
		if not is_on_floor():
			velocity.y += GRAVITY * delta
		move_and_slide()
		queue_redraw()
		return

	var horizontal: float = Input.get_axis("move_left", "move_right")
	velocity.x = horizontal * run_speed
	if Input.is_action_just_pressed("confirm") and is_on_floor():
		velocity.y = JUMP_VELOCITY
	if not is_on_floor():
		velocity.y += GRAVITY * delta
	elif velocity.y > 0.0:
		velocity.y = 0.0

	if Input.is_action_just_pressed("interact") and _shot_cooldown <= 0.0:
		_shot_cooldown = SHOT_COOLDOWN
		valve_shot_requested.emit()
	if Input.is_action_just_pressed("inventory") and _shot_cooldown <= 0.0:
		_shot_cooldown = SHOT_COOLDOWN
		obstacle_shot_requested.emit()

	move_and_slide()
	global_position.x = clampf(global_position.x, MIN_X, MAX_X)
	queue_redraw()

func _draw() -> void:
	var flash_color: Color = Color("#FFF1B8") if _hurt_time > 0.0 else Color.WHITE
	# Sombra y botas.
	draw_rect(Rect2(-13, -5, 26, 6), Color("#35251D"))
	draw_rect(Rect2(-11, -12, 8, 11), Color("#493329"))
	draw_rect(Rect2(3, -12, 8, 11), Color("#493329"))
	# Pantalón y torso.
	draw_rect(Rect2(-9, -22, 18, 11), Color("#354B50"))
	draw_rect(Rect2(-10, -34, 20, 13), Color("#B65D36"))
	draw_rect(Rect2(-10, -34, 20, 3), Color("#E28A4A"))
	# Pañuelo, cuello y cara.
	draw_rect(Rect2(-3, -34, 7, 4), Color("#D9A43F"))
	draw_rect(Rect2(-7, -42, 14, 10), Color("#C9875B"))
	draw_rect(Rect2(-8, -44, 16, 4), Color("#463025"))
	draw_rect(Rect2(-11, -41, 22, 3), Color("#463025"))
	draw_rect(Rect2(2, -38, 2, 2), Color("#241A16"))
	# Brazos con pequeño movimiento de carrera.
	var brazo_offset: float = sin(_animation_time * 11.0) * 2.0
	draw_rect(Rect2(-14, -30 + brazo_offset, 5, 12), Color("#C9875B"))
	draw_rect(Rect2(9, -30 - brazo_offset, 5, 12), Color("#C9875B"))
	if _hurt_time > 0.0:
		draw_rect(Rect2(-11, -44, 22, 44), Color(flash_color.r, flash_color.g, flash_color.b, 0.28))
