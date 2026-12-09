extends Node2D
## Recorrido de todo el juego: revisa lo que ninguna prueba de un solo nivel ve.
##   1) Cada viaje lleva a una escena que existe y a un punto de aparición que
##      existe (fichas del mapa, salidas EventEntry y regresos de cada nivel).
##   2) En cada escena jugable, todo lo interactuable está en la capa 3 (el
##      jugador sólo detecta esa capa) y el jugador no aparece dentro de un muro.
##   3) En los mapas, ningún punto de aparición cae encima de un sello (si no,
##      la ficha se abre sola al llegar) y el mapa grande no deja al jugador en
##      el mar.
##   4) En cada nivel cenital, todo lo interactuable se alcanza a pie desde la
##      aparición (cuadrícula de 8 px con los muros engordados con el radio del
##      jugador, como prueba_niveles_nuevos_accesibles).
## Ejecuta: godot --headless --path <proyecto> res://pruebas/prueba_recorrido_juego.tscn

const MAPA := "res://escenas/mapa_general/mapa_general.tscn"
const BAJIO := "res://escenas/mapa_general/mapa_bajio.tscn"
const ARTE_MAPA := "res://arte/mapa/mapa_mexico.png"
const NIVELES: Array[String] = [
	"res://escenas/niveles/nivel_01_plaza_dolores/nivel_01_plaza_dolores.tscn",
	"res://escenas/niveles/nivel_02_congreso_1857/nivel_02_congreso_1857.tscn",
	"res://escenas/niveles/nivel_03_alhondiga_granaditas/nivel_03_alhondiga_granaditas.tscn",
	"res://escenas/niveles/nivel_04_nacozari/nivel_04_nacozari_n4.tscn",
	"res://escenas/niveles/nivel_05_convergencia/nivel_05_convergencia.tscn",
]
## Regresos al mapa que hacen los scripts de nivel con change_scene().
const REGRESOS: Array[String] = [
	"AparicionDesdeNivel1",
	"AparicionDesdeNivel2",
	"AparicionDesdeNivel3",
	"AparicionDesdeNivel4",
	"AparicionDesdeNivel5",
	"AparicionDesdeBajio",
]
const CAPA_INTERACCION := 4
## Niveles cuyo arte provisional ya se dibuja (herramientas/generar_arte_provisional.gd).
const CON_ARTE: Array[String] = [
	"nivel_02_congreso_1857",
	"nivel_03_alhondiga_granaditas",
	"nivel_05_convergencia",
]
const CAPA_MUROS := 2
const RADIO_JUGADOR := 10.0
const CELDA := 8.0
const RADIO_INTERACCION := 36.0

var _r: Array[String] = []
var _spawns: Dictionary = {}


func _ready() -> void:
	_run()


func _ok(nombre: String, valor: bool, detalle: Array[String] = []) -> void:
	_r.append("%s=%s" % [nombre, str(valor)])
	if not valor and not detalle.is_empty():
		_r.append("%s_detalle=%s" % [nombre, ", ".join(detalle)])


func _run() -> void:
	GameManager.reset_progress()
	Inventory.clear()
	for ruta: String in [MAPA, BAJIO] + NIVELES:
		_spawns[ruta] = _nombres_de_spawns(ruta)

	await _revisar_viajes()
	for ruta: String in [MAPA, BAJIO] + NIVELES:
		await _revisar_escena(ruta)
	await _revisar_mapas()

	GameManager.reset_progress()
	Inventory.clear()
	for linea: String in _r:
		print("TEST: ", linea)
	print("TEST_DONE")
	get_tree().quit()


func _nombres_de_spawns(ruta: String) -> Array[String]:
	var nombres: Array[String] = []
	var escena := (load(ruta) as PackedScene).instantiate()
	var puntos := escena.get_node_or_null("PuntosDeAparicion")
	if puntos != null:
		for hijo: Node in puntos.get_children():
			nombres.append(String(hijo.name))
	escena.free()
	return nombres


func _destino_valido(escena: String, spawn: String) -> bool:
	if not ResourceLoader.exists(escena):
		return false
	if spawn.is_empty():
		return true
	if not _spawns.has(escena):
		_spawns[escena] = _nombres_de_spawns(escena)
	return spawn in (_spawns[escena] as Array[String])


