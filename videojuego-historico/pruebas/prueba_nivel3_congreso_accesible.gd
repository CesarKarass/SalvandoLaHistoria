extends Node2D
## Comprueba que el contenido del Nivel 2 (documentos, columnas, mesa,
## personajes y bloques) cae dentro del mapa y no dentro de un muro.
## Ejecuta: godot --headless --path <proyecto> res://pruebas/prueba_nivel3_congreso_accesible.tscn

const ESCENA := "res://escenas/niveles/nivel_03_congreso_1857/nivel_03_congreso_1857.tscn"
const LIMITES := Rect2(0, 0, 2816, 1664)

var _resultados: PackedStringArray = []


func _ready() -> void:
	_run()


func _esperar(frames: int = 2) -> void:
	for i: int in frames:
		await get_tree().process_frame


func _run() -> void:
	GameManager.reset_progress()
	Inventory.clear()
	var nivel: NivelCongreso1857 = (load(ESCENA) as PackedScene).instantiate() as NivelCongreso1857
	add_child(nivel)
	await _esperar(2)
	await get_tree().physics_frame
	await get_tree().physics_frame

	var dentro := 0
	var fuera := 0
	var en_muro := 0
	var total := 0
	var espacio := nivel.get_world_2d().direct_space_state
	var consulta := PhysicsPointQueryParameters2D.new()
	consulta.collision_mask = 2
	consulta.collide_with_bodies = true
	consulta.collide_with_areas = false
	for hijo: Node in nivel.get_children():
		if not (hijo is Node2D) or hijo is BarricadaNivel2:
			continue
		total += 1
		var pos: Vector2 = (hijo as Node2D).position
		if LIMITES.has_point(pos):
			dentro += 1
		else:
			fuera += 1
		consulta.position = pos
		if not espacio.intersect_point(consulta).is_empty():
			en_muro += 1
			print("AVISO: ", hijo.name, " cae sobre un cuerpo en ", pos)

	_resultados.append("contenido_total=" + str(total > 0))
	_resultados.append("interactuables_en_capa_3=" + str(_interactuables_fuera_de_capa(nivel) == 0))
	_resultados.append("todo_dentro_del_mapa=" + str(fuera == 0))
	_resultados.append("nada_dentro_de_muros=" + str(en_muro == 0))
	var aparicion := nivel.get_node_or_null("PuntosDeAparicion/AparicionInicial") as Marker2D
	_resultados.append("aparicion_existe=" + str(aparicion != null))
	if aparicion != null:
		_resultados.append("aparicion_dentro=" + str(LIMITES.has_point(aparicion.position)))
	var gomez := nivel.get_node_or_null("GomezFarias") as Node2D
	_resultados.append("gomez_existe=" + str(gomez != null))
	var mesa := nivel.get_node_or_null("MesaCarpintero") as Node2D
	_resultados.append("mesa_existe=" + str(mesa != null))
	var ley := nivel.get_node_or_null("ColumnaLey") as Node2D
	_resultados.append("columna_ley_existe=" + str(ley != null))

	var fallos := 0
	for linea: String in _resultados:
		print("TEST: ", linea)
		if linea.ends_with("=false"):
			fallos += 1
	print("TEST_DONE=", "1" if fallos == 0 else "0", " fallos=", fallos)
	get_tree().quit()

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
