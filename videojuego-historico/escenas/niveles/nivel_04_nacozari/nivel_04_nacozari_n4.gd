class_name NacozariLevel
extends EventBase
## Nivel 4 — La locomotora en llamas (Nacozari, Sonora · 7 de noviembre de 1907).
##
## Persecución lateral: el jinete sale detrás del tren, lo alcanza galopando y
## corre a su lado disparando las tres válvulas de la caldera para que no
## reviente. Al final de la vía hay una palanca de desvío: si llega antes que
## el tren y la acciona, gana; si el tren la pasa, pierde.

const SCENE_PATH: String = "res://escenas/niveles/nivel_04_nacozari/nivel_04_nacozari_n4.tscn"
const OVERWORLD_PATH: String = "res://escenas/mapa_general/mapa_general.tscn"
const SPAWN_REGRESO: String = "AparicionDesdeNivel4"

const MUNDO_ANCHO: float = 12000.0
const META_X: float = 11400.0
const TREN_INICIO_X: float = 520.0
const TREN_VELOCIDAD: float = 200.0
const JINETE_VELOCIDAD: float = 240.0
const URBAN_START: float = 34.0
const URBAN_END: float = 74.0
const NUM_VALVULAS: int = 3
const VALVE_ALIVIO: float = 22.0
const VALVE_ALCANCE: float = 260.0
const VALVE_CALOR: float = 3.2
const VALVE_REPOSO: float = 2.4
const CAJA_DANO: float = 8.0
const CAJA_ALCANCE: float = 60.0
const ALTURA_TREN: float = 176.0
const ALTURA_RIELES: float = 176.0
const ALTURA_VALVULA: float = 132.0
const VALVULA_OFFSETS: Array[Vector2] = [
	Vector2(60.0, 0.0), Vector2(8.0, 0.0), Vector2(-52.0, 0.0)
]
const CAJAS_X: Array[float] = [
	1600.0, 2100.0, 2600.0, 3100.0, 3600.0, 4100.0, 4600.0, 5100.0, 5600.0,
	6100.0, 6600.0, 7100.0, 7600.0, 8100.0, 8600.0, 9100.0, 9600.0, 10100.0,
	10600.0, 11100.0
]
const ARBOL_SEPARACION: float = 150.0
const PALANCA_DISTANCIA: float = 520.0

@export_group("Presión")
@export var presion_inicial: float = 20.0
@export var presion_por_segundo: float = 2.4

## `BoilerPressure` 0..100.
var presion: float = 0.0
## Avance del jinete 0..100 hasta la palanca.
var progreso: float = 0.0
## Avance del tren 0..100 hasta la palanca.
var progreso_tren: float = 0.0
## Posición del tren en el mundo.
var tren_x: float = TREN_INICIO_X

var _activa: int = 0
var _calor: float = 0.0
var _reposo: float = 0.0
var _vivo: bool = false
var _palanca_usada: bool = false
var _aviso_palanca: bool = false

@onready var _hud_nacozari: HUDNacozari = $HUDNacozari
@onready var _runner: SideRunner = $PlayerSideRunner
@onready var _tren: Node2D = $Tren
@onready var _cam: Camera2D = $Camera2D
@onready var _obstaculos: Node2D = $Obstaculos
@onready var _palanca: PalancaDesvio = $Palanca
@onready var _menu_pausa: PauseMenu = $MenuPausa
@onready var _valvulas: Array[Area2D] = [$Valvula1, $Valvula2, $Valvula3]


func _ready() -> void:
	super._ready()
	presion = presion_inicial
	tren_x = TREN_INICIO_X
	_tren.position = Vector2(tren_x, ALTURA_TREN)
	_runner.run_speed = JINETE_VELOCIDAD
	_hud_nacozari.set_presion(presion)
	_hud_nacozari.set_ruta(0.0, 0.0)
	_hud_nacozari.set_objetivo(
		"Persigue al tren y dispara la válvula iluminada; salta las cajas. "
		+ "Llega a la palanca y acciónala cuando la locomotora esté cerca."
	)
	_hud_nacozari.reintentar_solicitado.connect(_reintentar)
	_hud_nacozari.volver_solicitado.connect(_volver_al_mapa)
	_hud_nacozari.pausa_solicitada.connect(_on_pausa)
	_palanca.accionada.connect(_on_palanca_accionada)
	_cam.limit_left = 0
	_cam.limit_top = 0
	_cam.limit_right = int(MUNDO_ANCHO)
	_cam.limit_bottom = 270
	_cam.zoom = Vector2(2, 2)
	_cam.position_smoothing_enabled = false
	_cam.global_position = Vector2(_runner.global_position.x, 135.0)
	_cam.make_current()
	_crear_arboles()
	_crear_cajas()
	_actualizar_valvulas_posicion()
	_activar_valvula(0)
	_vivo = true


