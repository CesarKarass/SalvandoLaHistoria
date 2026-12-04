extends Node2D
## Nivel 5: sólo aparecen los aliados salvados y cada bandera activa su
## bonificación (plan maestro 6.5):
##   - Hidalgo (`is_hidalgo_saved`): el fuego se propaga más lento en Dolores.
##   - Juárez (`is_juarez_constitution_done`): las barricadas se reparan solas.
##   - El Pípila (`is_pipila_saved`): el primer fuego no hace daño.
##   - Jesús García (`is_nacozari_saved`): más tiempo entre fuegos.
## Ejecuta: godot --headless --path <proyecto> res://pruebas/prueba_nivel5_aliados.tscn

const ESCENA := "res://escenas/niveles/nivel_05_convergencia/nivel_05_convergencia.tscn"
const BANDERAS: Array[String] = [
	"is_hidalgo_saved", "is_juarez_constitution_done", "is_pipila_saved", "is_nacozari_saved"
]

var _r: Array[String] = []


func _ready() -> void:
	_run()


func _nivel_con(banderas: Array[String]) -> NivelConvergencia:
	GameManager.reset_progress()
	Inventory.clear()
	for bandera: String in banderas:
		GameManager.set_flag(bandera, true)
	var nivel := (load(ESCENA) as PackedScene).instantiate() as NivelConvergencia
	add_child(nivel)
	for i: int in 2:
		await get_tree().process_frame
	while DialogueManager.state != DialogueManager.State.IDLE:
		DialogueManager.close_now()
		await get_tree().process_frame
	nivel.set_process(false)
	return nivel


func _ok(nombre: String, valor: bool) -> void:
	_r.append("%s=%s" % [nombre, str(valor)])


func _run() -> void:
	# Sin banderas: nadie ayuda y los valores son los de base.
	var solo := await _nivel_con([])
	_ok("sin_aliados", solo.aliados.is_empty())
	_ok(
		"intervalo_base", is_equal_approx(solo.intervalo_fuego(), NivelConvergencia.INTERVALO_FUEGO)
	)
	_ok(
		"propagacion_base",
		is_equal_approx(
			solo.tiempo_propagacion(NivelConvergencia.Cuadrante.DOLORES),
			NivelConvergencia.PROPAGACION_SEG
		)
	)
	var primero := solo.aparecer_fuego(0)
	_ok("sin_pipila_primer_fuego_dana", not primero.inofensivo)
	solo.free()

	# Cada bandera por separado activa sólo su aliado.
	for i: int in BANDERAS.size():
		var nivel := await _nivel_con([BANDERAS[i]] as Array[String])
		_ok("%s_un_aliado" % BANDERAS[i], nivel.aliados.size() == 1)
		_ok(
			"%s_aliado_correcto" % BANDERAS[i],
			nivel.aliados.size() == 1 and nivel.aliados[0].bandera == BANDERAS[i]
		)
		nivel.free()

	# Todos juntos.
	var todos := await _nivel_con(BANDERAS)
	_ok("cuatro_aliados", todos.aliados.size() == 4)
	_ok(
		"jesus_garcia_espacia",
		is_equal_approx(
			todos.intervalo_fuego(),
			NivelConvergencia.INTERVALO_FUEGO + NivelConvergencia.RETRASO_JESUS_GARCIA
		)
	)
	_ok(
		"hidalgo_frena_en_dolores",
		(
			todos.tiempo_propagacion(NivelConvergencia.Cuadrante.DOLORES)
			> NivelConvergencia.PROPAGACION_SEG
		)
	)
	_ok(
		"hidalgo_solo_en_dolores",
		is_equal_approx(
			todos.tiempo_propagacion(NivelConvergencia.Cuadrante.CONGRESO),
			NivelConvergencia.PROPAGACION_SEG
		)
	)
	var escudado := todos.aparecer_fuego(2)
	var segundo := todos.aparecer_fuego(2)
	_ok("pipila_primer_fuego_inofensivo", escudado.inofensivo)
	_ok("pipila_solo_el_primero", not segundo.inofensivo)
	var barricada := todos.barricadas[1]
	var antes := barricada.resistencia
	todos.simular(NivelConvergencia.INTERVALO_JUAREZ / 2.0)
	todos.simular(NivelConvergencia.INTERVALO_JUAREZ / 2.0 + 0.01)
	_ok("juarez_repara_solo", barricada.resistencia > antes)
	for aliado: Aliado in todos.aliados:
		_ok("aliado_%s_en_capa_3" % aliado.name, (aliado.collision_layer & 4) != 0)
		_ok("aliado_%s_tiene_dialogo" % aliado.name, aliado.dialogo != null)
	todos.free()

	GameManager.reset_progress()
	Inventory.clear()
	for linea: String in _r:
		print("TEST: ", linea)
	print("TEST_DONE")
	get_tree().quit()
