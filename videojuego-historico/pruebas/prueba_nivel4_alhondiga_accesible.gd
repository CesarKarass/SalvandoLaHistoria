extends Node2D
## Comprueba que el contenido del Nivel 3 (Alhóndiga) cae dentro del mapa,
## no dentro de un muro, y que la ruta del Pípila empieza y termina en el mapa.
## Ejecuta: godot --headless --path <proyecto> res://pruebas/prueba_nivel4_alhondiga_accesible.tscn

const ESCENA := (
	"res://escenas/niveles/nivel_04_alhondiga_granaditas/"
	+ "nivel_04_alhondiga_granaditas.tscn"
)
const LIMITES := Rect2(0, 0, 2944, 1792)

var _resultados: PackedStringArray = []


func _ready() -> void:
	_run()


func _esperar(frames: int = 2) -> void:
	for i: int in frames:
		await get_tree().process_frame


func _run() -> void:
	GameManager.reset_progress()
	Inventory.clear()
	var nivel: NivelAlhondiga1810 = (load(ESCENA) as PackedScene).instantiate() as NivelAlhondiga1810
	add_child(nivel)
	await _esperar(2)
	await get_tree().physics_frame
	await get_tree().physics_frame

	var espacio := nivel.get_world_2d().direct_space_state
	var consulta := PhysicsPointQueryParameters2D.new()
	consulta.collision_mask = 2
	consulta.collide_with_bodies = true
	consulta.collide_with_areas = false

	var dentro := 0
	var fuera := 0
	var en_muro := 0
	var total := 0
	for hijo: Node in nivel.get_children():
		if not (hijo is Node2D):
			continue
		total += 1
		var pos: Vector2 = (hijo as Node2D).position
		if LIMITES.has_point(pos):
			dentro += 1
		else:
			fuera += 1
			print("FUERA: ", hijo.name, " en ", pos)
		consulta.position = pos
		if hijo is InteractTarget and not espacio.intersect_point(consulta).is_empty():
			en_muro += 1
			print("AVISO: ", hijo.name, " cae sobre un cuerpo en ", pos)

	_resultados.append("contenido_total=" + str(total > 0))
	_resultados.append("interactuables_en_capa_3=" + str(_interactuables_fuera_de_capa(nivel) == 0))
	_resultados.append("todo_dentro_del_mapa=" + str(fuera == 0))
	_resultados.append("personajes_fuera_de_muros=" + str(en_muro == 0))
	var jugador := nivel.get_node("CapaObjetos/Jugador") as Node2D
	_resultados.append("jugador_dentro=" + str(LIMITES.has_point(jugador.position)))
	var aparicion := nivel.get_node_or_null("PuntosDeAparicion/AparicionInicial") as Marker2D
	_resultados.append("aparicion_existe=" + str(aparicion != null))
	if aparicion != null:
		_resultados.append("aparicion_dentro=" + str(LIMITES.has_point(aparicion.position)))
	_resultados.append("pipila_existe=" + str(nivel.pipila != null))
	# Si el Pípila empieza dentro de un muro, el jugador no llega a hablarle
	# y el nivel no se podría ganar.
	if nivel.pipila != null:
		consulta.position = nivel.pipila.global_position
		_resultados.append(
			"pipila_fuera_de_muros=" + str(espacio.intersect_point(consulta).is_empty())
		)
	_resultados.append("zonas_existen=" + str(nivel.zona_oeste != null and nivel.zona_este != null))
	_resultados.append("ruta_en_mapa=" + str(_ruta_dentro(nivel)))
	_resultados.append("camara_limitada=" + str(_camara_limitada(nivel)))

	var fallos := 0
	for linea: String in _resultados:
		print("TEST: ", linea)
		if linea.ends_with("=false"):
			fallos += 1
	print("TEST_DONE=" + ("1" if fallos == 0 else "0"))
	get_tree().quit()


func _ruta_dentro(_nivel: NivelAlhondiga1810) -> bool:
	for punto: Vector2 in NivelAlhondiga1810.RUTA_PIPILA:
		if not LIMITES.has_point(punto):
			return false
	return true


func _camara_limitada(nivel: NivelAlhondiga1810) -> bool:
	var jugador := nivel.get_node_or_null("CapaObjetos/Jugador") as Node2D
	if jugador == null:
		return false
	var cam := jugador.get_node_or_null("Camera2D") as Camera2D
	if cam == null or not cam.limit_bottom > 0:
		return false
	return cam.limit_right == int(LIMITES.size.x) and cam.limit_bottom == int(LIMITES.size.y)

## El jugador sólo detecta lo que está en la capa 3 (AreaInteraccion: collision_mask = 4).
## Algo interactuable fuera de esa capa existe en las pruebas, pero no en el juego.
func _interactuables_fuera_de_capa(nivel: Node) -> int:
	var fuera := 0
	for nodo: Node in nivel.find_children("*", "Area2D", true, false):
		var area := nodo as Area2D
		if area.has_method("interact") and (area.collision_layer & 4) == 0:
			fuera += 1
			print("SIN CAPA 3: ", area.name)
	return fuera