func _revisar_viajes() -> void:
	var malos: Array[String] = []
	# Fichas del mapa.
	var mapa := (load(MAPA) as PackedScene).instantiate() as MapaMexico
	for ficha: FichaMapa in mapa.cargar_fichas():
		if not _destino_valido(ficha.escena, ficha.spawn_id):
			malos.append("ficha %s → %s:%s" % [ficha.nivel_id, ficha.escena, ficha.spawn_id])
	mapa.free()
	# Salidas (EventEntry) de todas las escenas.
	for ruta: String in [MAPA, BAJIO] + NIVELES:
		var escena := (load(ruta) as PackedScene).instantiate()
		for nodo: Node in escena.find_children("*", "Area2D", true, false):
			var entrada := nodo as EventEntry
			if entrada != null and not _destino_valido(entrada.scene_path, entrada.spawn_id):
				malos.append("%s/%s → %s" % [ruta.get_file(), nodo.name, entrada.spawn_id])
		escena.free()
	# Regresos que hacen los scripts de nivel.
	for spawn: String in REGRESOS:
		if not _destino_valido(MAPA, spawn):
			malos.append("regreso " + spawn)
	_ok("viajes_validos", malos.is_empty(), malos)


func _revisar_escena(ruta: String) -> void:
	var nombre := ruta.get_file().get_basename()
	var escena := (load(ruta) as PackedScene).instantiate() as Node2D
	add_child(escena)
	for i: int in 3:
		await get_tree().physics_frame
	while DialogueManager.state != DialogueManager.State.IDLE:
		DialogueManager.close_now()
		await get_tree().process_frame

	var fuera_de_capa: Array[String] = []
	for nodo: Node in escena.find_children("*", "Area2D", true, false):
		var area := nodo as Area2D
		if area.has_method("interact") and (area.collision_layer & CAPA_INTERACCION) == 0:
			fuera_de_capa.append(String(area.name))
	_ok(nombre + "_interactuables_en_capa_3", fuera_de_capa.is_empty(), fuera_de_capa)
	if nombre in CON_ARTE:
		# Ningún interactuable se dibuja con un cuadro de color hecho en código
		# (textura sin archivo): todos usan arte de arte/.
		var cuadros: Array[String] = []
		for nodo: Node in escena.find_children("*", "Area2D", true, false):
			if not nodo.has_method("interact"):
				continue
			for hijo: Node in nodo.get_children():
				var sprite := hijo as Sprite2D
				if sprite != null and sprite.visible and sprite.texture != null:
					if not sprite.texture.resource_path.begins_with("res://"):
						cuadros.append(String(nodo.name))
		_ok(nombre + "_sin_cuadros_provisionales", cuadros.is_empty(), cuadros)

	# Por grupo: el Nivel 4 usa un corredor lateral, no la escena Jugador.
	var jugador: Node2D = null
	for nodo: Node in get_tree().get_nodes_in_group("player"):
		if escena.is_ancestor_of(nodo):
			jugador = nodo as Node2D
	_ok(nombre + "_tiene_jugador", jugador != null)
	if jugador != null:
		_ok(nombre + "_jugador_libre_al_aparecer", not _en_muro(jugador.global_position))
		var suelo := escena.get_node_or_null("CapaSuelo") as TileMapLayer
		if suelo != null and ruta in NIVELES:
			# Cada nivel cenital deja volver al mapa a pie, y el jugador no
			# aparece encima de la salida (si no, se iría al llegar).
			var salidas := 0
			var encima := false
			for nodo: Node in escena.find_children("*", "Area2D", true, false):
				var salida := nodo as EventEntry
				if salida != null and salida.scene_path == MAPA:
					salidas += 1
					encima = encima or _toca_area(salida, jugador.global_position)
			_ok(nombre + "_tiene_salida_al_mapa", salidas > 0)
			_ok(nombre + "_jugador_fuera_de_la_salida", not encima)
			var lejos := _no_alcanzables(escena, suelo, jugador.global_position)
			_ok(nombre + "_todo_alcanzable", lejos.is_empty(), lejos)
	escena.queue_free()
	await get_tree().process_frame


