class_name SideRunner
extends CharacterBody2D
## Jinete del Nivel 4: el estudiante va montado a caballo por el terraplén.
## Galopa con A/D o las flechas y salta con ESPACIO. El disparo lo resuelve el
## nivel (válvula o palanca) cuando se pulsa E.

const GRAVITY: float = 1250.0
const JUMP_VELOCITY: float = -430.0

## Velocidad de galope en píxeles de mundo por segundo.
@export var run_speed: float = 150.0
## El nivel lo apaga al ganar o perder.
var puede_moverse: bool = true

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
	var horizontal: float = Input.get_axis("move_left", "move_right") if puede_moverse else 0.0
	velocity.x = horizontal * run_speed
	if puede_moverse and Input.is_action_just_pressed("confirm") and is_on_floor():
		AudioManager.play_sfx("salto", -3.0)
		velocity.y = JUMP_VELOCITY
	if not is_on_floor():
		velocity.y += GRAVITY * delta
	elif velocity.y > 0.0:
		velocity.y = 0.0
	move_and_slide()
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
