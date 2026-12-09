class_name NacozariLevel
extends EventBase
## Nivel 4 — La locomotora en llamas (Nacozari, Sonora · 7 de noviembre de 1907).
##
## Persecución lateral: el jinete galopa junto al tren y aviva el fogón para que
## la locomotora no pierda presión y saque el cargamento de dinamita del pueblo.
## Si la presión llega a cero el tren se detiene y el fuego alcanza la dinamita;
## si el tren cruza El Seís, Nacozari se salvó (como en la historia real, quien
## condujo la locomotora fue Jesús García).

const SCENE_PATH: String = "res://escenas/niveles/nivel_02_nacozari/nivel_02_nacozari_n2.tscn"
const OVERWORLD_PATH: String = "res://escenas/mapa_general/mapa_general.tscn"
const SPAWN_REGRESO: String = "AparicionDesdeNivel2"

const MUNDO_ANCHO: float = 12000.0
const META_X: float = 11400.0
const TREN_INICIO_X: float = 520.0
const TREN_VELOCIDAD: float = 200.0
const JINETE_VELOCIDAD: float = 240.0
const URBAN_START: float = 34.0
const URBAN_END: float = 74.0
const PALADA: float = 26.0
const PALADA_ESPERA: float = 0.9
const PRESION_MINIMA: float = 40.0
const PRESION_PELIGRO: float = 88.0
const CAJA_DANO: float = 14.0
const CAJA_ALCANCE: float = 60.0
const ALTURA_TREN: float = 176.0
const ALTURA_RIELES: float = 176.0
const CAJAS_X: Array[float] = [
	1600.0,
	2100.0,
	2600.0,
	3100.0,
	3600.0,
	4100.0,
	4600.0,
	5100.0,
	5600.0,
	6100.0,
	6600.0,
	7100.0,
	7600.0,
	8100.0,
	8600.0,
	9100.0,
	9600.0,
	10100.0,
	10600.0,
	11100.0
]
const ARBOL_SEPARACION: float = 150.0
## Recorte del arbol grande dentro de la hoja "Maple Tree.png".
const ARBOL_REGION := Rect2(96.0, 1.0, 32.0, 46.0)

const OBJETIVO: String = (
	"Mantén la presión: aviva el fogón cuando baje. "
	+ "Salta las cajas y no dejes que el fuego alcance la dinamita."
)

@export_group("Presión")
@export var presion_inicial: float = 60.0
@export var presion_por_segundo: float = 2.4

## `BoilerPressure` 0..100. Es la presión de vapor del tren, no un peligro:
## sin ella la locomotora se detiene y el incendio llega a la dinamita.
var presion: float = 0.0
## Avance del jinete 0..100 hasta El Seís.
var progreso: float = 0.0
## Avance del tren 0..100 hasta El Seís.
var progreso_tren: float = 0.0
## Posición del tren en el mundo.
var tren_x: float = TREN_INICIO_X

var _vivo: bool = false
var _palada_espera: float = 0.0
var _fallo_por_presion: bool = false
var _galope_sonando: bool = false

@onready var _hud_nacozari: HUDNacozari = $HUDNacozari
@onready var _runner: SideRunner = $PlayerSideRunner
@onready var _tren: Node2D = $Tren
@onready var _cam: Camera2D = $Camera2D
@onready var _obstaculos: Node2D = $Obstaculos
@onready var _menu_pausa: PauseMenu = $MenuPausa


func _ready() -> void:
	super._ready()
	presion = presion_inicial
	tren_x = TREN_INICIO_X
	_tren.position = Vector2(tren_x, ALTURA_TREN)
	_runner.run_speed = JINETE_VELOCIDAD
	_hud_nacozari.set_presion(presion)
	_hud_nacozari.set_ruta(0.0, 0.0)
	_hud_nacozari.set_objetivo(OBJETIVO)
	_hud_nacozari.reintentar_solicitado.connect(_reintentar)
	_hud_nacozari.volver_solicitado.connect(_volver_al_mapa)
	_hud_nacozari.pausa_solicitada.connect(_on_pausa)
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
	_vivo = true