func _en_muro(posicion: Vector2) -> bool:
	var forma := CircleShape2D.new()
	forma.radius = RADIO_JUGADOR - 1.0
	var consulta := PhysicsShapeQueryParameters2D.new()
	consulta.shape = forma
	consulta.transform = Transform2D(0.0, posicion)
	consulta.collision_mask = CAPA_MUROS
	consulta.collide_with_areas = false
	return not get_world_2d().direct_space_state.intersect_shape(consulta, 1).is_empty()


func _revisar_mapas() -> void:
	var arte := (load(ARTE_MAPA) as Texture2D).get_image()
	for ruta: String in [MAPA, BAJIO]:
		var nombre := ruta.get_file().get_basename()
		var mapa := (load(ruta) as PackedScene).instantiate() as MapaMexico
		add_child(mapa)
		await get_tree().physics_frame
		var sobre_sello: Array[String] = []
		var en_el_mar: Array[String] = []
		for punto: Node in mapa.get_node("PuntosDeAparicion").get_children():
			var p := (punto as Node2D).global_position
			for hijo: Node in mapa.get_node("CapaMarcadores").get_children():
				var marcador := hijo as MarcadorNivel
				if (
					marcador != null
					and marcador.global_position.distance_to(p) < 14.0 + RADIO_JUGADOR + 2.0
				):
					sobre_sello.append("%s/%s" % [punto.name, marcador.name])
			if not mapa.es_inset and not _es_tierra(arte, p):
				en_el_mar.append(String(punto.name))
		_ok(nombre + "_apariciones_fuera_de_sellos", sobre_sello.is_empty(), sobre_sello)
		if not mapa.es_inset:
			_ok(nombre + "_apariciones_en_tierra", en_el_mar.is_empty(), en_el_mar)
			var tierra := load(MapaMexico.RUTA_TIERRA) as ContornoTierra
			var sellos_en_mar: Array[String] = []
			for hijo: Node in mapa.get_node("CapaMarcadores").get_children():
				if not tierra.es_tierra((hijo as Node2D).global_position):
					sellos_en_mar.append(String(hijo.name))
			_ok(nombre + "_sellos_en_tierra", sellos_en_mar.is_empty(), sellos_en_mar)
			# El jugador no puede quedarse en el mar.
			var jugador := mapa.get_node("Jugador") as Node2D
			var en_tierra := jugador.global_position
			jugador.global_position = Vector2(100, 500)
			for i: int in 3:
				await get_tree().physics_frame
			_ok(nombre + "_mar_bloqueado", jugador.global_position.distance_to(en_tierra) < 1.0)
		mapa.queue_free()
		await get_tree().process_frame


## El pergamino pinta el mar en verde grisáceo (más verde que rojo); la tierra,
## sus líneas y sus rótulos van en tonos arena y café.
func _es_tierra(arte: Image, p: Vector2) -> bool:
	var x := clampi(int(p.x), 0, arte.get_width() - 1)
	var y := clampi(int(p.y), 0, arte.get_height() - 1)
	var c := arte.get_pixel(x, y)
	return c.r >= c.g


func _no_alcanzables(escena: Node2D, suelo: TileMapLayer, inicio: Vector2) -> Array[String]:
	var usado := suelo.get_used_rect()
	var ancho := int(usado.end.x * 16 / CELDA)
	var alto := int(usado.end.y * 16 / CELDA)
	var bloqueada := PackedByteArray()
	bloqueada.resize(ancho * alto)
	for cuerpo: Node in escena.find_children("*", "StaticBody2D", true, false):
		var sb := cuerpo as StaticBody2D
		if (sb.collision_layer & CAPA_MUROS) == 0:
			continue
		for forma: Node in sb.find_children("*", "CollisionShape2D", false, false):
			_marcar(forma as CollisionShape2D, bloqueada, ancho, alto)
	for capa: Node in escena.find_children("*", "TileMapLayer", true, false):
		_marcar_tiles(capa as TileMapLayer, bloqueada, ancho, alto)
	var alcanzable := _recorrer(_celda_de(inicio), bloqueada, ancho, alto)
	var lejos: Array[String] = []
	for nodo: Node in escena.find_children("*", "Area2D", true, false):
		var area := nodo as Area2D
		if area.has_method("interact") and area.visible and area.monitorable:
			if not _cerca_de_alcanzable(area.global_position, alcanzable):
				lejos.append(String(area.name))
	return lejos


