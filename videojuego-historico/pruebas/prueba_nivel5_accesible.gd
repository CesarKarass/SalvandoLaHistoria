extends Node2D
## Nivel 5: todo lo que el jugador usa se alcanza a pie desde la aparición
## inicial (reliquias, portal, fuente, estación, barricadas, aliados y cada
## foco posible de fuego), todo está dentro del mapa y en la capa 3.
## Misma técnica que prueba_niveles_nuevos_accesibles: cuadrícula de 8 px con
## los muros (capa 2) engordados con el radio del jugador.
## Ejecuta: godot --headless --path <proyecto> res://pruebas/prueba_nivel5_accesible.tscn

const ESCENA := "res://escenas/niveles/nivel_05_convergencia/nivel_05_convergencia.tscn"
const CELDA := 8.0
const RADIO_JUGADOR := 10.0
const RADIO_INTERACCION := 36.0
const CAPA_MUROS := 2
const BANDERAS: Array[String] = [
	"is_hidalgo_saved", "is_juarez_constitution_done", "is_pipila_saved", "is_nacozari_saved"
]


func _ready() -> void:
	_run()


func _run() -> void:
	var r: Array[String] = []
	GameManager.reset_progress()
	Inventory.clear()
	for bandera: String in BANDERAS:
		GameManager.set_flag(bandera, true)
	var nivel := (load(ESCENA) as PackedScene).instantiate() as NivelConvergencia
	add_child(nivel)
	for i: int in 2:
		await get_tree().process_frame
	while DialogueManager.state != DialogueManager.State.IDLE:
		DialogueManager.close_now()
		await get_tree().process_frame
	nivel.set_process(false)

	var usado := (nivel.get_node("CapaSuelo") as TileMapLayer).get_used_rect()
	var limites := Rect2(Vector2(usado.position * 16), Vector2(usado.size * 16))
	var ancho := int(limites.size.x / CELDA)
	var alto := int(limites.size.y / CELDA)
	var bloqueada := PackedByteArray()
	bloqueada.resize(ancho * alto)
	for cuerpo in nivel.find_children("*", "StaticBody2D", true, false):
		var sb := cuerpo as StaticBody2D
		if (sb.collision_layer & CAPA_MUROS) == 0:
			continue
		for forma in sb.find_children("*", "CollisionShape2D", false, false):
			_marcar(forma as CollisionShape2D, bloqueada, ancho, alto)
	var spawn := (nivel.get_node("PuntosDeAparicion/AparicionInicial") as Node2D).global_position
	var alcanzable := _recorrer(_celda_de(spawn), bloqueada, ancho, alto)
	r.append("aparicion_libre=" + str(alcanzable.size() > 0))

	var objetivos: Dictionary = {}
	var fuera_de_capa: Array[String] = []
	var contenido := nivel.find_child("ContenidoConvergencia", true, false)
	for nodo: Node in contenido.get_children():
		var area := nodo as Area2D
		if area == null or not area.has_method("interact"):
			continue
		objetivos[String(area.name)] = area.global_position
		if (area.collision_layer & 4) == 0:
			fuera_de_capa.append(area.name)
	for cuadrante: int in NivelConvergencia.CENTROS.size():
		var centro := nivel.punto_clave(NivelConvergencia.CENTROS[cuadrante])
		for i: int in NivelConvergencia.FOCOS.size():
			objetivos["Foco%d_%d" % [cuadrante, i]] = centro + NivelConvergencia.FOCOS[i]
	r.append("objetivos=%d" % objetivos.size())
	r.append("aliados_presentes=" + str(nivel.aliados.size() == 4))

	var no_alcanzables: Array[String] = []
	var fuera_del_mapa: Array[String] = []
	for nombre: String in objetivos:
		var p: Vector2 = objetivos[nombre]
		if not limites.has_point(p):
			fuera_del_mapa.append(nombre)
		if not _cerca_de_alcanzable(p, alcanzable):
			no_alcanzables.append(nombre)
	r.append("todo_dentro_del_mapa=" + str(fuera_del_mapa.is_empty()))
	r.append("todo_alcanzable=" + str(no_alcanzables.is_empty()))
	if not no_alcanzables.is_empty():
		r.append("no_alcanzables=" + ", ".join(no_alcanzables))
	r.append("interactuables_en_capa_3=" + str(fuera_de_capa.is_empty()))
	nivel.free()

	GameManager.reset_progress()
	Inventory.clear()
	for linea: String in r:
		print("TEST: ", linea)
	print("TEST_DONE")
	get_tree().quit()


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
	if bloqueada[inicio.y * ancho + inicio.x] == 1:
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
