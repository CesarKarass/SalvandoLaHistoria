extends Node
## Prueba estructural y de rutas del Nivel 4: carga, válvulas, derrota y victoria.
## Ejecuta: godot --headless --path <proyecto> res://pruebas/prueba_nivel4_nacozari.tscn

const LEVEL_SCENE: PackedScene = preload("res://escenas/niveles/nivel_04_nacozari/nivel_04_nacozari.tscn")

func _ready() -> void:
	_run()

func _esperar_frames(count: int = 2) -> void:
	for _index: int in range(count):
		await get_tree().process_frame

func _run() -> void:
	var results: Array[String] = []
	GameManager.set_flag("is_nacozari_saved", false)
	var level := LEVEL_SCENE.instantiate() as NacozariLevel
	add_child(level)
	await _esperar_frames(3)

	var runner: SideRunner = level.get_node_or_null("PlayerSideRunner") as SideRunner
	var valve_container: Node2D = level.get_node_or_null("Valvulas") as Node2D
	var road: NacozariDirtRoad = level.get_node_or_null("CaminoTierra") as NacozariDirtRoad
	var camera: Camera2D = level.get_node_or_null("Camera2D") as Camera2D
	results.append("jinete_montado=" + str(runner != null and SideRunner.MOUNTED_HORSE))
	results.append("una_sola_via_y_camino_de_tierra=" + str(road != null
			and level.get_node_or_null("ViaSuperior") != null
			and level.get_node_or_null("ViaInferior") == null))
	results.append("tres_valvulas=" + str(valve_container != null and valve_container.get_child_count() == 3))
	var rear_valve: Node2D
	var middle_valve: Node2D
	var front_valve: Node2D
	if valve_container != null:
		rear_valve = valve_container.get_node_or_null("ValvulaPosterior") as Node2D
		middle_valve = valve_container.get_node_or_null("ValvulaCentral") as Node2D
		front_valve = valve_container.get_node_or_null("ValvulaDelantera") as Node2D
	var valves_interleaved: bool = rear_valve != null and middle_valve != null and front_valve != null \
			and is_equal_approx(rear_valve.position.y, 108.0) \
			and is_equal_approx(middle_valve.position.y, 86.0) \
			and is_equal_approx(front_valve.position.y, 108.0)
	results.append("valvulas_altas_e_intercaladas=" + str(valves_interleaved))
	results.append("sin_temporizador=" + str(not level.use_timer))
	results.append("zoom_entero=" + str(camera != null and camera.zoom == Vector2(2, 2)))
	results.append("hud_nacozari=" + str(level.get_node_or_null("HUD_Nacozari/Capa") is NacozariHUD))
	results.append("spawner_obstaculos=" + str(level.get_node_or_null("ObstacleSpawner") is Timer))

	level.iniciar_recorrido()
	await _esperar_frames(2)
	var first_valve: SteamValve = valve_container.get_child(0) as SteamValve
	var pressure_before: float = level.boiler_pressure
	first_valve.receive_shot()
	results.append("valvula_libera_18=" + str(is_equal_approx(level.boiler_pressure, pressure_before - 18.0)))
	results.append("valvula_siguiente_activa=" + str(level._active_valve_index == 1))

	# Ruta de derrota: la presión alcanza 100 antes de salir de la zona poblada.
	level.boiler_pressure = 99.9
	level.route_progress = 34.0
	level._process(0.1)
	results.append("derrota_por_sobrepresion_en_zona_urbana=" + str(not level.is_active))
	level.queue_free()
	await _esperar_frames(2)

	# Una presión crítica en el patio no debe terminar el evento antes de
	# entrar a la franja urbana; el mismo valor sí derrota dentro de ella.
	var yard_level := LEVEL_SCENE.instantiate() as NacozariLevel
	add_child(yard_level)
	await _esperar_frames(3)
	yard_level.iniciar_recorrido()
	yard_level.boiler_pressure = 100.0
	yard_level.route_progress = 20.0
	yard_level._process(0.1)
	results.append("presion_critica_en_patio_no_derrota=" + str(yard_level.is_active))
	yard_level.queue_free()
	await _esperar_frames(2)

	# Ruta de victoria: llegar al 100 % con presión inferior a 100.
	var winning_level := LEVEL_SCENE.instantiate() as NacozariLevel
	add_child(winning_level)
	await _esperar_frames(3)
	winning_level.iniciar_recorrido()
	winning_level.boiler_pressure = 45.0
	winning_level.route_progress = 99.9
	winning_level._process(0.1)
	results.append("victoria_por_llegar_a_el_seis=" + str(not winning_level.is_active))
	results.append("bandera_nacozari=" + str(GameManager.get_flag("is_nacozari_saved")))
	for line: String in results:
		print("TEST: ", line)
	print("TEST_DONE")
	get_tree().quit()