func _process(delta: float) -> void:
	super._process(delta)
	if not _vivo or not is_active or get_tree().paused:
		return

	tren_x = minf(META_X, tren_x + TREN_VELOCIDAD * delta)
	_tren.position.x = tren_x
	_actualizar_valvulas_posicion()

	progreso = clampf(_runner.global_position.x / META_X * 100.0, 0.0, 100.0)
	progreso_tren = clampf(tren_x / META_X * 100.0, 0.0, 100.0)
	presion = minf(100.0, presion + presion_por_segundo * delta)
	_hud_nacozari.set_presion(presion)
	_hud_nacozari.set_ruta(progreso, progreso_tren)
	_cam.global_position = Vector2(_runner.global_position.x, 135.0)
	_actualizar_valvulas(delta)
	_manejar_interaccion()

	if presion >= 100.0:
		lose()
		return
	if tren_x >= META_X:
		lose()
		return


func _manejar_interaccion() -> void:
	if not Input.is_action_just_pressed("interact"):
		return
	if _distancia_a_palanca() <= CAJA_ALCANCE:
		# La palanca sólo cede cuando la locomotora está cerca: si se acciona
		# antes, el cambio no engancha y hay que esperar al tren.
		if META_X - tren_x > PALANCA_DISTANCIA:
			_avisar_palanca()
			return
		_palanca.interact()
	else:
		_disparar_valvula()


func _avisar_palanca() -> void:
	if _aviso_palanca:
		return
	_aviso_palanca = true
	_hud_nacozari.set_objetivo(
		"Espera a que el tren se acerque: la palanca no engrana todavía."
	)
	get_tree().create_timer(4.0).timeout.connect(_objetivo_normal)


func _distancia_a_palanca() -> float:
	return absf(_runner.global_position.x - _palanca.global_position.x)


func _crear_cajas() -> void:
	var textura: Texture2D = load("res://arte/objetos/caja_n4.png") as Texture2D
	for x: float in CAJAS_X:
		var caja := ObstaculoLateral.new()
		caja.name = "Caja"
		caja.position = Vector2(x, 238)
		caja.textura = textura
		caja.choco.connect(_on_caja_choco)
		_obstaculos.add_child(caja)


func _crear_arboles() -> void:
	# Hilera de árboles sobre el talud, detrás de la vía (hija de Colinas para
	# quedar por delante del color de fondo y por detrás del tren).
	var capa := $Colinas as ColorRect
	var textura: Texture2D = load("res://arte/decoracion/Oak_Tree.png") as Texture2D
	if textura == null:
		return
	var x: float = 20.0
	while x < MUNDO_ANCHO:
		var arbol := Sprite2D.new()
		arbol.texture = textura
		arbol.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		arbol.position = Vector2(x, 6.0)
		capa.add_child(arbol)
		x += ARBOL_SEPARACION


func _actualizar_valvulas_posicion() -> void:
	for i: int in _valvulas.size():
		_valvulas[i].global_position = Vector2(
			tren_x + VALVULA_OFFSETS[i].x, ALTURA_VALVULA
		)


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
			_activar_valvula((_activa + 1) % NUM_VALVULAS)
	else:
		_reposo += delta
		if _reposo >= VALVE_REPOSO:
			_activar_valvula((_activa + 1) % NUM_VALVULAS)


func _disparar_valvula() -> void:
	if not _vivo or not is_active or _activa < 0:
		return
	if _runner.global_position.distance_to(_valvulas[_activa].global_position) > VALVE_ALCANCE:
		AudioManager.play_sfx("disparo", -2.0, 0.05)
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


func _on_caja_choco() -> void:
	if not is_active:
		return
	presion = minf(100.0, presion + CAJA_DANO)
	_hud_nacozari.set_presion(presion)


func _objetivo_normal() -> void:
	_aviso_palanca = false
	_hud_nacozari.set_objetivo(
		"Persigue al tren y dispara la válvula iluminada; salta las cajas. "
		+ "Llega a la palanca y acciónala cuando la locomotora esté cerca."
	)


func _on_pausa() -> void:
	_menu_pausa.toggle()


func _on_palanca_accionada() -> void:
	if not _vivo or not is_active:
		return
	_palanca_usada = true
	win()


func _on_win() -> void:
	_vivo = false
	_runner.puede_moverse = false
	GameManager.set_flag("is_nacozari_saved", true)
	_hud_nacozari.mostrar_resultado(
		"¡NACOZARI ESTÁ A SALVO!",
		"El jinete desvió la locomotora al patio de carga antes de que "
		+ "cruzara el pueblo.\nJosé Romero pudo saltar a tiempo.",
		true
	)


func _on_lose() -> void:
	_vivo = false
	_runner.puede_moverse = false
	if presion >= 100.0:
		_hud_nacozari.mostrar_resultado(
			"¡LA CALDERA REVENTÓ!",
			"La presión llegó a 100.\nDispara las válvulas iluminadas para aliviarla.",
			false
		)
	else:
		_hud_nacozari.mostrar_resultado(
			"¡EL TREN CRUZÓ EL PUEBLO!",
			"La locomotora pasó la palanca antes de que llegaras.\nGalopa más y no choques con las cajas.",
			false
		)


func _reintentar() -> void:
	SceneTransition.change_scene(SCENE_PATH)


func _volver_al_mapa() -> void:
	SceneTransition.change_scene(OVERWORLD_PATH, SPAWN_REGRESO)