func _process(delta: float) -> void:
	super._process(delta)
	if not _vivo or not is_active or get_tree().paused:
		return

	_palada_espera = maxf(0.0, _palada_espera - delta)
	# Sin presión la locomotora pierde velocidad y el fuego gana terreno.
	var factor: float = clampf(presion / PRESION_MINIMA, 0.35, 1.0)
	tren_x = minf(META_X, tren_x + TREN_VELOCIDAD * factor * delta)
	_tren.position.x = tren_x

	progreso = clampf(_runner.global_position.x / META_X * 100.0, 0.0, 100.0)
	progreso_tren = clampf(tren_x / META_X * 100.0, 0.0, 100.0)
	presion = maxf(0.0, presion - presion_por_segundo * delta)
	_hud_nacozari.set_presion(presion)
	_hud_nacozari.set_ruta(progreso, progreso_tren)
	_cam.global_position = Vector2(_runner.global_position.x, 135.0)
	_actualizar_galope()
	_manejar_interaccion()

	if presion <= 0.0:
		_fallo_por_presion = true
		lose()
		return
	if tren_x >= META_X:
		win()
		return


## El galope suena sólo mientras el jinete se mueve.
func _actualizar_galope() -> void:
	var moviendo: bool = absf(_runner.velocity.x) > 5.0
	if moviendo and not _galope_sonando:
		AudioManager.play_loop("galope_caballo", "galope_n2", -18.0)
		_galope_sonando = true
	elif not moviendo and _galope_sonando:
		AudioManager.stop_loop("galope_n2")
		_galope_sonando = false


func _manejar_interaccion() -> void:
	if Input.is_action_just_pressed("interact"):
		_palear()


## Avivar el fogón: sube la presión. García y Romero reavivaron el fuego para
## que la máquina pudiera sacar el tren del pueblo.
func _palear() -> void:
	if not _vivo or not is_active or _palada_espera > 0.0:
		return
	_palada_espera = PALADA_ESPERA
	if presion >= PRESION_PELIGRO:
		_hud_nacozari.set_objetivo(
			"La caldera está al rojo: deja que baje antes de volver a palear."
		)
		AudioManager.play_sfx("fuego_apagar", -10.0)
		return
	presion = minf(100.0, presion + PALADA)
	_hud_nacozari.set_presion(presion)
	AudioManager.play_sfx("fuego_encender", -5.0)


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
	var hoja: Texture2D = load("res://arte/decoracion/Maple Tree.png") as Texture2D
	if hoja == null:
		return
	var textura := AtlasTexture.new()
	textura.atlas = hoja
	textura.region = ARBOL_REGION
	var x: float = 20.0
	while x < MUNDO_ANCHO:
		var arbol := Sprite2D.new()
		arbol.texture = textura
		arbol.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		arbol.position = Vector2(x, -22.0)
		capa.add_child(arbol)
		x += ARBOL_SEPARACION


func _on_caja_choco() -> void:
	if not is_active:
		return
	presion = maxf(0.0, presion - CAJA_DANO)
	_hud_nacozari.set_presion(presion)
	AudioManager.play_sfx("golpe", -4.0)


func _on_pausa() -> void:
	_menu_pausa.toggle()


func _on_win() -> void:
	_vivo = false
	_runner.puede_moverse = false
	GameManager.set_flag("is_nacozari_saved", true)
	AudioManager.play_sfx("victoria", -4.0)
	_hud_nacozari.mostrar_resultado(
		"NACOZARI SE SALVÓ",
		(
			"Jesús García y José Romero sacaron el tren del pueblo.\n"
			+ "La caldera estalló antes de llegar a terreno plano y Jesús murió.\n"
			+ "Tú solo alcanzaste a verlo desde el camino.\n\n"
			+ "El Seís · 7 de noviembre de 1907"
		),
		true
	)


func _on_lose() -> void:
	_vivo = false
	_runner.puede_moverse = false
	if _fallo_por_presion:
		_hud_nacozari.mostrar_resultado(
			"EL FUEGO ALCANZÓ LA DINAMITA",
			(
				"La locomotora se quedó sin presión y el incendio llegó a los vagones.\n"
				+ "Aviva el fogón (E o PALEA) antes de que la presión llegue a cero."
			),
			false
		)


func _reintentar() -> void:
	SceneTransition.change_scene(SCENE_PATH)


func _volver_al_mapa() -> void:
	SceneTransition.change_scene(OVERWORLD_PATH, SPAWN_REGRESO)
