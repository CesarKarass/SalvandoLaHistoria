class_name SideRunner
extends CharacterBody2D
## Jinete lateral provisional del Nivel 4: el personaje permanece montado a caballo.
## Reutiliza acciones del Input Map: confirm = salto, interact = válvula,
## inventory = disparo a obstáculos.

signal valve_shot_requested
signal obstacle_shot_requested

const GRAVITY: float = 1250.0
const JUMP_VELOCITY: float = -470.0
const MIN_X: float = 38.0
const MAX_X: float = 205.0
const SHOT_COOLDOWN: float = 0.28
const MOUNTED_HORSE: bool = true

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
	if enabled:
		AudioManager.play_loop("galope_caballo", "galope_nacozari", -12.0)
	else:
		AudioManager.stop_loop("galope_nacozari")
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

	var was_on_floor := is_on_floor()
	var horizontal: float = Input.get_axis("move_left", "move_right")
	velocity.x = horizontal * run_speed
	if Input.is_action_just_pressed("confirm") and is_on_floor():
		AudioManager.play_sfx("salto", -3.0)
		velocity.y = JUMP_VELOCITY
	if not is_on_floor():
		velocity.y += GRAVITY * delta
	elif velocity.y > 0.0:
		velocity.y = 0.0

	if Input.is_action_just_pressed("interact") and _shot_cooldown <= 0.0:
		_shot_cooldown = SHOT_COOLDOWN
		AudioManager.play_sfx("disparo", -2.0, 0.05)
		valve_shot_requested.emit()
	if Input.is_action_just_pressed("inventory") and _shot_cooldown <= 0.0:
		_shot_cooldown = SHOT_COOLDOWN
		AudioManager.play_sfx("disparo", -2.0, 0.05)
		obstacle_shot_requested.emit()

	move_and_slide()
	if not was_on_floor and is_on_floor():
		AudioManager.play_sfx("paso_tierra", -8.0, 0.05)
	global_position.x = clampf(global_position.x, MIN_X, MAX_X)
	queue_redraw()

