class_name SideRunner
extends CharacterBody2D
## Jinete del Nivel 4: el estudiante va montado a caballo por el carril
## inferior. Se mueve con A/D, salta con ESPACIO, dispara a las válvulas con
## E y destruye obstáculos con I.

signal valve_shot_requested
signal obstacle_shot_requested

const GRAVITY: float = 1250.0
const JUMP_VELOCITY: float = -430.0
const MIN_X: float = 40.0
const MAX_X: float = 210.0
const SHOT_COOLDOWN: float = 0.28

## Velocidad de galope en píxeles de mundo por segundo.
@export var run_speed: float = 120.0

var _shot_cooldown: float = 0.0

@onready var _caballo: AnimatedSprite2D = $Caballo
@onready var _jinete: AnimatedSprite2D = $Jinete


func _ready() -> void:
	add_to_group("player")
	collision_layer = 1
	collision_mask = 1
	_cargar_animaciones()


func _cargar_animaciones() -> void:
	# Caballo: idle (7 cuadros) y galope (8 cuadros) de 32x32.
	var caballo := SpriteFrames.new()
	caballo.remove_animation("default")
	caballo.add_animation("idle")
	caballo.set_animation_loop("idle", true)
	caballo.set_animation_speed("idle", 6.0)
	_agregar_tira(
		caballo,
		"idle",
		"res://arte/accest_n4/caballo/caballo_derecha/caballo_derecha_idle.png",
		32,
		32,
		7
	)
	caballo.add_animation("walk")
	caballo.set_animation_loop("walk", true)
	caballo.set_animation_speed("walk", 10.0)
	_agregar_tira(
		caballo,
		"walk",
		"res://arte/accest_n4/caballo/caballo_derecha/caballo_derecha_walk.png",
		32,
		32,
		8
	)
	_caballo.sprite_frames = caballo
	_caballo.play("idle")

	# Jinete: 8 cuadros de 64x64 caminando hacia la derecha.
	var jinete := SpriteFrames.new()
	jinete.remove_animation("default")
	jinete.add_animation("walk")
	jinete.set_animation_loop("walk", true)
	jinete.set_animation_speed("walk", 10.0)
	_agregar_tira(
		jinete, "walk", "res://arte/personajes/jugador/jugador_caminar_derecha.png", 64, 64, 8
	)
	_jinete.sprite_frames = jinete
	_jinete.play("walk")
	_jinete.stop()
	_jinete.frame = 0


func _agregar_tira(
	frames: SpriteFrames, anim: String, ruta: String, ancho: int, alto: int, cuadros: int
) -> void:
	if not ResourceLoader.exists(ruta):
		return
	var textura := load(ruta) as Texture2D
	if textura == null:
		return
	for i: int in cuadros:
		var atlas := AtlasTexture.new()
		atlas.atlas = textura
		atlas.region = Rect2(float(i * ancho), 0.0, float(ancho), float(alto))
		frames.add_frame(anim, atlas)


func _physics_process(delta: float) -> void:
	_shot_cooldown = maxf(0.0, _shot_cooldown - delta)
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
	global_position.x = clampf(global_position.x, MIN_X, MAX_X)
	_actualizar_animacion(horizontal)


func _actualizar_animacion(horizontal: float) -> void:
	var galopando: bool = absf(horizontal) > 0.05 and is_on_floor()
	if _caballo.sprite_frames == null or not _caballo.sprite_frames.has_animation("walk"):
		return
	if galopando:
		if _caballo.animation != &"walk":
			_caballo.play("walk")
		if _jinete.sprite_frames != null and not _jinete.is_playing():
			_jinete.play("walk")
	else:
		if _caballo.animation != &"idle":
			_caballo.play("idle")
		_jinete.stop()
		_jinete.frame = 0
