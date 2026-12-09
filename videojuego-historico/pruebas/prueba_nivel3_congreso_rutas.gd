extends Node2D
## Test funcional del Nivel 2 (plan maestro, sección 6.2): Congreso de 1857.
## Comprueba las dos rutas:
##   Ruta 1 — barricada: sin herramienta no cede; con martillo caen los 4
##            bloques y Gómez Farías llega a la mesa.
##   Ruta 2 — 8 documentos clasificados en las columnas (el que va mal no se
##            consume) y simulación del debate ganado.
## Cierre: `win()` deja `is_juarez_constitution_done`.
## Ejecuta: godot --headless --path <proyecto> res://pruebas/prueba_nivel3_congreso_rutas.tscn

const ESCENA := "res://escenas/niveles/nivel_03_congreso_1857/nivel_03_congreso_1857.tscn"
const MARTILLO := "res://datos/objetos/martillo.tres"
const RUTA_DOCS := "res://datos/objetos/nivel2/"

var _resultados: PackedStringArray = []


func _ready() -> void:
	_run()


func _esperar(frames: int = 2) -> void:
	for i: int in frames:
		await get_tree().process_frame


func _limpiar_dialogos() -> void:
	var guard: int = 0
	while DialogueManager.state != DialogueManager.State.IDLE and guard < 6:
		DialogueManager.close_now()
		await get_tree().process_frame
		guard += 1
	await get_tree().process_frame


func _nueva_instancia() -> NivelCongreso1857:
	GameManager.reset_progress()
	Inventory.clear()
	var nivel: NivelCongreso1857 = (load(ESCENA) as PackedScene).instantiate() as NivelCongreso1857
	add_child(nivel)
	return nivel


func _contar_hijos(nivel: NivelCongreso1857) -> Dictionary:
	var cuenta := {"bloques": 0, "columnas": 0, "documentos": 0, "personajes": 0}
	for hijo: Node in nivel.get_children():
		if hijo is BarricadaNivel2:
			cuenta["bloques"] += 1
		elif hijo is ColumnaDocumentos:
			cuenta["columnas"] += 1
		elif hijo is Pickup:
			var recogible := hijo as Pickup
			if recogible.item != null and recogible.item.valid_for.has(&"documento_nivel2"):
				cuenta["documentos"] += 1
		elif hijo is InteractTarget:
			cuenta["personajes"] += 1
	return cuenta


func _run() -> void:
	await _esperar(3)

	# --- Estructura del contenido construido en runtime.
	var nivel := _nueva_instancia()
	await _esperar(4)
	var cuenta := _contar_hijos(nivel)
	_resultados.append("estructura_bloques=" + str(cuenta["bloques"] == 4))
	_resultados.append("estructura_columnas=" + str(cuenta["columnas"] == 2))
	_resultados.append("estructura_documentos=" + str(cuenta["documentos"] == 8))
	_resultados.append("estructura_personajes=" + str(cuenta["personajes"] == 3))
	_resultados.append("utileria=" + str(Inventory.has_item(&"martillo") == false))

	# --- Ruta 1: sin herramienta la barricada no cede.
	var bloque0 := nivel.get_node_or_null("Barricada0") as BarricadaNivel2
	_resultados.append("bloque0_existe=" + str(bloque0 != null))
	if bloque0 != null:
		bloque0.interact()
		await _esperar(1)
		_resultados.append("bloque_sin_herramienta_sigue=" + str(is_instance_valid(bloque0)))
		Inventory.add_item(load(MARTILLO) as Item)
		for i: int in 4:
			var bloque := nivel.get_node_or_null("Barricada%d" % i) as BarricadaNivel2
			if bloque != null:
				bloque.interact()
		await _esperar(2)
		_resultados.append("bloque_con_herramienta_cae=" + str(not is_instance_valid(bloque0)))
		_resultados.append("barricada_abierta=" + str(nivel.barricada_abierta))
		var destino := nivel.punto_clave("MesaPresidencia") + Vector2(0, 36)
		_resultados.append(
			"gomez_llega_a_la_mesa=" + str(nivel._gomez.position.distance_to(destino) < 4.0)
		)
		_resultados.append("ruta1_abre_cierre=" + str(nivel.ruta_abierta()))
	nivel.queue_free()
	await _esperar(2)

	# --- Ruta 2: documentos en las columnas.
	var nivel2 := _nueva_instancia()
	await _esperar(3)
	await _limpiar_dialogos()
	nivel2._on_oidor()
	await _esperar(2)
	_resultados.append(
		"oidor_sin_documentos_no_debate=" + str(DialogueManager.state != DialogueManager.State.IDLE)
	)
	await _limpiar_dialogos()

	var columna_epoca := nivel2.get_node_or_null("ColumnaEpoca") as ColumnaDocumentos
	var columna_ley := nivel2.get_node_or_null("ColumnaLey") as ColumnaDocumentos
	_resultados.append("columnas_existen=" + str(columna_epoca != null and columna_ley != null))
	if columna_epoca != null and columna_ley != null:
		var derechos := load(RUTA_DOCS + "doc_derechos.tres") as Item
		Inventory.clear()
		Inventory.add_item(derechos)
		Inventory.select(0)
		Inventory.select(Inventory.items.size() - 1)
		columna_epoca.interact()
		await _esperar(1)
		_resultados.append(
			"doc_correcto_en_columna_mala_se_queda=" + str(Inventory.has_item(&"doc_derechos"))
		)
		columna_ley.interact()
		await _esperar(1)
		_resultados.append(
			"doc_correcto_en_columna_buena_se_consume=" + str(not Inventory.has_item(&"doc_derechos"))
		)

		var ids: Array[StringName] = [
			&"doc_federal", &"doc_fueros", &"doc_imprenta", &"doc_soberania",
			&"doc_cedula_1760", &"doc_sello_real", &"doc_nobleza",
		]
		for id: StringName in ids:
			var item := load(RUTA_DOCS + String(id) + ".tres") as Item
			Inventory.add_item(item)
			Inventory.select(Inventory.items.size() - 1)
			if id in nivel2.DOCS_CORRECTOS:
				columna_ley.interact()
			else:
				columna_epoca.interact()
			await _esperar(1)
		_resultados.append("documentos_clasificados=" + str(nivel2.documentos_clasificados == 8))
		_resultados.append("sin_documentos_en_maletín=" + str(Inventory.items.is_empty()))
		nivel2.simular_debate_ganado()
		_resultados.append("ruta2_abre_cierre=" + str(nivel2.ruta_abierta()))

		# --- Cierre: win deja la bandera (dispara el cambio de escena al final).
		nivel2.win()
		_resultados.append("bandera_victoria=" + str(GameManager.get_flag("is_juarez_constitution_done")))

	var fallos := 0
	for linea: String in _resultados:
		print("TEST: ", linea)
		if linea.ends_with("=false"):
			fallos += 1
	print("TEST_DONE=", "1" if fallos == 0 else "0", " fallos=", fallos)
	get_tree().quit()
