extends Node2D
## Smoke test de Fase 4: temporizador + victoria/derrota del Evento 1.
## Ejecuta: godot --headless --path <proyecto> res://pruebas/prueba_fase4_evento.tscn

class TimerProbe extends EventBase:
	var won := false
	var lost := false
	func _on_win() -> void:
		won = true
	func _on_lose() -> void:
		lost = true

func _ready() -> void:
	_run()

func _run() -> void:
	var results: Array[String] = []

	# --- 1) El temporizador cuenta y al agotarse dispara derrota ---
	var probe := TimerProbe.new()
	probe.time_limit = 0.4
	add_child(probe)
	results.append("tiempo_inicial=" + str(probe.time_remaining))
	await get_tree().create_timer(0.8).timeout
	results.append("tiempo_final=" + str(probe.time_remaining))
	results.append("perdio=" + str(probe.lost))
	results.append("activo_tras_lose=" + str(probe.is_active))

	# --- 2) Ganar detiene el temporizador ---
	var probe2 := TimerProbe.new()
	probe2.time_limit = 5.0
	add_child(probe2)
	probe2.win()
	var t_before := probe2.time_remaining
	await get_tree().create_timer(0.2).timeout
	results.append("gano=" + str(probe2.won))
	results.append("temporizador_detenido=" + str(probe2.time_remaining == t_before))

	# --- 3) Evento 1: interrumpir el duelo desactiva la zona peligrosa ---
	Inventory.clear()
	var e1: Event1 = load("res://escenas/niveles/nivel_01_plaza_dolores/nivel_01_plaza_dolores.tscn").instantiate()
	add_child(e1)
	await get_tree().process_frame
	var hazard: Area2D = e1.find_child("ZonaPeligroDuelo", true, false) as Area2D
	results.append("duelo_activo=" + str(e1.duel_active))
	e1.interrupt_duel()
	await get_tree().process_frame
	results.append("duelo_interrumpido=" + str(not e1.duel_active))
	results.append("hazard_desactivada=" + str(hazard != null and not hazard.monitoring))
	results.append("evento1_sigue_activo=" + str(e1.is_active))

	for line: String in results:
		print("TEST: ", line)
	print("TEST_DONE")
	get_tree().quit()
