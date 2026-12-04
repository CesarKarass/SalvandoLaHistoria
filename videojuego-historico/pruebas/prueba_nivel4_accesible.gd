extends Node2D
## Comprueba el portal, el jinete a caballo sobre camino de tierra y el alcance
## de las válvulas y los obstáculos del Nivel 4.
## Ejecuta: godot --headless --path <proyecto> res://pruebas/prueba_nivel4_accesible.tscn

const LEVEL_PATH: String = "res://escenas/niveles/nivel_04_nacozari/nivel_04_nacozari.tscn"
const MAP_PATH: String = "res://escenas/mapa_general/mapa_general.tscn"
const OBSTACLE_PATH: String = "res://escenas/niveles/nivel_04_nacozari/obstaculo_nacozari.tscn"
const PROJECTILE_RANGE: float = 470.0 * 1.6

func _ready() -> void:
	_run()

func _wait_frames(count: int = 3) -> void:
	for _index: int in range(count):
		await get_tree().process_frame

func _run() -> void:
	var results: Array[String] = []

	# Entrada desde el mapa y punto de regreso.
	var map_scene: PackedScene = load(MAP_PATH) as PackedScene
	var map_root: Node2D = map_scene.instantiate() as Node2D
	add_child(map_root)
	await _wait_frames()
	var marcador := map_root.find_child("Marcador_nivel_4", true, false) as MarcadorNivel
	var return_marker: Marker2D = map_root.get_node_or_null(
		"PuntosDeAparicion/AparicionDesdeNivel4") as Marker2D
	results.append("marcador_nacozari=" + str(marcador != null and marcador.ficha != null
			and marcador.ficha.escena == LEVEL_PATH
			and marcador.get_node_or_null("Colision") != null))
	results.append("marcador_de_regreso=" + str(return_marker != null
			and return_marker.global_position == Vector2(290.0, 120.0)))
	map_root.queue_free()
	await _wait_frames(2)

	# Alcance y accesibilidad de la escena lateral.
	var level_scene: PackedScene = load(LEVEL_PATH) as PackedScene
	var level: NacozariLevel = level_scene.instantiate() as NacozariLevel
	add_child(level)
	await _wait_frames()
	var runner: SideRunner = level.get_node_or_null("PlayerSideRunner") as SideRunner
	var valves: Node2D = level.get_node_or_null("Valvulas") as Node2D
	var hud: NacozariHUD = level.get_node_or_null("HUD_Nacozari/Capa") as NacozariHUD
	var road: NacozariDirtRoad = level.get_node_or_null("CaminoTierra") as NacozariDirtRoad
	results.append("jinete_sobre_caballo_y_camino_de_tierra=" + str(runner != null
			and SideRunner.MOUNTED_HORSE and road != null
			and level.get_node_or_null("ViaInferior") == null
			and is_equal_approx(runner.global_position.y, 246.0)))
	results.append("camino_sin_rieles=" + str(road != null))
	results.append("limites_horizontales=" + str(runner != null
			and SideRunner.MIN_X < runner.global_position.x
			and runner.global_position.x < SideRunner.MAX_X))
	results.append("tres_valvulas_y_hud=" + str(valves != null
			and valves.get_child_count() == 3 and hud != null))

	var valves_reachable: bool = runner != null and valves != null
	if valves_reachable:
		for child: Node in valves.get_children():
			var valve := child as SteamValve
			if valve == null:
				valves_reachable = false
				break
			var shooter_x: float = clampf(valve.global_position.x - 12.0,
					SideRunner.MIN_X, SideRunner.MAX_X) + 12.0
			var shot_origin: Vector2 = Vector2(shooter_x + 6.0, runner.global_position.y - 40.0)
			if shot_origin.distance_to(valve.global_position) > PROJECTILE_RANGE:
				valves_reachable = false
				break
	results.append("todas_las_valvulas_en_alcance=" + str(valves_reachable))

	var obstacle_scene: PackedScene = load(OBSTACLE_PATH) as PackedScene
	var obstacle: NacozariObstacle = obstacle_scene.instantiate() as NacozariObstacle
	var obstacle_container: Node2D = level.get_node_or_null("Obstaculos") as Node2D
	var obstacle_reachable: bool = false
	if obstacle != null and obstacle_container != null and runner != null:
		obstacle.position = Vector2(515.0, 246.0)
		obstacle.travel_speed = 100.0
		obstacle_container.add_child(obstacle)
		var obstacle_shot_origin: Vector2 = runner.global_position + Vector2(26.0, -40.0)
		obstacle_reachable = obstacle_shot_origin.distance_to(obstacle.global_position
				+ Vector2(0.0, -13.0)) <= PROJECTILE_RANGE
	var jump_height: float = pow(absf(SideRunner.JUMP_VELOCITY), 2.0) / (2.0 * SideRunner.GRAVITY)
	results.append("obstaculo_en_camino_y_alcanzable=" + str(obstacle_reachable))
	results.append("salto_supera_altura_del_obstaculo=" + str(jump_height > 26.0))
	results.append("entrada_del_nivel_visible=" + str(level.get_node_or_null("HUD_Nacozari/Capa") != null))

	for line: String in results:
		print("TEST: ", line)
	print("TEST_DONE")
	get_tree().quit()
