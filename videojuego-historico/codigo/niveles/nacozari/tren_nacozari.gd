class_name TrenNacozari
extends Node2D
## Tren del Nivel 4: avanza a velocidad constante sobre la ruta activa
## (`Path2D` / waypoints). La palanca de desvío cambia `current_path` y el tren
## sigue por la misma fracción de recorrido de la nueva ruta.
##
## No dibuja nada por código: las texturas se cargan de `ArteNivel4` y los
## nodos `Sprite2D` quedan listos para que el equipo asigne el arte en el
## editor (o lo exporte de Pixelorama con los nombres documentados).

signal cruzo_la_salida
signal choco_con_obstaculo(obstaculo: Node)

## Velocidad en píxeles de mundo por segundo.
@export var velocidad: float = 42.0
## Ruta inicial; el nivel la asigna en `_ready`.
@export var ruta_inicial: Path2D

@onready var _locomotora: Node2D = $Locomotora
@onready var _vagon: Node2D = $Vagon

## Ruta por la que viaja ahora mismo (principal o desvío).
var current_path: Path2D
## Fracción de recorrido 0..1 dentro de la ruta actual.
var progreso: float = 0.0
var en_marcha: bool = false


func _ready() -> void:
	_cargar_arte()
	if ruta_inicial != null:
		current_path = ruta_inicial
	_actualizar_posicion()


func _animar_contenedor(contenedor: Node2D, frames: SpriteFrames) -> void:
	if contenedor == null or frames == null:
		return
	var anim := contenedor.get_node_or_null("Animacion") as AnimatedSprite2D
	if anim == null:
		return
	anim.sprite_frames = frames
	anim.play("base")


## Carga las animaciones del pack: locomotora (sheet_train) y vagón de
## carga (sheet_carriage, fila del car9).
func _cargar_arte() -> void:
	var frames_loco := ArteNivel4.tira_fila(
		ArteNivel4.LOCOMOTORA_SHEET, ArteNivel4.CUADRO_ANCHO, ArteNivel4.CUADRO_ALTO,
		ArteNivel4.LOCOMOTORA_FILA, ArteNivel4.CUADROS_TREN, 10.0)
	_animar_contenedor(_locomotora, frames_loco)
	var frames_vagon := ArteNivel4.tira_fila(
		ArteNivel4.VAGON_SHEET, ArteNivel4.CUADRO_ANCHO, ArteNivel4.CUADRO_ALTO,
		ArteNivel4.VAGON_FILA, ArteNivel4.CUADROS_TREN, 10.0)
	_animar_contenedor(_vagon, frames_vagon)
	for nodo: CanvasItem in [_locomotora, _vagon]:
		nodo.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST


func _process(delta: float) -> void:
	if en_marcha:
		avanzar(delta)


## Avanza `delta` segundos por la ruta activa. Público para pruebas.
func avanzar(delta: float) -> void:
	if current_path == null or current_path.curve == null:
		return
	var largo: float = current_path.curve.get_baked_length()
	if largo <= 0.0:
		return
	progreso = minf(1.0, progreso + (velocidad * delta) / largo)
	_actualizar_posicion()
	if progreso >= 0.999:
		en_marcha = false
		cruzo_la_salida.emit()


func _actualizar_posicion() -> void:
	if current_path == null or current_path.curve == null:
		return
	var largo: float = current_path.curve.get_baked_length()
	global_position = current_path.curve.sample_baked(progreso * largo)


## Arranca el recorrido (lo llama el nivel al pulsar INICIAR RECORRIDO).
func arrancar() -> void:
	en_marcha = true


func detener() -> void:
	en_marcha = false


## SwitchTrack: cambia `current_path` conservando la fracción de recorrido.
func desviar(nueva_ruta: Path2D) -> void:
	if nueva_ruta == null or nueva_ruta == current_path:
		return
	current_path = nueva_ruta
	_actualizar_posicion()


## Reinicia el tren al principio de su ruta y lo detiene.
func reiniciar() -> void:
	progreso = 0.0
	en_marcha = false
	_actualizar_posicion()


## Reproduce la explosión de la caldera (derrota por sobrepresión).
func explotar() -> void:
	detener()
