class_name MapaMexico
extends LevelBase
## Mapa general de México (plan maestro, paso 3): pergamino de 960×544 por el
## que camina el estudiante. Cada destino es una FichaMapa con su sello; al
## pisarlo se abre `FichaLugar`, que deja viajar sólo si el nivel anterior está
## resuelto. El recuadro del Bajío es otra escena (mapa_bajio.tscn) con N1 y N3.

const TAMANO_MAPA := Vector2(960.0, 544.0)
const RUTA_FICHAS := "res://datos/mapa/fichas"
const ARCHIVOS_FICHAS: Array[String] = [
	"01_dolores_1810.tres",
	"02_congreso_1857.tres",
	"03_alhondiga_1810.tres",
	"04_nacozari_1907.tres",
	"05_convergencia.tres",
	"06_region_bajio.tres",
]
## Tierra firme del pergamino: el jugador no sale de ella (no camina sobre el mar).
const RUTA_TIERRA := "res://datos/mapa/contorno_tierra.tres"
## Corre después del jugador, para corregir su paso en el mismo cuadro.
const PRIORIDAD_COSTA := 10

## Si es true, esta escena es el recuadro ampliado del Bajío.
@export var es_inset: bool = false

var _ficha_abierta: bool = false
var _marcador_actual: MarcadorNivel
var _tierra: ContornoTierra = null
var _ultima_en_tierra: Vector2 = Vector2.ZERO

@onready var _jugador: Node2D = $Jugador
@onready var _marcadores: Node2D = $CapaMarcadores
@onready var _ficha_lugar: FichaLugar = $CapaFicha/FichaLugar


func _ready() -> void:
	place_player_at_spawn()
	_limitar_camara()
	_crear_marcadores()
	_ficha_lugar.ocultada.connect(_cerrar_ficha)
	_ficha_lugar.viajar_pedido.connect(_viajar)
	if not es_inset and ResourceLoader.exists(RUTA_TIERRA):
		_tierra = load(RUTA_TIERRA) as ContornoTierra
		_ultima_en_tierra = _jugador.global_position
		process_physics_priority = PRIORIDAD_COSTA


## Si el paso del jugador lo deja en el mar, se queda con la parte del paso que
## sí cae en tierra (se desliza a lo largo de la costa) o vuelve atrás.
func _physics_process(_delta: float) -> void:
	if _tierra == null:
		return
	var p := _jugador.global_position
	if _tierra.es_tierra(p):
		_ultima_en_tierra = p
		return
	var q := _ultima_en_tierra
	if _tierra.es_tierra(Vector2(p.x, q.y)):
		_ultima_en_tierra = Vector2(p.x, q.y)
	elif _tierra.es_tierra(Vector2(q.x, p.y)):
		_ultima_en_tierra = Vector2(q.x, p.y)
	_jugador.global_position = _ultima_en_tierra


## La cámara se limita al pergamino (no hay TileMapLayer que medir).
func _limitar_camara() -> void:
	var cam := _jugador.get_node_or_null("Camera2D") as Camera2D
	if cam == null:
		return
	cam.limit_left = 0
	cam.limit_top = 0
	cam.limit_right = int(TAMANO_MAPA.x)
	cam.limit_bottom = int(TAMANO_MAPA.y)
	cam.zoom = camera_zoom
	cam.position_smoothing_enabled = camera_smoothing
	if camera_smoothing:
		cam.position_smoothing_speed = 8.0
	cam.reset_smoothing()


func _crear_marcadores() -> void:
	for ficha: FichaMapa in cargar_fichas():
		if ficha.esta_en_inset != es_inset:
			continue
		var marcador := MarcadorNivel.new()
		marcador.ficha = ficha
		# En el Bajío los nombres van en rótulos de la escena; el sello del
		# recuadro tampoco lleva etiqueta porque ya tiene su rótulo grande.
		marcador.mostrar_etiqueta = not es_inset and ficha.nivel_id != "region_bajio"
		marcador.position = ficha.punto_inset if es_inset else ficha.punto_mapa
		marcador.name = "Marcador_" + ficha.nivel_id
		_marcadores.add_child(marcador)
		marcador.ficha_tocada.connect(_abrir_ficha)


## Destinos disponibles (todos los .tres de `datos/mapa/fichas`, en orden).
func cargar_fichas() -> Array[FichaMapa]:
	var fichas: Array[FichaMapa] = []
	# Lista explícita: en el APK no se pueden listar carpetas de res://.
	for nombre: String in ARCHIVOS_FICHAS:
		if not nombre.ends_with(".tres"):
			continue
		var ficha := load(RUTA_FICHAS + "/" + nombre) as FichaMapa
		if ficha != null:
			fichas.append(ficha)
	return fichas


func _abrir_ficha(ficha: FichaMapa, marcador: MarcadorNivel) -> void:
	if _ficha_abierta or ficha == null:
		return
	_ficha_abierta = true
	_marcador_actual = marcador
	_jugador.set_physics_process(false)
	_controles_tactiles(false)
	_ficha_lugar.mostrar(ficha, Desbloqueos.esta_desbloqueada(ficha), Desbloqueos.motivo(ficha))


func _cerrar_ficha() -> void:
	if not _ficha_abierta:
		return
	_ficha_abierta = false
	_jugador.set_physics_process(true)
	_controles_tactiles(true)
	if _marcador_actual != null:
		_marcador_actual.refrescar()


func _viajar(ficha: FichaMapa) -> void:
	if ficha == null or ficha.escena.is_empty():
		return
	SceneTransition.change_scene(ficha.escena, ficha.spawn_id)


func _controles_tactiles(activos: bool) -> void:
	var controles := get_node_or_null("ControlesTactiles") as CanvasLayer
	if controles != null:
		controles.visible = activos
