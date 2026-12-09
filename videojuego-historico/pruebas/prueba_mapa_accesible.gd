extends Node2D
## Prueba de accesibilidad del mapa general de México (plan maestro, paso 3).
## Instancia el mapa y el recuadro del Bajío y comprueba: jugador dentro del
## pergamino, cámara limitada, sellos en su sitio, destinos alcanzables a pie
## (sin muros interiores) y el regreso del Bajío al mapa grande.
## Ejecuta: godot --headless --path <proyecto> res://pruebas/prueba_mapa_accesible.tscn

const MAPA := "res://escenas/mapa_general/mapa_general.tscn"
const BAJIO := "res://escenas/mapa_general/mapa_bajio.tscn"
const TAMANO := Vector2(960.0, 544.0)


func _ready() -> void:
	_run()


func _dentro(p: Vector2) -> bool:
	return p.x >= 0.0 and p.y >= 0.0 and p.x <= TAMANO.x and p.y <= TAMANO.y


func _probar_mapa(ruta: String, esperados: int, es_inset: bool) -> Array[String]:
	var results: Array[String] = []
	var mapa := (load(ruta) as PackedScene).instantiate() as MapaMexico
	add_child(mapa)
	await get_tree().process_frame

	var jugador := mapa.get_node_or_null("Jugador") as Node2D
	var cam: Camera2D = null
	if jugador != null:
		cam = jugador.get_node_or_null("Camera2D") as Camera2D
	results.append("jugador_dentro=" + str(jugador != null and _dentro(jugador.position)))
	results.append("camara_limitada=" + str(cam != null
			and cam.limit_right == int(TAMANO.x) and cam.limit_bottom == int(TAMANO.y)))

	var capa := mapa.get_node_or_null("CapaMarcadores") as Node2D
	results.append("sellos=" + str(capa != null and capa.get_child_count() == esperados))

	var todos_en_sitio: bool = capa != null
	var todos_alcanzables: bool = capa != null
	if capa != null and jugador != null:
		for hijo: Node in capa.get_children():
			var marcador := hijo as MarcadorNivel
			if marcador == null or marcador.ficha == null:
				todos_en_sitio = false
				continue
			if not _dentro(marcador.position):
				todos_en_sitio = false
			if marcador.position.distance_to(jugador.position) > 500.0:
				todos_alcanzables = false
	results.append("sellos_en_sitio=" + str(todos_en_sitio))
	results.append("sellos_alcanzables=" + str(todos_alcanzables))
	results.append("es_inset=" + str(mapa.es_inset == es_inset))
	# La ficha es interfaz: debe ir en una CanvasLayer. Colgada del mapa (Node2D) se
	# dibuja en coordenadas del mundo, fuera de la cámara, y el juego parece trabado.
	var ficha_mapa := mapa.find_child("FichaLugar", true, false) as FichaLugar
	results.append("ficha_en_capa_de_interfaz=" + str(_en_canvas_layer(ficha_mapa)))

	if not es_inset:
		# La ficha se abre al pisar un sello y deja viajar sólo si toca.
		var ficha_ui := mapa.find_child("FichaLugar", true, false) as FichaLugar
		var marcador := capa.get_node_or_null("Marcador_nivel_2") as MarcadorNivel
		if ficha_ui != null and marcador != null:
			marcador.ficha_tocada.emit(marcador.ficha, marcador)
			var boton := ficha_ui.find_child("BotonViajar", true, false) as Button
			results.append("ficha_se_abre=" + str(ficha_ui.visible))
			results.append("ficha_bloqueada_no_viaja=" + str(boton != null and boton.disabled))
			ficha_ui.ocultar()
			# El Congreso es el tercer destino: lo abre haber salvado Nacozari.
			GameManager.set_flag("is_nacozari_saved")
			marcador.ficha_tocada.emit(marcador.ficha, marcador)
			results.append("ficha_abierta_viaja=" + str(boton != null and not boton.disabled))
			ficha_ui.ocultar()
			GameManager.reset_progress()

		var spawns: Array[String] = [
			"AparicionInicial", "AparicionDesdeNivel1", "AparicionDesdeNivel2",
			"AparicionDesdeNivel3", "AparicionDesdeNivel4", "AparicionDesdeNivel5",
			"AparicionDesdeBajio",
		]
		var faltan: Array[String] = []
		for nombre: String in spawns:
			if mapa.get_node_or_null("PuntosDeAparicion/" + nombre) == null:
				faltan.append(nombre)
		results.append("spawns_completos=" + str(faltan.is_empty()))
	else:
		var volver := mapa.get_node_or_null("Volver") as EventEntry
		results.append("volver_al_mapa=" + str(volver != null
				and volver.scene_path == MAPA and volver.spawn_id == "AparicionDesdeBajio"))

	mapa.queue_free()
	await get_tree().process_frame
	return results


func _run() -> void:
	GameManager.reset_progress()
	var results: Array[String] = []
	results.append_array(await _probar_mapa(MAPA, 4, false))
	results.append_array(await _probar_mapa(BAJIO, 2, true))
	for linea: String in results:
		print("TEST: ", linea)
	print("TEST_DONE")
	get_tree().quit()


func _en_canvas_layer(nodo: Node) -> bool:
	if nodo == null:
		return false
	var padre := nodo.get_parent()
	while padre != null:
		if padre is CanvasLayer:
			return true
		if padre is Node2D:
			return false
		padre = padre.get_parent()
	return false
