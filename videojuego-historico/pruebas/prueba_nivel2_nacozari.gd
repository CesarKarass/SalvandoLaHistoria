extends Node
## Prueba funcional del Nivel 4 (persecución a caballo): jinete montado, presión
## de vapor que baja sola, palear que la sube, cajas que la bajan, derrota si
## llega a cero y victoria cuando el tren cruza El Seís.

const LEVEL_SCENE: PackedScene = preload(
	"res://escenas/niveles/nivel_02_nacozari/nivel_02_nacozari_n2.tscn"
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
	var caballo := (
		runner.get_node_or_null("Caballo") as AnimatedSprite2D if runner != null else null
	)
	var jinete := runner.get_node_or_null("Jinete") as AnimatedSprite2D if runner != null else null
	var hud := level.get_node_or_null("HUDNacozari") as HUDNacozari
	var tren := level.get_node_or_null("Tren") as Node2D

	results.append(
		(
			"jinete_a_caballo="
			+ str(
				(
					runner != null
					and caballo != null
					and jinete != null
					and caballo.sprite_frames != null
					and caballo.sprite_frames.has_animation("walk")
				)
			)
		)
	)
	results.append("jinete_animado=" + str(jinete != null and jinete.sprite_frames != null))
	results.append("hud_nacozari=" + str(hud != null))
	results.append("sin_valvulas=" + str(level.get_node_or_null("Valvula1") == null))
	results.append("sin_palanca=" + str(level.get_node_or_null("Palanca") == null))
	results.append(
		(
			"tren_delante_del_jinete="
			+ str(tren != null and tren.global_position.x > runner.global_position.x)
		)
	)
	results.append("presion_inicial=" + str(absf(level.presion - level.presion_inicial) <= 5.0))

	# La presión baja sola mientras el tren avanza.
	var antes: float = level.presion
	level._process(1.0)
	results.append("presion_baja=" + str(level.presion < antes))
	results.append("tren_avanza=" + str(tren != null and tren.global_position.x > 520.0))

	# Palear la sube.
	antes = level.presion
	level._palear()
	results.append("palear_sube_presion=" + str(level.presion > antes))

	# Chocar una caja la baja.
	antes = level.presion
	level._on_caja_choco()
	results.append("caja_baja_presion=" + str(level.presion < antes))

	# Sin presión el tren se frena.
	level.presion = 100.0
	var x_alta: float = level.tren_x
	level._process(1.0)
	var avance_alto: float = level.tren_x - x_alta
	level.presion = 20.0
	var x_baja: float = level.tren_x
	level._process(1.0)
	var avance_bajo: float = level.tren_x - x_baja
	results.append("sin_presion_frena=" + str(avance_bajo < avance_alto))

	# Derrota si la presión llega a cero.
	level.presion = 0.0
	level._process(0.01)
	results.append("derrota_sin_presion=" + str(not level.is_active))
	level.queue_free()
	await _esperar_frames(2)

	# Victoria: el tren cruza El Seís.
	GameManager.set_flag("is_nacozari_saved", false)
	var level2 := LEVEL_SCENE.instantiate() as NacozariLevel
	add_child(level2)
	await _esperar_frames(2)
	level2.presion = 100.0
	level2.tren_x = level2.META_X - 5.0
	level2._process(1.0)
	results.append(
		(
			"victoria_al_cruzar="
			+ str(not level2.is_active and bool(GameManager.get_flag("is_nacozari_saved")))
		)
	)

	var fallos: int = 0
	for linea: String in results:
		print(linea)
		if linea.ends_with("=false"):
			fallos += 1
	print("TEST_DONE" if fallos == 0 else "TEST_FAILED")
	get_tree().quit(1 if fallos > 0 else 0)
