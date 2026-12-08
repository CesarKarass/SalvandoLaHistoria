class_name NacozariLevel
extends EventBase
## Nivel 4: La locomotora en llamas — La Gesta de Nacozari (1907).
## El jugador no apaga el fuego: libera presión disparando a tres válvulas
## mientras cabalga por el camino de tierra y esquiva obstáculos.

const SCENE_PATH: String = "res://escenas/niveles/nivel_04_nacozari/nivel_04_nacozari.tscn"
const OVERWORLD_PATH: String = "res://escenas/mapa_general/mapa_general.tscn"
const OBSTACLE_SCENE: PackedScene = preload("res://escenas/niveles/nivel_04_nacozari/obstaculo_nacozari.tscn")
const PROJECTILE_SCENE: PackedScene = preload("res://escenas/niveles/nivel_04_nacozari/proyectil_nacozari.tscn")

const ROUTE_DURATION: float = 58.0
const URBAN_ZONE_START: float = 34.0
const URBAN_ZONE_END: float = 74.0
const INITIAL_PRESSURE: float = 28.0
const PRESSURE_GAIN_PER_SECOND: float = 4.2
const PRESSURE_RELEASE_PER_HIT: float = 18.0
const OBSTACLE_PRESSURE_PENALTY: float = 12.0
const VALVE_WINDOW: float = 4.0
const OBSTACLE_INTERVAL: float = 2.55
const OBSTACLE_SPAWN_X: float = 515.0
const OBSTACLE_LANE_Y: float = 246.0

@onready var _runner: SideRunner = $PlayerSideRunner
@onready var _valves: Node2D = $Valvulas
@onready var _obstacles: Node2D = $Obstaculos
@onready var _projectiles: Node2D = $Proyectiles
@onready var _obstacle_timer: Timer = $ObstacleSpawner
@onready var _nacozari_hud: NacozariHUD = $HUD_Nacozari/Capa
@onready var _camera: Camera2D = $Camera2D
@onready var _parallax: ParallaxBackground = $ParallaxBackground
@onready var _train_track: Node2D = $ViaSuperior
@onready var _dirt_road: NacozariDirtRoad = $CaminoTierra
@onready var _pause_menu: PauseMenu = $MenuPausa

var route_progress: float = 0.0
var boiler_pressure: float = INITIAL_PRESSURE
var elapsed: float = 0.0
var is_started: bool = false
var _active_valve_index: int = -1
var _next_valve_index: int = 0
var _valve_elapsed: float = 0.0
var _damage_cooldown: float = 0.0
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()
var _valve_nodes: Array[SteamValve] = []

func _ready() -> void:
	# EventBase aporta la gestión común del evento; el nivel lateral no usa
	# cuenta atrás, porque la presión de caldera es su condición de derrota.
	super._ready()
	_rng.randomize()
	_camera.zoom = Vector2(2.0, 2.0)
	_camera.global_position = Vector2(240.0, 135.0)
	_camera.enabled = true
	_runner.set_input_enabled(false)
	_runner.valve_shot_requested.connect(_shoot_active_valve)
	_runner.obstacle_shot_requested.connect(_shoot_obstacle)
	for child: Node in _valves.get_children():
		var valve := child as SteamValve
		if valve == null:
			continue
		_valve_nodes.append(valve)
		valve.hit.connect(_on_valve_hit.bind(valve))
	_obstacle_timer.wait_time = OBSTACLE_INTERVAL
	_obstacle_timer.timeout.connect(_spawn_obstacle)
	_nacozari_hud.start_requested.connect(iniciar_recorrido)
	_nacozari_hud.retry_requested.connect(_retry_level)
	_nacozari_hud.return_requested.connect(_return_to_overworld)
	_nacozari_hud.pause_requested.connect(_pause_menu.toggle)
	_update_hud()

func _process(delta: float) -> void:
	super._process(delta)
	if not is_started or not is_active or get_tree().paused:
		return
	elapsed += delta
	route_progress = minf(100.0, route_progress + delta * 100.0 / ROUTE_DURATION)
	boiler_pressure = minf(100.0, boiler_pressure + PRESSURE_GAIN_PER_SECOND * delta)
	_valve_elapsed += delta
	_damage_cooldown = maxf(0.0, _damage_cooldown - delta)
	if _valve_elapsed >= VALVE_WINDOW and _active_valve_index >= 0:
		_valve_nodes[_active_valve_index].set_active(false)
		_active_valve_index = -1
		_valve_elapsed = 0.0
		_activate_next_valve()
	elif _active_valve_index == -1:
		_activate_next_valve()
	if _parallax != null:
		_parallax.scroll_offset.x = fposmod(elapsed * 10.0, 480.0)
	# La sobrepresión provoca la derrota si alcanza el límite dentro del
	# perímetro urbano. Fuera de esa franja, se permite continuar hasta
	# El Seis; para ganar, la presión debe seguir por debajo de 100.
	if boiler_pressure >= 100.0 and route_progress >= URBAN_ZONE_START \
			and route_progress < URBAN_ZONE_END:
		lose()
		return
	if route_progress >= 100.0:
		if boiler_pressure < 100.0:
			win()
		else:
			lose()
		return
	_update_hud()

