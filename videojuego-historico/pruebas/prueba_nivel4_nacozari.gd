extends Node
## Prueba funcional del Nivel 4 reconstruido: ruta/Waypoints del tren,
## BoilerTemp, SwitchTrack, obstáculos de la vía alterna y Exit_Trigger.
## Ejecuta: godot --headless --path <proyecto> res://pruebas/prueba_nivel4_nacozari.tscn

const LEVEL_SCENE: PackedScene = preload("res://escenas/niveles/nivel_04_nacozari/nivel_04_nacozari_n4.tscn")

func _ready() -> void:
	_run()

func _esperar_frames(count: int = 2) -> void:
	for _index: int in range(count):
		await get_tree().process_frame


func _run() -> void:
	var results: Array[String] = []
	GameManager.set_flag("is_nacozari_saved", false)

	var level := LEVEL_SCENE.instantiate() as NacozariLevel
	add_child(level)
	await _esperar_frames(3)

	var tren: TrenNacozari = level.get_node_or_null("Tren") as TrenNacozari
	var principal: Path2D = level.get_node_or_null("ViaPrincipal") as Path2D
	var desvio: Path2D = level.get_node_or_null("ViaDesvio") as Path2D
	var palanca: PalancaDesvio = level.get_node_or_null("PalancaDesvio") as PalancaDesvio
	var salida: Area2D = level.get_node_or_null("SalidaElSeis") as Area2D
	var hud: HUDNacozari = level.get_node_or_null("HUDNacozari") as HUDNacozari
	var jugador: Node = get_tree().get_first_node_in_group("player")

	results.append("tren=" + str(tren != null))
	results.append("ruta_principal=" + str(principal != null and principal.curve != null
			and principal.curve.point_count == 2))
	results.append("ruta_desvio=" + str(desvio != null and desvio.curve != null
			and desvio.curve.point_count == 2))
	results.append("tren_en_via_principal=" + str(tren != null and tren.current_path == principal))
	results.append("boiler_temp_inicial=" + str(level.boiler_temp >= level.presion_inicial
			and level.boiler_temp <= level.presion_inicial + 5.0))
	results.append("hud_nacozari=" + str(hud != null))
	results.append("salida_con_colision=" + str(salida != null
			and salida.get_node_or_null("CollisionShape2D") != null))
	results.append("arranque_automatico=" + str(jugador != null
			and bool(jugador.get("can_move")) and tren != null and tren.en_marcha))

	# --- Arranque: tren en marcha y jugador libre ---
	level.iniciar_recorrido()
	level.set_process(false)
	if tren != null:
		tren.set_process(false)
	await _esperar_frames(1)
	results.append("jugador_libre=" + str(jugador != null and bool(jugador.get("can_move"))))
	var x_inicial: float = tren.global_position.x if tren != null else 0.0
	tren.avanzar(0.5)
	results.append("tren_avanza_por_waypoints=" + str(tren.global_position.x > x_inicial))
	results.append("progreso_avanza=" + str(tren.progreso > 0.0))

	# --- BoilerTemp sube con el tiempo ---
	var presion_antes: float = level.boiler_temp
	level._process(1.0)
	results.append("boiler_temp_sube=" + str(level.boiler_temp > presion_antes))

	# --- Válvula: alivia presión ---
	var valvula := level.get_node_or_null("Valvulas/Valvula1") as ValvulaPresion
	var antes_valvula: float = level.boiler_temp
	valvula.interact()
	await _esperar_frames(1)
	results.append("valvula_alivia=" + str(is_equal_approx(
			level.boiler_temp, maxf(0.0, antes_valvula - level.alivio_por_valvula))))

	# --- SwitchTrack: cambia Train.CurrentPath ---
	palanca.interact()
	await _esperar_frames(1)
	results.append("palanca_cambia_ruta=" + str(level.desvio_accionado
			and tren.current_path == desvio))

	# --- Obstáculos de la vía alterna ---
	var obstaculo := level.get_node_or_null("Obstaculos/ObstaculoDesvio1") as ObstaculoVia
	results.append("obstaculo_en_desvio=" + str(obstaculo != null and obstaculo.ruta == "desvio"))
	obstaculo.interact()
	await _esperar_frames(2)
	results.append("obstaculo_de_un_golpe=" + str(not is_instance_valid(obstaculo)
			or obstaculo.esta_destruido()))
	level.queue_free()
	await _esperar_frames(2)

	# --- Derrota por sobrepresión: explosión y Game Over ---
	var level_presion := LEVEL_SCENE.instantiate() as NacozariLevel
	add_child(level_presion)
	await _esperar_frames(3)
	level_presion.iniciar_recorrido()
	level_presion.set_process(false)
	level_presion.boiler_temp = 99.9
	level_presion._process(0.2)
	results.append("derrota_por_boiler_temp=" + str(not level_presion.is_active))
	level_presion.queue_free()
	await _esperar_frames(2)

	# --- Choque: el tren sin desvío alcanza la vía principal obstruida ---
	var level_choque := LEVEL_SCENE.instantiate() as NacozariLevel
	add_child(level_choque)
	await _esperar_frames(3)
	level_choque.iniciar_recorrido()
	level_choque.set_process(false)
	var tren_choque := level_choque.get_node("Tren") as TrenNacozari
	tren_choque.set_process(false)
	tren_choque.progreso = 0.95
	tren_choque.avanzar(0.0)
	level_choque._process(0.0)
	results.append("choque_en_via_principal=" + str(not level_choque.is_active))
	level_choque.queue_free()
	await _esperar_frames(2)

	# --- Victoria: obstáculos despejados y tren cruzando la salida ---
	var level_win := LEVEL_SCENE.instantiate() as NacozariLevel
	add_child(level_win)
	await _esperar_frames(3)
	level_win.iniciar_recorrido()
	level_win.set_process(false)
	for hijo: Node in level_win.get_node("Obstaculos").get_children():
		var obstaculo_via := hijo as ObstaculoVia
		if obstaculo_via != null and obstaculo_via.ruta == "desvio":
			obstaculo_via.interact()
			obstaculo_via.interact()
	await _esperar_frames(2)
	var palanca_win := level_win.get_node("PalancaDesvio") as PalancaDesvio
	palanca_win.interact()
	level_win.boiler_temp = 40.0
	level_win.comprobar_salida()
	results.append("victoria_en_el_seis=" + str(not level_win.is_active))
	results.append("bandera_nacozari=" + str(GameManager.get_flag("is_nacozari_saved")))

	for linea: String in results:
		print("TEST: ", linea)
	print("TEST_DONE")
	get_tree().quit()