## Tiles con colisión en la capa de muros (agua, muros pintados en el suelo).
func _marcar_tiles(capa: TileMapLayer, bloqueada: PackedByteArray, ancho: int, alto: int) -> void:
	if capa.tile_set == null or not capa.collision_enabled:
		return
	var capa_fisica := -1
	for i: int in capa.tile_set.get_physics_layers_count():
		if (capa.tile_set.get_physics_layer_collision_layer(i) & CAPA_MUROS) != 0:
			capa_fisica = i
	if capa_fisica < 0:
		return
	for celda: Vector2i in capa.get_used_cells():
		var datos := capa.get_cell_tile_data(celda)
		if datos == null or datos.get_collision_polygons_count(capa_fisica) == 0:
			continue
		var centro := capa.to_global(capa.map_to_local(celda))
		var mitad := Vector2(8, 8) + Vector2(RADIO_JUGADOR, RADIO_JUGADOR)
		var desde := _celda_de(centro - mitad)
		var hasta := _celda_de(centro + mitad - Vector2(0.01, 0.01))
		for y in range(maxi(desde.y, 0), mini(hasta.y, alto - 1) + 1):
			for x in range(maxi(desde.x, 0), mini(hasta.x, ancho - 1) + 1):
				bloqueada[y * ancho + x] = 1


func _celda_de(p: Vector2) -> Vector2i:
	return Vector2i(int(p.x / CELDA), int(p.y / CELDA))


func _marcar(forma: CollisionShape2D, bloqueada: PackedByteArray, ancho: int, alto: int) -> void:
	if forma.disabled or forma.shape == null:
		return
	var mitad := Vector2.ZERO
	if forma.shape is RectangleShape2D:
		mitad = (forma.shape as RectangleShape2D).size * forma.global_scale.abs() / 2.0
	elif forma.shape is CircleShape2D:
		var radio := (forma.shape as CircleShape2D).radius * absf(forma.global_scale.x)
		mitad = Vector2(radio, radio)
	else:
		return
	mitad += Vector2(RADIO_JUGADOR, RADIO_JUGADOR)
	var desde := _celda_de(forma.global_position - mitad)
	var hasta := _celda_de(forma.global_position + mitad)
	for y in range(maxi(desde.y, 0), mini(hasta.y, alto - 1) + 1):
		for x in range(maxi(desde.x, 0), mini(hasta.x, ancho - 1) + 1):
			bloqueada[y * ancho + x] = 1


func _recorrer(inicio: Vector2i, bloqueada: PackedByteArray, ancho: int, alto: int) -> Dictionary:
	var visto: Dictionary = {}
	if inicio.x < 0 or inicio.y < 0 or inicio.x >= ancho or inicio.y >= alto:
		return visto
	var cola: Array[Vector2i] = [inicio]
	visto[inicio] = true
	var i := 0
	while i < cola.size():
		var c := cola[i]
		i += 1
		for d: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
			var n := c + d
			if n.x < 0 or n.y < 0 or n.x >= ancho or n.y >= alto or visto.has(n):
				continue
			if bloqueada[n.y * ancho + n.x] == 1:
				continue
			visto[n] = true
			cola.append(n)
	return visto


func _cerca_de_alcanzable(p: Vector2, alcanzable: Dictionary) -> bool:
	var radio := int(ceilf(RADIO_INTERACCION / CELDA))
	var c := _celda_de(p)
	for dy in range(-radio, radio + 1):
		for dx in range(-radio, radio + 1):
			var n := c + Vector2i(dx, dy)
			if alcanzable.has(n) and Vector2(n * int(CELDA)).distance_to(p) <= RADIO_INTERACCION:
				return true
	return false


func _toca_area(area: Area2D, p: Vector2) -> bool:
	for forma: Node in area.find_children("*", "CollisionShape2D", false, false):
		var rect := (forma as CollisionShape2D).shape as RectangleShape2D
		if rect == null:
			continue
		var caja := Rect2((forma as Node2D).global_position - rect.size / 2.0, rect.size)
		if caja.grow(RADIO_JUGADOR).has_point(p):
			return true
	return false
