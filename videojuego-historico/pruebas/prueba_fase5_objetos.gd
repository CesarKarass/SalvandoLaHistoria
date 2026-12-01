extends Node2D
## Smoke test de Fase 5: inventario (recoger, guardar, seleccionar) + integración
## con la condición de victoria del Evento 1.
## Ejecuta: godot --headless --path <proyecto> res://pruebas/prueba_fase5_objetos.tscn

func _ready() -> void:
	_run()

func _make_item(id: StringName, item_name: String) -> Item:
	var it := Item.new()
	it.id = id
	it.display_name = item_name
	return it

func _run() -> void:
	var results: Array[String] = []
	Inventory.clear()

	# --- 1) add / has / count / select / get_selected ---
	var monedas := _make_item(&"bolsa_monedas", "Bolsa de monedas")
	Inventory.add_item(monedas)
	results.append("tiene_monedas=" + str(Inventory.has_item(&"bolsa_monedas")))
	results.append("count=" + str(Inventory.count(&"bolsa_monedas")))
	Inventory.select(0)
	var sel: Item = Inventory.get_selected()
	results.append("seleccionado=" + str(sel.id) if sel != null else "seleccionado=<null>")

	# --- 2) remove ---
	Inventory.remove_item(&"bolsa_monedas")
	results.append("tras_remove=" + str(Inventory.has_item(&"bolsa_monedas")))

	# --- 3) Pickup: recoger un objeto del mapa ---
	var pickup_scene: PackedScene = load("res://escenas/objetos/objeto_recogible.tscn")
	var pickup: Pickup = pickup_scene.instantiate() as Pickup
	pickup.item = _make_item(&"mapa", "Mapa antiguo")
	add_child(pickup)
	pickup.interact()
	await get_tree().process_frame
	results.append("pickup_recogido=" + str(Inventory.has_item(&"mapa")))
	results.append("pickup_liberado=" + str(not is_instance_valid(pickup)))

	# --- 4) Integración con Evento 1: sin objeto no hay ruta B; con bolsa sí ---
	Inventory.clear()
	var e1: Event1 = load("res://escenas/niveles/nivel_01_plaza_dolores/nivel_01_plaza_dolores.tscn").instantiate() as Event1
	add_child(e1)
	await get_tree().process_frame
	var target: InteractTarget = e1.find_child("DuelistaB", true, false) as InteractTarget
	if target != null:
		target.interact()
	results.append("sin_item_duelo_activo=" + str(e1.duel_active))
	results.append("sin_item_dialogo=" + str(DialogueManager.state != DialogueManager.State.IDLE))
	DialogueManager.close_now()
	await get_tree().process_frame

	Inventory.add_item(_make_item(&"bolsa_monedas", "Bolsa de monedas"))
	Inventory.select(0)
	if target != null:
		target.interact()
	results.append("con_item_duelo_parado=" + str(not e1.duel_active))
	# Cierra la sorpresa y la resolución: la última dispara win().
	DialogueManager.close_now()
	DialogueManager.close_now()
	await get_tree().process_frame
	results.append("bandera_hidalgo=" + str(GameManager.get_flag("is_hidalgo_saved")))

	for line: String in results:
		print("TEST: ", line)
	print("TEST_DONE")
	get_tree().quit()
