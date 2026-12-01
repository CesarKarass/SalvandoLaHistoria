extends Node2D
## Banca de la plaza (Paso 2 del Nivel 1):
## - pisar una banca (BenchZone) hace que el personaje se siente;
## - al sentarse mira hacia donde apunta la banca y el sprite baja unos
##   píxeles con un tween (animación de sentarse sin frames propios);
## - al alejarse de la banca se vuelve a poner de pie y el sprite restaura.
## Ejecuta: godot --headless --path <proyecto> res://pruebas/prueba_sentarse_banca.tscn

func _ready() -> void:
	_run()

## Espera activa hasta que `cond` sea true (máx. `max_s` segundos).
func _esperar(cond: Callable, max_s: float = 3.0) -> bool:
	var t := 0.0
	while t < max_s:
		if cond.call():
			return true
		await get_tree().process_frame
		t += get_process_delta_time()
	return cond.call()

func _run() -> void:
	var results: Array[String] = []
	var e1: Event1 = load("res://escenas/niveles/nivel_01_plaza_dolores/nivel_01_plaza_dolores.tscn").instantiate()
	add_child(e1)
	await get_tree().process_frame

	var player := e1.find_child("Jugador", true, false) as Player
	var banco := e1.find_child("BancaFuenteSur1", true, false) as BenchZone
	results.append("hay_jugador=" + str(player != null))
	results.append("hay_banca=" + str(banco != null))
	if player == null or banco == null:
		_imprimir(results)
		return
	results.append("sentado_inicial=" + str(player.is_sitting))
	var base_y: float = player.sprite.position.y

	# --- 1) Pisa la banca → se sienta mirando hacia donde apunta ---
	player.global_position = banco.global_position
	results.append("se_sienta=" + str(await _esperar(func() -> bool: return player.is_sitting)))
	results.append("mirando=" + str(player.facing))
	results.append("sprite_bajado=" + str(await _esperar(
			func() -> bool: return player.sprite.position.y > base_y + 4.0)))

	# --- 2) Se aleja → se levanta y el sprite vuelve a su sitio ---
	player.global_position = banco.global_position + Vector2(0, 140)
	results.append("levantado=" + str(await _esperar(func() -> bool: return not player.is_sitting)))
	results.append("sprite_restaurado=" + str(await _esperar(
			func() -> bool: return absf(player.sprite.position.y - base_y) < 0.5)))

	# --- 3) Vuelve a sentarse en otra banca (una de las del lado de la fuente) ---
	var banco2 := e1.find_child("BancaFuenteOeste", true, false) as BenchZone
	if banco2 != null:
		player.global_position = banco2.global_position
		results.append("segunda_banca=" + str(await _esperar(
				func() -> bool: return player.is_sitting)))
		results.append("mirando_norte=" + str(player.facing))
	else:
		results.append("segunda_banca=false")
		results.append("mirando_norte=false")

	_imprimir(results)

func _imprimir(results: Array[String]) -> void:
	for line: String in results:
		print("TEST: ", line)
	print("TEST_DONE")
	get_tree().quit()