func _draw() -> void:
	var flash: Color = Color("#FFF1B8") if _hurt_time > 0.0 else Color.WHITE
	var gallop: float = sin(_animation_time * 12.0)
	var leg_swing: float = gallop * 5.0
	var tail_swing: float = sin(_animation_time * 8.0) * 4.0
	# Compacta ligeramente la silueta para mantener separación visual con la vía del tren.
	draw_set_transform(Vector2.ZERO, 0.0, Vector2(1.0, 0.78))

	# Polvo levantado por los cascos sobre el camino de tierra.
	var dust_alpha: float = 0.18 + absf(gallop) * 0.12
	draw_circle(Vector2(-30.0 - fposmod(_animation_time * 15.0, 9.0), -3.0), 3.0,
			Color(0.82, 0.65, 0.43, dust_alpha))
	draw_circle(Vector2(-20.0 - fposmod(_animation_time * 11.0, 8.0), -1.0), 2.0,
			Color(0.82, 0.65, 0.43, dust_alpha * 0.8))

	# Cola y silueta del caballo (perfil hacia la derecha).
	draw_line(Vector2(-24.0, -25.0), Vector2(-36.0, -20.0 + tail_swing), Color("#4A2B1E"), 4.0)
	draw_line(Vector2(-35.0, -20.0 + tail_swing), Vector2(-41.0, -16.0 + tail_swing), Color("#6C3B25"), 3.0)
	draw_colored_polygon(PackedVector2Array([
		Vector2(-29.0, -27.0), Vector2(-24.0, -34.0), Vector2(-11.0, -37.0),
		Vector2(7.0, -35.0), Vector2(21.0, -29.0), Vector2(27.0, -21.0),
		Vector2(20.0, -14.0), Vector2(4.0, -11.0), Vector2(-16.0, -14.0),
		Vector2(-27.0, -19.0),
	]), flash if _hurt_time > 0.0 else Color("#92502E"))
	# Cuello y cabeza.
	draw_colored_polygon(PackedVector2Array([
		Vector2(9.0, -31.0), Vector2(15.0, -43.0), Vector2(26.0, -49.0),
		Vector2(34.0, -44.0), Vector2(30.0, -34.0), Vector2(23.0, -24.0),
		Vector2(14.0, -21.0),
	]), Color("#9F5B34"))
	draw_colored_polygon(PackedVector2Array([
		Vector2(24.0, -48.0), Vector2(31.0, -55.0), Vector2(41.0, -51.0),
		Vector2(44.0, -45.0), Vector2(39.0, -39.0), Vector2(29.0, -39.0),
	]), Color("#A9653B"))
	draw_colored_polygon(PackedVector2Array([
		Vector2(29.0, -52.0), Vector2(27.0, -60.0), Vector2(34.0, -54.0),
	]), Color("#603522"))
	draw_colored_polygon(PackedVector2Array([
		Vector2(35.0, -53.0), Vector2(38.0, -59.0), Vector2(40.0, -51.0),
	]), Color("#603522"))
	draw_rect(Rect2(39.0, -46.0, 6.0, 4.0), Color("#D7A477"))
	draw_circle(Vector2(36.0, -49.0), 1.3, Color("#231812"))
	# Crin oscura sobre la nuca.
	draw_colored_polygon(PackedVector2Array([
		Vector2(14.0, -42.0), Vector2(17.0, -51.0), Vector2(24.0, -53.0),
		Vector2(22.0, -44.0), Vector2(18.0, -34.0),
	]), Color("#4A2A1F"))

	# Patas animadas: dos pares para sugerir el galope.
	draw_line(Vector2(-17.0, -17.0), Vector2(-21.0 + leg_swing, -7.0), Color("#754128"), 5.0)
	draw_line(Vector2(-21.0 + leg_swing, -7.0), Vector2(-25.0 + leg_swing, -1.0), Color("#5D3423"), 4.0)
	draw_line(Vector2(-8.0, -15.0), Vector2(-4.0 - leg_swing, -7.0), Color("#A3613B"), 4.0)
	draw_line(Vector2(-4.0 - leg_swing, -7.0), Vector2(-1.0 - leg_swing, -1.0), Color("#5D3423"), 4.0)
	draw_line(Vector2(14.0, -20.0), Vector2(18.0 - leg_swing, -9.0), Color("#754128"), 5.0)
	draw_line(Vector2(18.0 - leg_swing, -9.0), Vector2(22.0 - leg_swing, -1.0), Color("#5D3423"), 4.0)
	draw_line(Vector2(22.0, -19.0), Vector2(28.0 + leg_swing, -8.0), Color("#A3613B"), 4.0)
	draw_line(Vector2(28.0 + leg_swing, -8.0), Vector2(30.0 + leg_swing, -1.0), Color("#5D3423"), 4.0)
	for hoof_x: float in [-25.0 + leg_swing, -1.0 - leg_swing, 22.0 - leg_swing, 30.0 + leg_swing]:
		draw_rect(Rect2(hoof_x - 2.0, -2.0, 6.0, 2.0), Color("#30231C"))

	# Montura, cincha y jinete.
	draw_colored_polygon(PackedVector2Array([
		Vector2(-10.0, -34.0), Vector2(9.0, -35.0), Vector2(15.0, -28.0),
		Vector2(10.0, -24.0), Vector2(-7.0, -25.0),
	]), Color("#4D2C20"))
	draw_rect(Rect2(-8.0, -29.0, 17.0, 3.0), Color("#D19A50"))
	# Piernas del jinete y botas.
	draw_line(Vector2(-2.0, -39.0), Vector2(-11.0, -29.0), Color("#35434A"), 6.0)
	draw_line(Vector2(-11.0, -29.0), Vector2(-3.0, -26.0), Color("#493025"), 4.0)
	draw_line(Vector2(7.0, -39.0), Vector2(14.0, -30.0), Color("#35434A"), 6.0)
	draw_line(Vector2(14.0, -30.0), Vector2(21.0, -29.0), Color("#493025"), 4.0)
	# Torso, camisa y chaleco.
	draw_colored_polygon(PackedVector2Array([
		Vector2(-8.0, -56.0), Vector2(5.0, -58.0), Vector2(12.0, -51.0),
		Vector2(10.0, -39.0), Vector2(-5.0, -39.0), Vector2(-11.0, -47.0),
	]), Color("#D5C19A"))
	draw_rect(Rect2(-2.0, -55.0, 10.0, 15.0), Color("#6B4430"))
	# Brazo que sostiene el arma hacia las válvulas.
	draw_line(Vector2(6.0, -51.0), Vector2(20.0, -47.0), Color("#C9875B"), 5.0)
	draw_rect(Rect2(18.0, -50.0, 9.0, 3.0), Color("#39322D"))
	draw_rect(Rect2(24.0, -52.0, 5.0, 3.0), Color("#8E8B7F"))
	# Cabeza, pañuelo y sombrero.
	draw_rect(Rect2(-4.0, -67.0, 13.0, 12.0), Color("#C9875B"))
	draw_rect(Rect2(-5.0, -69.0, 15.0, 4.0), Color("#493025"))
	draw_rect(Rect2(-11.0, -70.0, 27.0, 3.0), Color("#4A3023"))
	draw_rect(Rect2(-6.0, -73.0, 17.0, 4.0), Color("#725037"))
	draw_rect(Rect2(4.0, -63.0, 2.0, 2.0), Color("#241A16"))
	draw_rect(Rect2(-2.0, -56.0, 8.0, 3.0), Color("#B84C35"))

	if _hurt_time > 0.0:
		draw_rect(Rect2(-43.0, -73.0, 90.0, 73.0), Color(flash.r, flash.g, flash.b, 0.12))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
