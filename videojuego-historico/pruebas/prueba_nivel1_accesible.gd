extends Node2D
## Nivel 1 (mapa de 172x96 tiles): desde la entrada del este se puede llegar a
## todo lo que hace falta para jugar. Arma una cuadrícula de 8 px con las
## colisiones fijas (capa 2: edificios, muros, río, árboles...), engordadas con
## el radio del jugador, y recorre desde el spawn. Cada objetivo cuenta como
## alcanzable si hay una celda libre a menos del radio de interacción.
## Sirve para que un edificio nuevo no tape una calle sin que nadie lo note.
##
## Ejecuta: godot --headless --path <proyecto> res://pruebas/prueba_nivel1_accesible.tscn

const CELDA := 8.0
const RADIO_JUGADOR := 10.0        ## CircleShape2D del Player
const RADIO_INTERACCION := 36.0    ## InteractionArea del Player
const CAPA_MUROS := 2

const OBJETIVOS: Array[String] = ["DuelistaA", "DuelistaB", "Hidalgo", "Campana", "Sacristan",
	"MujerMorada", "DonTomas", "Mateo", "VecinoAsustado", "DonaClara", "RecogibleBolsa",
	"RecogibleGallo", "Allende", "Aldama", "BancaFuenteSur1", "BancaFuenteOeste", "Secreto"]

func _ready() -> void:
	_run()

func _run() -> void:
	var results: Array[String] = []
	var escena := load("res://escenas/niveles/nivel_01_plaza_dolores/nivel_01_plaza_dolores.tscn")
	var e1: Event1 = (escena as PackedScene).instantiate()
	add_child(e1)
	await get_tree().process_frame

	var limites: Rect2 = Event1.MAP_LIMITS
	var ancho := int(limites.size.x / CELDA)
	var alto := int(limites.size.y / CELDA)
	var bloqueada := PackedByteArray()
	bloqueada.resize(ancho * alto)

	for cuerpo in e1.find_children("*", "StaticBody2D", true, false):
		var sb := cuerpo as StaticBody2D
		if (sb.collision_layer & CAPA_MUROS) == 0:
			continue
		for forma in sb.find_children("*", "CollisionShape2D", false, false):
			_marcar(forma as CollisionShape2D, bloqueada, ancho, alto)

	var spawn := (e1.get_node("PuntosDeAparicion/AparicionInicial") as Node2D).global_position
	var alcanzable := _recorrer(_celda_de(spawn), bloqueada, ancho, alto)
	results.append("spawn_libre=" + str(alcanzable.size() > 0))
	results.append("spawn_dentro_del_mapa=" + str(limites.has_point(spawn)))

	var faltan: Array[String] = []
	for nombre in OBJETIVOS:
		var nodo := e1.find_child(nombre, true, false) as Node2D
		if nodo == null:
			faltan.append(nombre + "(no existe)")
			continue
		if not _cerca_de_alcanzable(nodo.global_position, alcanzable, ancho):
			faltan.append(nombre)
	results.append("objetivos_alcanzables=" + str(faltan.is_empty()))
	if not faltan.is_empty():
		results.append("no_alcanzables=" + ", ".join(faltan))
	results.append("celdas_alcanzables=" + str(alcanzable.size()))

	for line: String in results:
		print("TEST: ", line)
	print("TEST_DONE")
	get_tree().quit()

func _celda_de(p: Vector2) -> Vector2i:
	return Vector2i(int(p.x / CELDA), int(p.y / CELDA))

## Marca las celdas que tapa una forma, engordada con el radio del jugador.
func _marcar(forma: CollisionShape2D, bloqueada: PackedByteArray, ancho: int, alto: int) -> void:
	if forma.disabled or forma.shape == null:
		return
	var centro := forma.global_position
	var mitad := Vector2.ZERO
	if forma.shape is RectangleShape2D:
		mitad = (forma.shape as RectangleShape2D).size * forma.global_scale.abs() / 2.0
	elif forma.shape is CircleShape2D:
		var r := (forma.shape as CircleShape2D).radius * absf(forma.global_scale.x)
		mitad = Vector2(r, r)
	else:
		return
	mitad += Vector2(RADIO_JUGADOR, RADIO_JUGADOR)
	var desde := _celda_de(centro - mitad)
	var hasta := _celda_de(centro + mitad)
	for y in range(maxi(desde.y, 0), mini(hasta.y, alto - 1) + 1):
		for x in range(maxi(desde.x, 0), mini(hasta.x, ancho - 1) + 1):
			bloqueada[y * ancho + x] = 1

## Celdas libres a las que se llega desde `inicio` (4 direcciones).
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

func _cerca_de_alcanzable(p: Vector2, alcanzable: Dictionary, _ancho: int) -> bool:
	var radio := int(ceilf(RADIO_INTERACCION / CELDA))
	var c := _celda_de(p)
	for dy in range(-radio, radio + 1):
		for dx in range(-radio, radio + 1):
			var n := c + Vector2i(dx, dy)
			if alcanzable.has(n) and Vector2(n * int(CELDA)).distance_to(p) <= RADIO_INTERACCION:
				return true
	return false
