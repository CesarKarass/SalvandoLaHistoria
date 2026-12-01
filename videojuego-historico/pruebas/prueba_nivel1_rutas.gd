extends Node2D
## Test funcional del Nivel 1 "Rescate en la Plaza de Dolores":
## estructura del duelo, Ruta A (persuasión), Ruta B1 (objetos),
## Ruta B2 (campana), zona peligrosa y cierre (resolución → win → bandera).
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
	var e1: Event1 = (load(ESCENA) as PackedScene).instantiate() as Event1
	add_child(e1)
	return e1

func _run() -> void:
	var results: Array[String] = []

	# ---------------------------------------------------------- estructura
	var e1: Event1 = _nueva_instancia()
	await _esperar(3)

	var a: InteractTarget = e1.find_child("DuelistaA", true, false) as InteractTarget
	var b: InteractTarget = e1.find_child("DuelistaB", true, false) as InteractTarget
	var hidalgo: NPC = e1.find_child("Hidalgo", true, false) as NPC
	var hazard: Area2D = e1.find_child("ZonaPeligroDuelo", true, false) as Area2D
	var campana: InteractTarget = e1.find_child("Campana", true, false) as InteractTarget
	var player: Player = e1.find_child("Jugador", true, false) as Player

	results.append("duelistas=" + str(a != null and b != null))
	results.append("hidalgo_centro=" + str(hidalgo != null
			and is_equal_approx(a.position.x, hidalgo.position.x - 48.0)
			and is_equal_approx(b.position.x, hidalgo.position.x + 48.0)))
	results.append("zona_peligro_activa=" + str(hazard != null and hazard.monitoring))
	results.append("campana=" + str(campana != null))
	results.append("sin_temporizador=" + str(not e1.use_timer))

	var ciudadanos: Node = e1.get_node("CapaEdificios/Ciudadanos")
	var con_dos: int = 0
	for child: Node in ciudadanos.get_children():
		var npc := child as NPC
		if npc != null and npc.dialogue != null and npc.dialogue_post != null:
			con_dos += 1
	results.append("ciudadanos_con_2_dialogos=" + str(con_dos))
	results.append("etiqueta_hidalgo=" + str(
			hidalgo != null and hidalgo.display_name() == "Hidalgo"))

	# Cámara recortada al mapa (Event1.MAP_LIMITS) y con zoom entero.
	var cam: Camera2D = player.get_node("Camera2D") as Camera2D
	var mapa: Rect2 = Event1.MAP_LIMITS
	results.append("camara_limites=" + str(cam.limit_left == int(mapa.position.x)
			and cam.limit_top == int(mapa.position.y)
			and cam.limit_right == int(mapa.end.x) and cam.limit_bottom == int(mapa.end.y)))
	results.append("camara_zoom_entero=" + str(cam.zoom == Vector2(2, 2)))

	# El duelo se anima cada 1.4 s (el tween existe tras el primer golpe).
	await get_tree().create_timer(1.5).timeout
	results.append("duelo_animado=" + str(e1._duel_tw != null))

	# Zona peligrosa: al pisarla, retroceso + aviso flotante.
	var hud: HUD = e1.get_node("HUD") as HUD
	player.global_position = hazard.global_position
	await get_tree().create_timer(0.35).timeout
	results.append("knockback=" + str(
			player.global_position.distance_to(hazard.global_position) > 8.0))
	results.append("aviso_zona=" + str(
			hud._result_label.visible and hud._result_label.text.begins_with("¡No puedes cruzar")))
	# Fuera de la zona: al sur de la fuente, sobre la calle (sin coordenadas fijas).
	player.global_position = hazard.global_position + Vector2(0, 200)
	await _esperar(2)

	# ------------------------------------------------- Ruta A (persuasión)
	GameManager.set_flag("duel_a_calmed", true)
	GameManager.set_flag("duel_b_calmed", true)
	e1._on_dialogue_finished()
	results.append("ruta_a_duelo_parado=" + str(not e1.duel_active))
	await _esperar(3)
	results.append("ruta_a_hazard_off=" + str(not hazard.monitoring))
	var post: bool = true
	for child: Node in ciudadanos.get_children():
		var npc := child as NPC
		if npc != null and npc.dialogue_post != null and npc.dialogue != npc.dialogue_post:
			post = false
	results.append("npc_post_rescate=" + str(post))
	results.append("resolucion_iniciada=" + str(
			DialogueManager.state != DialogueManager.State.IDLE))

	# Cierre: resolución → win → is_hidalgo_saved.
	DialogueManager.close_now()
	results.append("win_bandera=" + str(GameManager.get_flag("is_hidalgo_saved")))
	results.append("evento_terminado=" + str(not e1.is_active))
	e1.free()
	GameManager.set_flag("duel_a_calmed", false)
	GameManager.set_flag("duel_b_calmed", false)
	await _esperar(2)
	await _limpiar_dialogos()

	# ------------------------------------------- Ruta B1 (bolsa/cubeta)
	Inventory.clear()
	Inventory.add_item(load("res://datos/objetos/bolsa_monedas.tres") as Item)
	Inventory.select(0)
	var e1b: Event1 = _nueva_instancia()
	await _esperar(3)
	var b1: InteractTarget = e1b.find_child("DuelistaB", true, false) as InteractTarget
	b1.interact()
	results.append("ruta_b1_duelo_parado=" + str(not e1b.duel_active))
	results.append("ruta_b1_etapa=" + str(e1b._stage == "sorpresa"))
	e1b.free()
	await _esperar(2)
	await _limpiar_dialogos()

	# ------------------------------------------------ Ruta B2 (campana)
	Inventory.clear()
	var e1c: Event1 = _nueva_instancia()
	await _esperar(3)
	var camp: InteractTarget = e1c.find_child("Campana", true, false) as InteractTarget
	GameManager.set_flag("conocio_sacristan", false)
	camp.interact()
	results.append("campana_sin_sacristan_bloqueada=" + str(e1c.duel_active))
	GameManager.set_flag("conocio_sacristan", true)
	camp.interact()
	results.append("campana_con_sacristan_ok=" + str(not e1c.duel_active))
	e1c.free()
	await _esperar(2)
	await _limpiar_dialogos()

	# ------------------------- Ruta A completa (opciones táctiles elegidas)
	GameManager.set_flag("duel_a_calmed", false)
	GameManager.set_flag("duel_b_calmed", false)
	var e1d: Event1 = _nueva_instancia()
	await _esperar(3)
	var da: InteractTarget = e1d.find_child("DuelistaA", true, false) as InteractTarget
	var db: InteractTarget = e1d.find_child("DuelistaB", true, false) as InteractTarget

	da.interact()
	await _esperar(2)
	var dlg_a: Dialogue = DialogueManager._dialogue
	results.append("ruta_a_dialogo=" + str(
			dlg_a != null and dlg_a.npc_name == "Capitán Morales"))
	results.append("ruta_a_opciones=" + str(
			dlg_a != null and dlg_a.lines[0].choices.size() == 2))
	DialogueManager.advance()   # completa el tecleo → CHOOSING
	await _esperar(2)
	DialogueManager.choose(0)   # opción correcta → duel_a_calmed
	await _esperar(2)
	DialogueManager.advance()
	await _esperar(2)
	DialogueManager.advance()
	await _esperar(3)
	results.append("ruta_a_flag_a=" + str(GameManager.get_flag("duel_a_calmed")))
	results.append("ruta_a_sigue_duelo=" + str(e1d.duel_active))

	db.interact()
	await _esperar(2)
	DialogueManager.advance()
	await _esperar(2)
	DialogueManager.choose(0)   # opción correcta → duel_b_calmed
	await _esperar(2)
	DialogueManager.advance()
	await _esperar(2)
	DialogueManager.advance()
	await _esperar(3)
	results.append("ruta_a_flag_b=" + str(GameManager.get_flag("duel_b_calmed")))
	results.append("ruta_a_interrumpe=" + str(not e1d.duel_active))
	results.append("ruta_a_resolucion=" + str(
			DialogueManager.state != DialogueManager.State.IDLE))

	for line: String in results:
		print("TEST: ", line)
	print("TEST_DONE")
	get_tree().quit()
