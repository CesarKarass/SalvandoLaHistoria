extends Node2D
## Regla de unicidad y respaldo de herramientas (plan maestro, sección 5):
##   - el maletín nunca tiene dos herramientas únicas iguales;
##   - al obtener una, sus apariciones se apagan en todos los niveles;
##   - la mesa de fabricación sólo funciona si falta la herramienta, gasta los
##     materiales y avisa qué falta;
##   - la zona de anomalía cierra la grieta y el intruso desaparece.
## Ejecuta: godot --headless --path <proyecto> res://pruebas/prueba_herramientas_unicas.tscn

const MARTILLO := "res://datos/objetos/martillo.tres"
const CABEZA := "res://datos/objetos/cabeza_de_hierro.tres"
const MANGO := "res://datos/objetos/mango_de_madera.tres"
const RECETA := "res://datos/recetas/martillo.tres"
const ESCENA_APARICION := "res://escenas/objetos/objeto_recogible.tscn"
const ESCENA_MESA := "res://escenas/objetos/mesa_fabricacion.tscn"


func _ready() -> void:
	_run()


func _aparicion(item: Item) -> SpawnHerramientaUnica:
	var nodo := (load(ESCENA_APARICION) as PackedScene).instantiate()
	nodo.set_script(load("res://codigo/objetos/aparicion_herramienta_unica.gd"))
	var aparicion := nodo as SpawnHerramientaUnica
	aparicion.item = item
	add_child(aparicion)
	return aparicion


func _mesa() -> MesaFabricacion:
	var mesa := (load(ESCENA_MESA) as PackedScene).instantiate() as MesaFabricacion
	mesa.receta = load(RECETA) as RecetaFabricacion
	add_child(mesa)
	return mesa


func _run() -> void:
	var r: Array[String] = []
	GameManager.reset_progress()
	Inventory.clear()
	var martillo := load(MARTILLO) as Item

	# 1) Mesa sin materiales: no fabrica y dice qué falta.
	var mesa := _mesa()
	r.append("mesa_disponible_al_inicio=" + str(mesa.esta_disponible()))
	mesa.interact()
	r.append("mesa_sin_materiales_no_fabrica=" + str(not Inventory.has_item(&"martillo")))
	r.append("aviso_dice_falta=" + str(mesa.get_node("Aviso").text.begins_with("Falta")))

	# 2) Con materiales: fabrica, gasta materiales y registra la herramienta.
	Inventory.add_item(load(CABEZA) as Item)
	Inventory.add_item(load(MANGO) as Item)
	r.append("mesa_puede_fabricar=" + str(mesa.puede_fabricar()))
	mesa.interact()
	r.append("martillo_fabricado=" + str(Inventory.has_item(&"martillo")))
	r.append(
		(
			"materiales_gastados="
			+ str(
				(
					not Inventory.has_item(&"cabeza_de_hierro")
					and not Inventory.has_item(&"mango_de_madera")
				)
			)
		)
	)
	r.append("martillo_registrado=" + str(GameManager.herramienta_obtenida(&"martillo")))
	r.append("mesa_se_apaga=" + str(not mesa.activa))

	# 3) Nunca dos iguales en el maletín.
	r.append("segundo_martillo_rechazado=" + str(not Inventory.add_item(martillo)))
	r.append("un_solo_martillo=" + str(Inventory.count(&"martillo") == 1))

	# 4) Una aparición del martillo en otro nivel ya nace apagada.
	var aparicion := _aparicion(martillo)
	await get_tree().process_frame
	r.append("aparicion_apagada=" + str(not aparicion.activo and not aparicion.visible))
	aparicion.interact()
	r.append("aparicion_no_da_otro=" + str(Inventory.count(&"martillo") == 1))

	# 5) Aunque se gaste, sigue registrada: no reaparece.
	Inventory.remove_item(&"martillo")
	var otra := _aparicion(martillo)
	await get_tree().process_frame
	r.append("gastada_sigue_registrada=" + str(not otra.activo))

	# 6) Partida nueva: la aparición vuelve a funcionar y se apaga al recogerla.
	GameManager.reset_progress()
	Inventory.clear()
	var nueva := _aparicion(martillo)
	var testigo := _aparicion(martillo)
	await get_tree().process_frame
	r.append("aparicion_activa_partida_nueva=" + str(nueva.activo))
	nueva.interact()
	await get_tree().process_frame
	r.append("recogida=" + str(Inventory.has_item(&"martillo")))
	r.append("otras_apariciones_se_apagan=" + str(not testigo.activo))

	# 7) Zona de anomalía: cierra la grieta y el intruso se va.
	var intruso := Node2D.new()
	intruso.name = "Intruso"
	add_child(intruso)
	var zona := ZonaAnomalia.new()
	var datos := IntrusoTemporal.new()
	datos.mensaje_retorno = "Pancho Villa regresa a 1910"
	zona.datos = datos
	add_child(zona)
	zona.intruso = zona.get_path_to(intruso)
	var cerradas: Array[int] = [0]
	zona.grieta_cerrada.connect(func() -> void: cerradas[0] += 1)
	zona.cerrar_grieta()
	zona.cerrar_grieta()
	r.append("grieta_cerrada_una_vez=" + str(cerradas[0] == 1))
	r.append("mensaje_retorno=" + str(zona.texto_retorno() == "Pancho Villa regresa a 1910"))
	await get_tree().create_timer(ZonaAnomalia.CIERRE_SEG + 0.3).timeout
	r.append("intruso_desaparece=" + str(not is_instance_valid(intruso)))

	GameManager.reset_progress()
	Inventory.clear()
	for linea: String in r:
		print("TEST: ", linea)
	print("TEST_DONE")
	get_tree().quit()
