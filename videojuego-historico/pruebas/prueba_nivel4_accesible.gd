extends Node2D
## Comprueba la entrada desde el mapa general y que los puntos del Nivel 4
## reconstruido (aparición, palanca, obstáculos, válvulas y salida) estén
## dentro del mapa y en la capa de interacción correcta.
## Ejecuta: godot --headless --path <proyecto> res://pruebas/prueba_nivel4_accesible.tscn

const LEVEL_PATH: String = "res://escenas/niveles/nivel_04_nacozari/nivel_04_nacozari_n4.tscn"
const MAP_PATH: String = "res://escenas/mapa_general/mapa_general.tscn"
const LIMITES := Rect2(0, 0, 800, 600)
const CAPA_INTERACCION: int = 4


func _ready() -> void:
	_run()


func _wait_frames(count: int = 3) -> void:
	for _index: int in range(count):
		await get_tree().process_frame


func _dentro(punto: Vector2) -> bool:
	return LIMITES.has_point(punto)


func _run() -> void:
	var results: Array[String] = []

	# Entrada desde el mapa y punto de regreso.
	var map_root: Node2D = (load(MAP_PATH) as PackedScene).instantiate() as Node2D
	add_child(map_root)
	await _wait_frames()
	var marcador := map_root.find_child("Marcador_nivel_4", true, false) as MarcadorNivel
	var return_marker := map_root.get_node_or_null("PuntosDeAparicion/AparicionDesdeNivel4") as Marker2D
	results.append("marcador_nacozari=" + str(marcador != null and marcador.ficha != null
			and marcador.ficha.escena == LEVEL_PATH))
	results.append("marcador_de_regreso=" + str(return_marker != null))
	map_root.queue_free()
	await _wait_frames(2)

	# Escena reconstruida.
	var level := (load(LEVEL_PATH) as PackedScene).instantiate() as NacozariLevel
	add_child(level)
	await _wait_frames()

	var spawn := level.get_node_or_null("PuntosDeAparicion/AparicionInicial") as Marker2D
	var salida := level.get_node_or_null("SalidaElSeis") as Area2D
	var palanca := level.get_node_or_null("PalancaDesvio") as PalancaDesvio
	var jugador: Node = get_tree().get_first_node_in_group("player")
	var cam: Camera2D = jugador.get_node_or_null("Camera2D") as Camera2D if jugador != null else null

	results.append("spawn=" + str(spawn != null and _dentro(spawn.global_position)))
	results.append("jugador_cenital=" + str(jugador != null
			and jugador is CharacterBody2D
			and jugador.get_node_or_null("AnimatedSprite2D") != null))
	results.append("zoom_entero=" + str(cam != null and cam.zoom == Vector2(2, 2)))
	results.append("camara_limitada=" + str(cam != null
			and cam.limit_left == 0 and cam.limit_top == 0
			and cam.limit_right == 800 and cam.limit_bottom == 600))

	# Salida y palanca dentro del mapa y en la capa que detecta el jugador.
	results.append("salida_dentro=" + str(salida != null and _dentro(salida.global_position)
			and salida.get_node_or_null("CollisionShape2D") != null))
	results.append("palanca_dentro=" + str(palanca != null and _dentro(palanca.global_position)))
	results.append("palanca_capa_interaccion=" + str(palanca != null
			and palanca.collision_layer == CAPA_INTERACCION))

	# Obstáculos: dentro del mapa, en la vía de desvío y con colisión.
	var obstaculos: Node = level.get_node_or_null("Obstaculos")
	var obstaculos_ok: bool = obstaculos != null and obstaculos.get_child_count() >= 2
	if obstaculos_ok:
		for hijo: Node in obstaculos.get_children():
			var obstaculo := hijo as ObstaculoVia
			if obstaculo == null or not _dentro(obstaculo.global_position):
				obstaculos_ok = false
				break
			if obstaculo.get_node_or_null("CollisionShape2D") == null:
				obstaculos_ok = false
				break
			if obstaculo.ruta == "desvio" and obstaculo.collision_layer != CAPA_INTERACCION:
				obstaculos_ok = false
				break
	results.append("obstaculos_dentro_y_capa=" + str(obstaculos_ok))

	# Válvulas dentro del mapa y en la capa de interacción.
	var valvulas: Node = level.get_node_or_null("Valvulas")
	var valvulas_ok: bool = valvulas != null and valvulas.get_child_count() == 3
	if valvulas_ok:
		for hijo: Node in valvulas.get_children():
			var valvula := hijo as ValvulaPresion
			if valvula == null or not _dentro(valvula.global_position):
				valvulas_ok = false
				break
			if valvula.collision_layer != CAPA_INTERACCION:
				valvulas_ok = false
				break
	results.append("valvulas_dentro_y_capa=" + str(valvulas_ok))

	# Las dos rutas quedan dentro del mapa.
	var rutas_ok := true
	for nombre: String in ["ViaPrincipal", "ViaDesvio"]:
		var ruta := level.get_node_or_null(nombre) as Path2D
		if ruta == null or ruta.curve == null or ruta.curve.point_count < 2:
			rutas_ok = false
			continue
		for i: int in ruta.curve.point_count:
			if not _dentro(ruta.curve.get_point_position(i)):
				rutas_ok = false
	results.append("rutas_dentro_del_mapa=" + str(rutas_ok))

	for line: String in results:
		print("TEST: ", line)
	print("TEST_DONE")
	level.queue_free()
	await _wait_frames(2)
	get_tree().quit()
