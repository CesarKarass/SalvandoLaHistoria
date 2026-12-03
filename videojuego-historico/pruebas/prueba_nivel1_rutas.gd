extends Node2D
## Test funcional del Nivel 1 rediseñado (plan maestro 6.1): Pancho Villa y un
## opositor retienen a Hidalgo. Comprueba la estructura, la zona peligrosa y
## las 3 rutas:
##   Ruta 1 — bolsa de monedas sobre Villa (se gasta);
##   Ruta 2 — 3 pistas + debate de 4 rondas (retroceso y reinicio al fallar);
##   Ruta 3 — encargo del Vecino (gallo + recado a Doña Clara) → cubeta.
## Y el cierre: grieta cerrada → resolución → win → `is_hidalgo_saved`.
## Ejecuta: godot --headless --path <proyecto> res://pruebas/prueba_nivel1_rutas.tscn

const ESCENA := "res://escenas/niveles/nivel_01_plaza_dolores/nivel_01_plaza_dolores.tscn"


func _ready() -> void:
	_run()


func _esperar(frames: int = 2) -> void:
	for i: int in frames:
		await get_tree().process_frame


## Cierra cualquier diálogo abierto (incluidos los de instancias ya liberadas).
func _limpiar_dialogos() -> void:
	var guard: int = 0
	while DialogueManager.state != DialogueManager.State.IDLE and guard < 6:
		DialogueManager.close_now()
		await get_tree().process_frame
		guard += 1
	await get_tree().process_frame


func _nueva_instancia() -> Event1:
	GameManager.reset_progress()
	Inventory.clear()
	var e1: Event1 = (load(ESCENA) as PackedScene).instantiate() as Event1
	add_child(e1)
	return e1


func _terminar(e1: Event1) -> void:
	e1.free()
	await _esperar(2)
	await _limpiar_dialogos()


## Avanza el diálogo abierto hasta su fin (sin opciones).
func _leer_todo() -> void:
	var guard: int = 0
	while DialogueManager.state != DialogueManager.State.IDLE and guard < 20:
		DialogueManager.advance()
		await _esperar(1)
		guard += 1


## Responde la ronda abierta del debate con la opción `indice`.
func _responder(indice: int) -> void:
	DialogueManager.advance()  # completa el tecleo → CHOOSING
	await _esperar(1)
	DialogueManager.choose(indice)
	await _esperar(1)
	DialogueManager.advance()  # completa la reacción
	await _esperar(1)
	DialogueManager.advance()  # cierra → el nivel aplica la respuesta
	await _esperar(2)