func iniciar_recorrido() -> void:
	if is_started or not is_active:
		return
	AudioManager.play_sfx("relincho_caballo", -2.0)
	AudioManager.play_sfx("silbato_tren", -10.0)
	is_started = true
	_runner.set_input_enabled(true)
	_train_track.call("set_running", true)
	_dirt_road.set_running(true)
	_obstacle_timer.start()
	_nacozari_hud.hide_intro()
	_nacozari_hud.show_message("¡Cabalga! Dispara a la válvula que brilla en la locomotora.", 3.5)
	_activate_next_valve()

func _activate_next_valve() -> void:
	if _valve_nodes.is_empty() or _active_valve_index >= 0:
		return
	for attempt: int in _valve_nodes.size():
		var candidate: int = (_next_valve_index + attempt) % _valve_nodes.size()
		if _valve_nodes[candidate].set_active(true):
			_active_valve_index = candidate
			_next_valve_index = (candidate + 1) % _valve_nodes.size()
			_valve_elapsed = 0.0
			return

func _shoot_active_valve() -> void:
	if not is_started or not is_active or _active_valve_index < 0:
		return
	var target: SteamValve = _valve_nodes[_active_valve_index]
	_create_projectile(_runner.global_position + Vector2(26.0, -40.0),
			target.global_position, 2)

func _shoot_obstacle() -> void:
	if not is_started or not is_active:
		return
	# El disparo sale de la mano y desciende hacia la altura de los obstáculos.
	_create_projectile(_runner.global_position + Vector2(26.0, -40.0),
			_runner.global_position + Vector2(480.0, -13.0), 4)

func _create_projectile(origin: Vector2, target: Vector2, target_mask: int) -> void:
	var projectile := PROJECTILE_SCENE.instantiate() as Area2D
	if projectile == null:
		return
	_projectiles.add_child(projectile)
	projectile.global_position = origin
	projectile.call("launch", target, target_mask)

func _spawn_obstacle() -> void:
	if not is_started or not is_active:
		return
	var obstacle := OBSTACLE_SCENE.instantiate() as NacozariObstacle
	if obstacle == null:
		return
	var kinds: Array[String] = ["barril", "caja", "durmiente"]
	obstacle.obstacle_type = kinds[_rng.randi_range(0, kinds.size() - 1)]
	obstacle.travel_speed = _rng.randf_range(90.0, 120.0)
	obstacle.position = Vector2(OBSTACLE_SPAWN_X, OBSTACLE_LANE_Y)
	_obstacles.add_child(obstacle)
	obstacle.collided_with_runner.connect(_on_obstacle_collision)

func _on_obstacle_collision() -> void:
	if _damage_cooldown > 0.0 or not is_active:
		return
	AudioManager.play_sfx("impacto_obstaculo", -1.0)
	_damage_cooldown = 0.8
	boiler_pressure = minf(100.0, boiler_pressure + OBSTACLE_PRESSURE_PENALTY)
	_runner.apply_hit_flash()
	_nacozari_hud.show_message("¡El obstáculo te golpeó! La caldera perdió estabilidad.", 2.0)
	_update_hud()

func _on_valve_hit(valve: SteamValve) -> void:
	AudioManager.play_sfx("valvula_vapor", -2.0)
	boiler_pressure = maxf(0.0, boiler_pressure - PRESSURE_RELEASE_PER_HIT)
	_active_valve_index = -1
	_valve_elapsed = 0.0
	var valve_label: String = _valve_name(valve)
	_nacozari_hud.show_message("¡Vapor liberado! -18 de presión en la válvula " + valve_label + ".", 2.0)
	_activate_next_valve()
	_update_hud()

func _valve_name(valve: SteamValve) -> String:
	if valve.name == "ValvulaPosterior":
		return "posterior"
	if valve.name == "ValvulaCentral":
		return "central"
	return "delantera"

func _update_hud() -> void:
	if _nacozari_hud == null:
		return
	var current_name: String = "ESPERANDO"
	if _active_valve_index >= 0 and _active_valve_index < _valve_nodes.size():
		current_name = _valve_name(_valve_nodes[_active_valve_index]).to_upper()
	_nacozari_hud.update_state(route_progress, boiler_pressure, current_name)

func _on_win() -> void:
	_runner.set_input_enabled(false)
	_obstacle_timer.stop()
	for valve: SteamValve in _valve_nodes:
		valve.set_active(false)
	GameManager.set_flag("is_nacozari_saved", true)
	_nacozari_hud.show_result(true, "¡NACOZARI ESTÁ A SALVO!",
			"El tren cruzó el límite del pueblo.\nJosé Romero pudo saltar antes de la explosión.")

func _on_lose() -> void:
	_runner.set_input_enabled(false)
	_obstacle_timer.stop()
	for valve: SteamValve in _valve_nodes:
		valve.set_active(false)
	var result_title: String = "¡LA CALDERA REVENTÓ!"
	var result_body: String = "La presión llegó al límite\ndentro de la zona urbana."
	if route_progress >= URBAN_ZONE_END:
		result_title = "¡NO SE ALCANZÓ EL SEIS!"
		result_body = "El tren salió del caserío, pero la presión\nno se estabilizó antes de El Seis."
	_nacozari_hud.show_result(false, result_title, result_body)

func _retry_level() -> void:
	SceneTransition.change_scene(SCENE_PATH)

func _return_to_overworld() -> void:
	SceneTransition.change_scene(OVERWORLD_PATH, "AparicionDesdeNivel4")
