extends Node
## Prueba funcional del Nivel 4 side-scroller: jinete a caballo, presión,
## válvulas, obstáculos, derrota en la zona urbana y victoria en El Seis.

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

	var runner := level.get_node_or_null("PlayerSideRunner") as SideRunner
	var caballo := runner.get_node_or_null("Caballo") as AnimatedSprite2D if runner != null else null
	var jinete := runner.get_node_or_null("Jinete") as AnimatedSprite2D if runner != null else null
	var hud := level.get_node_or_null("HUDNacozari") as HUDNacozari
	var valvulas: int = 0
	for nombre: String in ["Valvula1", "Valvula2", "Valvula3"]:
		if level.get_node_or_null(nombre) != null:
			valvulas += 1

	results.append("jinete_a_caballo=" + str(runner != null and caballo != null
			and jinete != null and caballo.sprite_frames != null
			and caballo.sprite_frames.has_animation("walk")))
	results.append("jinete_animado=" + str(jinete != null and jinete.sprite_frames != null))
	results.append("valvulas_tres=" + str(valvulas == 3))
	results.append("hud_nacozari=" + str(hud != null))
	results.append("presion_inicial=" + str(level.presion >= level.presion_inicial
			and level.presion <= level.presion_inicial + 5.0))

	var antes: float = level.presion
	level._process(1.0)
	results.append("presion_sube=" + str(level.presion > antes))

	level._activar_valvula(0)
	antes = level.presion
	level._disparar_valvula()
	results.append("valvula_alivia=" + str(level.presion < antes))

	level._spawn_obstaculo()
	await _esperar_frames(1)
	var obstaculos := level.get_node_or_null("Obstaculos") as Node2D
	results.append("obstaculo_aparece=" + str(obstaculos != null and obstaculos.get_child_count() > 0))
	level._disparar_obstaculo()
	await _esperar_frames(2)
	results.append("obstaculo_se_rompe=" + str(obstaculos == null or obstaculos.get_child_count() == 0))

	# Derrota por presión dentro de la zona urbana.
	level.presion = 100.0
	level.progreso = 50.0
	level._process(0.01)
	results.append("derrota_zona_urbana=" + str(not level.is_active))
	level.queue_free()
	await _esperar_frames(2)

	# Victoria al cruzar El Seis con presión baja.
	GameManager.set_flag("is_nacozari_saved", false)
	var level2 := LEVEL_SCENE.instantiate() as NacozariLevel
	add_child(level2)
	await _esperar_frames(2)
	level2.presion = 40.0
	level2.progreso = 99.9
	level2._process(1.0)
	results.append("victoria_con_presion_baja=" + str(not level2.is_active
			and bool(GameManager.get_flag("is_nacozari_saved"))))

	var fallos: int = 0
	for linea: String in results:
		print(linea)
		if linea.ends_with("=false"):
			fallos += 1
	print("TEST_DONE" if fallos == 0 else "TEST_FAILED")
	get_tree().quit(1 if fallos > 0 else 0)
