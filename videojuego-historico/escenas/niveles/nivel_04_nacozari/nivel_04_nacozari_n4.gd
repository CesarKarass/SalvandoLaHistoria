class_name NacozariLevel
extends EventBase
## Nivel 4 — La locomotora en llamas (Nacozari, Sonora · 7 de noviembre de 1907).
##
## Side-scroller: el tren avanza de izquierda a derecha por la vía superior y
## el estudiante galopa por el terraplén inferior montado a caballo. La caldera
## sube sola; hay que disparar (E) a la válvula iluminada para aliviar presión,
## saltar (ESPACIO) y romper (I) los barriles del camino. No hay temporizador:
## el reloj es la presión. Se gana al cruzar «El Seis» con presión < 100.

const SCENE_PATH: String = "res://escenas/niveles/nivel_04_nacozari/nivel_04_nacozari_n4.tscn"
const OVERWORLD_PATH: String = "res://escenas/mapa_general/mapa_general.tscn"
const SPAWN_REGRESO: String = "AparicionDesdeNivel4"

const ROUTE_DURATION: float = 55.0
const URBAN_START: float = 34.0
const URBAN_END: float = 74.0
const NUM_VALVULAS: int = 3
const VALVE_ALIVIO: float = 18.0
const VALVE_CALOR: float = 3.2
const VALVE_REPOSO: float = 2.4
const OBSTACULO_DANO: float = 8.0
const OBSTACULO_INTERVALO: float = 2.1
const PARALLAX_VELOCIDAD: float = 34.0

@export_group("Presión")
@export var presion_inicial: float = 20.0
@export var presion_por_segundo: float = 1.5

## `BoilerPressure` 0..100.
var presion: float = 0.0
## Avance de ruta 0..100 (Estación de Patio → El Seis).
var progreso: float = 0.0

var _activa: int = 0
var _calor: float = 0.0
var _reposo: float = 0.0
var _vivo: bool = false

@onready var _hud_nacozari: HUDNacozari = $HUDNacozari
@onready var _runner: SideRunner = $PlayerSideRunner
@onready var _obstaculos: Node2D = $Obstaculos
@onready var _spawner: Timer = $ObstaculoTimer
@onready var _menu_pausa: PauseMenu = $MenuPausa
@onready var _parallax: ParallaxBackground = $ParallaxBackground
@onready var _valvulas: Array[Area2D] = [$Valvula1, $Valvula2, $Valvula3]


func _ready() -> void:
	super._ready()
	presion = presion_inicial
	_hud_nacozari.set_presion(presion)
	_hud_nacozari.set_ruta(0.0)
	_hud_nacozari.set_objetivo(
		"Dispara a la válvula iluminada con E · Salta con ESPACIO · Rompe barriles con I"
	)
	_runner.valve_shot_requested.connect(_disparar_valvula)
	_runner.obstacle_shot_requested.connect(_disparar_obstaculo)
	_hud_nacozari.reintentar_solicitado.connect(_reintentar)
	_hud_nacozari.volver_solicitado.connect(_volver_al_mapa)
	_hud_nacozari.pausa_solicitada.connect(_on_pausa)
	_spawner.timeout.connect(_spawn_obstaculo)
	_spawner.wait_time = OBSTACULO_INTERVALO
	_spawner.start()
	_activar_valvula(0)
	_vivo = true


func _process(delta: float) -> void:
	super._process(delta)
	if not _vivo or not is_active or get_tree().paused:
		return
	progreso = minf(100.0, progreso + (100.0 * delta) / ROUTE_DURATION)
	presion = minf(100.0, presion + presion_por_segundo * delta)
	_hud_nacozari.set_presion(presion)
	_hud_nacozari.set_ruta(progreso)
	_parallax.scroll_offset.x += PARALLAX_VELOCIDAD * delta
	_actualizar_valvulas(delta)
	if presion >= 100.0 and progreso >= URBAN_START and progreso < URBAN_END:
		lose()
		return
	if progreso >= 100.0:
		if presion < 100.0:
			win()
		else:
			lose()