func _run() -> void:
	var r: Array[String] = []

	# ---------------------------------------------------------- estructura
	var e1: Event1 = _nueva_instancia()
	await _esperar(3)
	var villa: InteractTarget = e1.find_child("DuelistaA", true, false) as InteractTarget
	var opositor: InteractTarget = e1.find_child("DuelistaB", true, false) as InteractTarget
	var hidalgo: NPC = e1.find_child("Hidalgo", true, false) as NPC
	var hazard: Area2D = e1.find_child("ZonaPeligroDuelo", true, false) as Area2D
	var aura: ZonaAnomalia = e1.find_child("AuraDeVilla", true, false) as ZonaAnomalia
	var player: Player = e1.find_child("Jugador", true, false) as Player

	r.append("intrusos=" + str(villa != null and opositor != null))
	r.append("nombre_villa=" + str((villa.get_node("Nombre") as Label).text == "Pancho Villa"))
	r.append(
		(
			"hidalgo_centro="
			+ str(
				(
					hidalgo != null
					and is_equal_approx(villa.position.x, hidalgo.position.x - 48.0)
					and is_equal_approx(opositor.position.x, hidalgo.position.x + 48.0)
				)
			)
		)
	)
	r.append(
		(
			"aura_anomalia="
			+ str(
				(
					aura != null
					and aura.datos != null
					and aura.texto_retorno() == "Pancho Villa regresa a 1910"
				)
			)
		)
	)
	r.append("zona_peligro_activa=" + str(hazard != null and hazard.monitoring))
	r.append("sin_temporizador=" + str(not e1.use_timer))
	r.append("sin_cubeta_tirada=" + str(e1.find_child("RecogibleCubeta", true, false) == null))
	r.append("gallo_en_el_secreto=" + str(e1.find_child("RecogibleGallo", true, false) != null))
	r.append(
		(
			"allende_y_aldama="
			+ str(
				(
					e1.find_child("Allende", true, false) is NPC
					and e1.find_child("Aldama", true, false) is NPC
				)
			)
		)
	)

	var cam: Camera2D = player.get_node("Camera2D") as Camera2D
	var mapa: Rect2 = Event1.MAP_LIMITS
	r.append(
		(
			"camara_limites="
			+ str(
				(
					cam.limit_left == int(mapa.position.x)
					and cam.limit_right == int(mapa.end.x)
					and cam.limit_bottom == int(mapa.end.y)
				)
			)
		)
	)
	r.append("camara_zoom_entero=" + str(cam.zoom == Vector2(2, 2)))

	await get_tree().create_timer(1.5).timeout
	r.append("disputa_animada=" + str(e1._duel_tw != null))

	var hud: HUD = e1.get_node("HUD") as HUD
	player.global_position = hazard.global_position
	await get_tree().create_timer(0.35).timeout
	r.append("knockback=" + str(player.global_position.distance_to(hazard.global_position) > 8.0))
	r.append(
		(
			"aviso_zona="
			+ str(
				(
					hud._result_label.visible
					and hud._result_label.text.begins_with("¡No puedes cruzar")
				)
			)
		)
	)
	player.global_position = hazard.global_position + Vector2(0, 200)
	await _esperar(2)

	# La campana ya no resuelve: sólo ambienta.
	(e1.find_child("Campana", true, false) as InteractTarget).interact()
	r.append("campana_no_resuelve=" + str(e1.duel_active))

	# Sin pistas, Villa no debate.
	villa.interact()
	await _esperar(2)
	r.append(
		(
			"sin_pistas_no_debate="
			+ str(
				(
					e1.debate_en_curso == null
					and DialogueManager._dialogue != null
					and DialogueManager._dialogue.resource_path.ends_with(
						"nivel1_villa_sin_pistas.tres"
					)
				)
			)
		)
	)
	await _leer_todo()
	await _terminar(e1)

	# ------------------------------------------- Ruta 1 (bolsa de monedas)
	var e1b: Event1 = _nueva_instancia()
	await _esperar(3)
	Inventory.add_item(load("res://datos/objetos/bolsa_monedas.tres") as Item)
	(e1b.find_child("DuelistaA", true, false) as InteractTarget).interact()
	r.append("ruta1_disputa_parada=" + str(not e1b.duel_active))
	r.append("ruta1_bolsa_gastada=" + str(not Inventory.has_item(&"bolsa_monedas")))
	r.append("ruta1_reaccion_villa=" + str(e1b._stage == "sorpresa"))
	var aura_b: ZonaAnomalia = e1b.find_child("AuraDeVilla", true, false) as ZonaAnomalia
	var guard: int = 0
	while e1b._stage == "sorpresa" and guard < 10:  # reacción de Villa
		DialogueManager.advance()
		await _esperar(1)
		guard += 1
	r.append("ruta1_grieta_cerrada=" + str(aura_b.cerrada))
	r.append("ruta1_resolucion=" + str(e1b._stage == "resolucion"))
	await _leer_todo()
	r.append("ruta1_victoria=" + str(GameManager.get_flag("is_hidalgo_saved")))
	r.append("ruta1_evento_terminado=" + str(not e1b.is_active))
	await get_tree().create_timer(ZonaAnomalia.CIERRE_SEG + 0.2).timeout
	r.append(
		(
			"ruta1_villa_regresa="
			+ str(
				(
					e1b.find_child("DuelistaA", true, false) == null
					and e1b.find_child("DuelistaB", true, false) == null
				)
			)
		)
	)
	await _terminar(e1b)

	# ------------------------------------------------ Ruta 2 (debate)
	var e1c: Event1 = _nueva_instancia()
	await _esperar(3)
	var villa_c: InteractTarget = e1c.find_child("DuelistaA", true, false) as InteractTarget
	# Las pistas salen de hablar con Allende, Aldama y el Sacristán.
	for nombre: String in ["Allende", "Aldama", "Sacristan"]:
		(e1c.find_child(nombre, true, false) as NPC).interact()
		await _esperar(1)
		await _leer_todo()
	r.append("ruta2_tres_pistas=" + str(e1c.tiene_pistas()))
	var rondas: Array[RondaDebate] = e1c.debate.rondas
	r.append("ruta2_cuatro_rondas=" + str(rondas.size() == 4))
	var tres_opciones: bool = true
	for ronda: RondaDebate in rondas:
		tres_opciones = (
			tres_opciones and ronda.opciones.size() == 3 and ronda.reacciones.size() == 3
		)
	r.append("ruta2_tres_opciones=" + str(tres_opciones))

	villa_c.interact()
	await _esperar(2)
	r.append("ruta2_debate_iniciado=" + str(e1c.debate_en_curso != null and e1c._stage == "debate"))
	await _responder(rondas[0].correcta)
	r.append("ruta2_ronda1_ok=" + str(e1c.debate_en_curso.ronda == 1))
	# Ronda 2 (clave): una respuesta falsa retrocede y enoja a Villa.
	await _responder((rondas[1].correcta + 1) % 3)
	r.append("ruta2_retrocede=" + str(e1c.debate_en_curso.ronda == 0 and e1c.tension == 1))
	# Segundo fallo seguido: el debate se reinicia y Villa deja de escuchar.
	await _responder((rondas[0].correcta + 1) % 3)
	r.append(
		(
			"ruta2_reinicia="
			+ str(
				(
					e1c.debate_en_curso.ronda == 0
					and e1c._stage == ""
					and e1c.tension == 2
					and e1c.duel_active
				)
			)
		)
	)
	# Se vuelve a hablar con él y se gana sin fallar.
	villa_c.interact()
	await _esperar(2)
	for ronda: RondaDebate in rondas:
		await _responder(ronda.correcta)
	r.append("ruta2_debate_ganado=" + str(e1c.debate_en_curso.ganado))
	r.append("ruta2_disputa_parada=" + str(not e1c.duel_active))
	r.append(
		(
			"ruta2_grieta_cerrada="
			+ str((e1c.find_child("AuraDeVilla", true, false) as ZonaAnomalia).cerrada)
		)
	)
	await _leer_todo()
	r.append("ruta2_victoria=" + str(GameManager.get_flag("is_hidalgo_saved")))
	await _terminar(e1c)

	# -------------------------------------------- Ruta 3 (mini-misión)
	var e1d: Event1 = _nueva_instancia()
	await _esperar(3)
	var vecino: NPCMision = e1d.find_child("VecinoAsustado", true, false) as NPCMision
	var clara: NPCMision = e1d.find_child("DonaClara", true, false) as NPCMision
	r.append("ruta3_npc_con_mision=" + str(vecino != null and clara != null))
	vecino.interact()  # encargo: da el recado
	await _esperar(1)
	await _leer_todo()
	r.append("ruta3_recibe_recado=" + str(Inventory.has_item(&"recado")))
	vecino.interact()  # sin cumplir: sólo recuerda
	await _esperar(1)
	await _leer_todo()
	r.append("ruta3_sin_cubeta_aun=" + str(not Inventory.has_item(&"cubeta_agua")))
	clara.interact()  # favor 1: recado entregado
	await _esperar(1)
	await _leer_todo()
	r.append(
		(
			"ruta3_recado_entregado="
			+ str(GameManager.get_flag("recado_entregado") and not Inventory.has_item(&"recado"))
		)
	)
	(e1d.find_child("RecogibleGallo", true, false) as Pickup).interact()  # favor 2
	r.append("ruta3_gallo=" + str(Inventory.has_item(&"gallo")))
	vecino.interact()
	await _esperar(1)
	await _leer_todo()
	r.append(
		(
			"ruta3_recibe_cubeta="
			+ str(Inventory.has_item(&"cubeta_agua") and not Inventory.has_item(&"gallo"))
		)
	)
	r.append("ruta3_cubeta_registrada=" + str(GameManager.herramienta_obtenida(&"cubeta_agua")))
	(e1d.find_child("DuelistaB", true, false) as InteractTarget).interact()
	r.append("ruta3_disputa_parada=" + str(not e1d.duel_active))
	r.append("ruta3_cubeta_persiste=" + str(Inventory.has_item(&"cubeta_agua")))
	await _leer_todo()
	await _leer_todo()
	r.append("ruta3_victoria=" + str(GameManager.get_flag("is_hidalgo_saved")))
	await _terminar(e1d)

	GameManager.reset_progress()
	Inventory.clear()
	for linea: String in r:
		print("TEST: ", linea)
	print("TEST_DONE")
	get_tree().quit()
