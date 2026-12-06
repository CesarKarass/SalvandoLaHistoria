class_name PipilaEscolta
extends Area2D
## El Pípila durante el asalto a la Alhóndiga (Nivel 3).
##
## Recorre una `Curve2D` desde su puesto hasta la puerta. Las zonas de fuego
## sin cubrir le quitan vida con `recibir_dano()`. Si llega, emite `llego`;
## si su vida baja a cero, emite `caido`. Es interactuable: al hablarle
## emite `hablado` (el jugador le entrega los materiales).

signal llego
signal caido
signal vida_cambiada(vida: float, maxima: float)
## El jugador habló con él (para entregarle los materiales del Nivel 3).
signal hablado

enum Estado { CUBIERTO, AVANZANDO, LLEGO, CAIDO }

const RADIO := 14.0
const COLOR_PIPILA := Color(0.95, 0.78, 0.35)
const VELOCIDAD := 55.0

@export var vida_maxima: float = 100.0
@export var velocidad: float = VELOCIDAD

var vida: float = 100.0
var estado: Estado = Estado.CUBIERTO
var ruta: Curve2D = null

var _progreso: float = 0.0
var _longitud: float = 0.0
var _sprite: Sprite2D
var _aviso: Label


func _ready() -> void:
	collision_layer = 4
	collision_mask = 0
	monitoring = false
	monitorable = true
	vida = vida_maxima
	var forma := CollisionShape2D.new()
	forma.name = "Colision"
	var circulo := CircleShape2D.new()
	circulo.radius = RADIO
	forma.shape = circulo
	add_child(forma)
	_sprite = Sprite2D.new()
	_sprite.name = "Sprite"
	_sprite.texture = PlaceholderArt.circle(int(RADIO), COLOR_PIPILA)
	_sprite.position = Vector2(0, -18)
	var tex := ArteGenerado.textura("personajes/pipila")
	if tex != null:
		ArteGenerado.colocar(_sprite, tex)
	add_child(_sprite)
	# Convención IInteractable: sin esto el jugador no puede hablarle.
	_aviso = Label.new()
	_aviso.name = "Aviso"
	_aviso.text = "Hablar"
	_aviso.position = Vector2(-40, -52)
	_aviso.size = Vector2(80, 18)
	_aviso.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_aviso.visible = false
	add_child(_aviso)


## Lo detecta el área de interacción del jugador (convención IInteractable).
func interact() -> void:
	hablado.emit()


## Muestra u oculta el aviso "Hablar" cuando el jugador está cerca.
func set_prompt_visible(mostrar: bool) -> void:
	_aviso.visible = mostrar


## Define la ruta que seguirá y lo coloca en su inicio.
func configurar(curva: Curve2D) -> void:
	ruta = curva
	_longitud = curva.get_baked_length() if curva != null else 0.0
	_progreso = 0.0
	if ruta != null:
		global_position = ruta.sample_baked(0.0)


## Empieza a subir la cuesta.
func avanzar() -> void:
	if ruta == null or estado == Estado.LLEGO or estado == Estado.CAIDO:
		return
	estado = Estado.AVANZANDO
	global_position = ruta.sample_baked(0.0)


func recibir_dano(cantidad: float) -> void:
	if estado == Estado.CAIDO or estado == Estado.LLEGO:
		return
	if cantidad <= 0.0:
		return
	vida = maxf(vida - cantidad, 0.0)
	vida_cambiada.emit(vida, vida_maxima)
	if vida <= 0.0:
		estado = Estado.CAIDO
		caido.emit()


## ¿Ya está en la puerta?
func en_la_puerta() -> bool:
	return estado == Estado.LLEGO


func _process(delta: float) -> void:
	if estado != Estado.AVANZANDO or ruta == null:
		return
	_progreso += velocidad * delta
	if _progreso >= _longitud:
		_progreso = _longitud
		global_position = ruta.sample_baked(_longitud)
		estado = Estado.LLEGO
		llego.emit()
		return
	global_position = ruta.sample_baked(_progreso)
