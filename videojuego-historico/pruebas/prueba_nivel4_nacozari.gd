extends Node
## Prueba funcional del Nivel 4 (persecución a caballo): jinete a caballo,
## presión, válvulas, cajas, derrota por presión, derrota por dejar pasar el
## tren y victoria al accionar la palanca.

const LEVEL_SCENE: PackedScene = preload(
	"res://escenas/niveles/nivel_04_nacozari/nivel_04_nacozari_n4.tscn"
)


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
	var palanca := level.get_node_or_null("Palanca") as PalancaDesvio
	var tren := level.get_node_or_null("Tren") as Node2D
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
	results.append("palanca_al_final=" + str(palanca != null and palanca.global_position.x > 8900.0))
	results.append("tren_detras_del_jinete=" + str(tren != null
			and tren.global_position.x > runner.global_position.x))
	results.append("presion_inicial=" + str(level.presion >= level.presion_inicial
			and level.presion <= level.presion_inicial + 5.0))

	var antes: float = level.presion
	level._process(1.0)
	results.append("presion_sube=" + str(level.presion > antes))
	results.append("tren_avanza=" + str(tren != null and tren.global_position.x > 520.0))

	# Válvula: hay que estar cerca (≤ 230 px).
	level._activar_valvula(0)
	var valvula := level.get_node("Valvula1") as Area2D
	runner.global_position = valvula.global_position + Vector2(-120, 100)
	antes = level.presion
	level._disparar_valvula()
	results.append("valvula_alivia=" + str(level.presion < antes))

	# Caja: sube la presión.
	antes = level.presion
	level._on_caja_choco()
	results.append("caja_sube_presion=" + str(level.presion > antes))

	# Derrota por presión.
	level.presion = 100.0
	level._process(0.01)
	results.append("derrota_por_presion=" + str(not level.is_active))
	level.queue_free()
	await _esperar_frames(2)

	# Derrota por dejar pasar el tren.
	GameManager.set_flag("is_nacozari_saved", false)
	var level2 := LEVEL_SCENE.instantiate() as NacozariLevel
	add_child(level2)
	await _esperar_frames(2)
	level2.tren_x = level2.META_X
	level2._process(0.01)
	results.append("derrota_por_tren=" + str(not level2.is_active))
	level2.queue_free()
	await _esperar_frames(2)

	# Victoria: accionar la palanca antes de que el tren pase.
	GameManager.set_flag("is_nacozari_saved", false)
	var level3 := LEVEL_SCENE.instantiate() as NacozariLevel
	add_child(level3)
	await _esperar_frames(2)
	level3.tren_x = level3.META_X - 100.0
	var palanca3 := level3.get_node_or_null("Palanca") as PalancaDesvio
	if palanca3 != null:
		palanca3.interact()
	await _esperar_frames(1)
	results.append("victoria_con_palanca=" + str(not level3.is_active
			and bool(GameManager.get_flag("is_nacozari_saved"))))

	var fallos: int = 0
	for linea: String in results:
		print(linea)
		if linea.ends_with("=false"):
			fallos += 1
	print("TEST_DONE" if fallos == 0 else "TEST_FAILED")
	get_tree().quit(1 if fallos > 0 else 0)
