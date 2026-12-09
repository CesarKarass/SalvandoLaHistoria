extends Node2D
## Comprueba que el Nivel 4 (persecución a caballo) se abra desde el mapa, que
## el jinete, el tren y las válvulas estén dentro del mundo de 7200 px y que la
## cámara siga al jinete con zoom entero 2.

const LEVEL_PATH: String = "res://escenas/niveles/nivel_04_nacozari/nivel_04_nacozari_n4.tscn"
const MAP_PATH: String = "res://escenas/mapa_general/mapa_general.tscn"
const LIMITES := Rect2(0, 0, 12000, 270)


func _ready() -> void:
	_run()


func _wait_frames(count: int = 3) -> void:
	for _index: int in range(count):
		await get_tree().process_frame


func _dentro(punto: Vector2) -> bool:
	return LIMITES.has_point(punto)


func _run() -> void:
	var results: Array[String] = []

	var map_root: Node2D = (load(MAP_PATH) as PackedScene).instantiate() as Node2D
	add_child(map_root)
	await _wait_frames()
	var marcador := map_root.find_child("Marcador_nivel_4", true, false) as MarcadorNivel
	var return_marker := map_root.get_node_or_null(
		"PuntosDeAparicion/AparicionDesdeNivel4"
	) as Marker2D
	results.append("marcador_nacozari=" + str(marcador != null and marcador.ficha != null
			and marcador.ficha.escena == LEVEL_PATH))
	results.append("marcador_de_regreso=" + str(return_marker != null))
	map_root.queue_free()
	await _wait_frames(2)

	var level := (load(LEVEL_PATH) as PackedScene).instantiate() as NacozariLevel
	add_child(level)
	await _wait_frames()

	var spawn := level.get_node_or_null("PuntosDeAparicion/AparicionInicial") as Marker2D
	var runner := level.get_node_or_null("PlayerSideRunner") as SideRunner
	var cam := level.get_node_or_null("Camera2D") as Camera2D
	var tren := level.get_node_or_null("Tren") as Node2D
	var palanca := level.get_node_or_null("Palanca") as PalancaDesvio

	results.append("spawn=" + str(spawn != null and _dentro(spawn.global_position)))
	results.append("jinete=" + str(runner != null and runner is CharacterBody2D
			and runner.get_node_or_null("Caballo") != null
			and runner.get_node_or_null("Jinete") != null))
	results.append("runner_en_mundo=" + str(runner != null and _dentro(runner.global_position)))
	results.append("zoom_entero=" + str(cam != null and cam.zoom == Vector2(2, 2)))
	results.append("tren_en_mundo=" + str(tren != null and _dentro(tren.global_position)))
	results.append("palanca_en_mundo=" + str(palanca != null and _dentro(palanca.global_position)))

	var valvulas_dentro: bool = true
	for nombre: String in ["Valvula1", "Valvula2", "Valvula3"]:
		var valvula := level.get_node_or_null(nombre) as Area2D
		if valvula == null or not _dentro(valvula.global_position):
			valvulas_dentro = false
	results.append("valvulas_en_mundo=" + str(valvulas_dentro))

	# La cámara sigue al jinete.
	if runner != null and cam != null:
		runner.global_position.x += 240.0
		level._process(0.01)
	await _wait_frames(1)
	results.append("camara_sigue=" + str(cam != null and runner != null
			and absf(cam.global_position.x - runner.global_position.x) < 2.0))

	var fallos: int = 0
	for linea: String in results:
		print(linea)
		if linea.ends_with("=false"):
			fallos += 1
	print("TEST_DONE" if fallos == 0 else "TEST_FAILED")
	get_tree().quit(1 if fallos > 0 else 0)