func _activar_valvula(indice: int) -> void:
	_activa = clampi(indice, 0, NUM_VALVULAS - 1)
	_calor = 0.0
	_reposo = 0.0
	for i: int in _valvulas.size():
		var luz := _valvulas[i].get_node_or_null("Luz") as Sprite2D
		if luz != null:
			luz.visible = i == _activa


func _actualizar_valvulas(delta: float) -> void:
	if _activa >= 0:
		_calor += delta
		var luz := _valvulas[_activa].get_node_or_null("Luz") as Sprite2D
		if luz != null:
			var t: float = clampf(_calor / VALVE_CALOR, 0.0, 1.0)
			luz.modulate = Color(1.0, 1.0 - 0.6 * t, 0.3 - 0.3 * t)
			luz.scale = Vector2.ONE * (1.0 + 0.12 * sin(_calor * 9.0))
		if _calor >= VALVE_CALOR:
			# La válvula se sobrecalienta y pasa a la siguiente.
			_activar_valvula((_activa + 1) % NUM_VALVULAS)
	else:
		_reposo += delta
		if _reposo >= VALVE_REPOSO:
			_activar_valvula((_activa + 1) % NUM_VALVULAS)


func _disparar_valvula() -> void:
	if not _vivo or not is_active or _activa < 0:
		return
	presion = maxf(0.0, presion - VALVE_ALIVIO)
	_hud_nacozari.set_presion(presion)
	AudioManager.play_sfx("ui_confirmar", -2.0)
	_activa = -1
	_calor = 0.0
	_reposo = 0.0
	for valvula: Area2D in _valvulas:
		var luz := valvula.get_node_or_null("Luz") as Sprite2D
		if luz != null:
			luz.visible = false


func _disparar_obstaculo() -> void:
	var mejor: ObstaculoLateral = null
	for hijo: Node in _obstaculos.get_children():
		if not hijo is ObstaculoLateral:
			continue
		var obstaculo := hijo as ObstaculoLateral
		if obstaculo.global_position.x < _runner.global_position.x - 10.0:
			continue
		if mejor == null or obstaculo.global_position.x < mejor.global_position.x:
			mejor = obstaculo
	if mejor != null:
		mejor.recibir_disparo()


func _spawn_obstaculo() -> void:
	if not _vivo or not is_active:
		return
	var obstaculo := ObstaculoLateral.new()
	obstaculo.name = "Barril"
	obstaculo.position = Vector2(540, 238)
	obstaculo.velocidad = 95.0
	var sprite := Sprite2D.new()
	sprite.texture = load("res://arte/objetos/barril.png")
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	sprite.position = Vector2(0, -10)
	obstaculo.add_child(sprite)
	var forma := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(30, 16)
	forma.shape = rect
	forma.position = Vector2(0, -5)
	obstaculo.add_child(forma)
	obstaculo.choco.connect(_on_obstaculo_choco)
	_obstaculos.add_child(obstaculo)


func _on_obstaculo_choco() -> void:
	if not is_active:
		return
	presion = minf(100.0, presion + OBSTACULO_DANO)
	_hud_nacozari.set_presion(presion)


func _on_pausa() -> void:
	_menu_pausa.toggle()


func _on_win() -> void:
	_vivo = false
	GameManager.set_flag("is_nacozari_saved", true)
	_hud_nacozari.mostrar_resultado(
		"¡NACOZARI ESTÁ A SALVO!",
		"El tren cruzó el límite del pueblo.\nJosé Romero pudo saltar antes de la explosión.",
		true
	)


func _on_lose() -> void:
	_vivo = false
	var en_zona_urbana: bool = progreso >= URBAN_START and progreso < URBAN_END
	if en_zona_urbana:
		_hud_nacozari.mostrar_resultado(
			"¡LA CALDERA REVENTÓ!",
			"La presión llegó al límite dentro de la zona urbana.\nVuelve a intentarlo.",
			false
		)
	else:
		_hud_nacozari.mostrar_resultado(
			"¡NO SE ALCANZÓ EL SEIS!",
			"El tren salió del caserío, pero la presión no bajó a tiempo.",
			false
		)


func _reintentar() -> void:
	SceneTransition.change_scene(SCENE_PATH)


func _volver_al_mapa() -> void:
	SceneTransition.change_scene(OVERWORLD_PATH, SPAWN_REGRESO)
