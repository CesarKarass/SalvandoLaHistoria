extends Node2D
## Nivel 5 (La Convergencia): bucle de supervivencia, herramientas, reliquias,
## derrota con reintento y victoria con `juego_terminado` (plan maestro 6.5).
##   - Los fuegos aparecen, dañan primero la barricada y luego la plaza.
##   - Sin contener, un fuego se propaga; con la pala, no.
##   - La cubeta apaga y gasta agua; la fuente la vuelve a llenar.
##   - El martillo repara la barricada.
##   - Las reliquias se ganan respondiendo su repaso con la caja de diálogo
##     real; dos errores seguidos la reinician.
##   - El portal sólo cierra con las tres reliquias; el reintento las conserva.
## Ejecuta: godot --headless --path <proyecto> res://pruebas/prueba_nivel5_rutas.tscn

const ESCENA := "res://escenas/niveles/nivel_05_convergencia/nivel_05_convergencia.tscn"
const RESPUESTAS_INDEPENDENCIA: Array[int] = [0, 1, 2, 0]

var _r: Array[String] = []


func _ready() -> void:
	_run()


func _esperar(frames: int = 1) -> void:
	for i: int in frames:
		await get_tree().process_frame


func _limpiar_dialogos() -> void:
	var guard := 0
	while DialogueManager.state != DialogueManager.State.IDLE and guard < 6:
		DialogueManager.close_now()
		await get_tree().process_frame
		guard += 1
	await get_tree().process_frame


func _nuevo_nivel(reiniciar: bool = true) -> NivelConvergencia:
	if reiniciar:
		GameManager.reset_progress()
		Inventory.clear()
	var nivel := (load(ESCENA) as PackedScene).instantiate() as NivelConvergencia
	add_child(nivel)
	await _esperar(2)
	await _limpiar_dialogos()
	nivel.set_process(false)
	return nivel


func _terminar(nivel: NivelConvergencia) -> void:
	nivel.free()
	await _limpiar_dialogos()


func _dar(id: StringName) -> void:
	Inventory.add_item(load("res://datos/objetos/%s.tres" % id) as Item)


func _seleccionar(id: StringName) -> void:
	for i: int in Inventory.items.size():
		var item := Inventory.items[i]["item"] as Item
		if item != null and item.id == id:
			Inventory.select(i)
			return


func _responder(indice: int) -> void:
	DialogueManager.advance()  # completa el tecleo → CHOOSING
	await _esperar(1)
	DialogueManager.choose(indice)
	await _esperar(1)
	DialogueManager.advance()  # completa la reacción
	await _esperar(1)
	DialogueManager.advance()  # cierra → el nivel aplica la respuesta
	await _esperar(2)


func _ok(nombre: String, valor: bool) -> void:
	_r.append("%s=%s" % [nombre, str(valor)])


func _run() -> void:
	await _estructura_y_fuegos()
	await _herramientas()
	await _reliquias()
	await _derrota_y_reintento()
	await _victoria()
	GameManager.reset_progress()
	Inventory.clear()
	for linea: String in _r:
		print("TEST: ", linea)
	print("TEST_DONE")
	get_tree().quit()


func _estructura_y_fuegos() -> void:
	var nivel := await _nuevo_nivel()
	var contenido := nivel.find_child("ContenidoConvergencia", true, false)
	_ok(
		"contenido_en_capa_objetos",
		contenido != null and contenido.get_parent().name == "CapaObjetos"
	)
	_ok("cuatro_barricadas", nivel.barricadas.size() == 4)
	_ok("sin_aliados_sin_banderas", nivel.aliados.is_empty())
	for nombre: String in ["ReliquiaIndependencia", "ReliquiaReforma", "ReliquiaAnomalias"]:
		_ok("existe_" + nombre, nivel.find_child(nombre, true, false) != null)
	for nombre: String in ["Portal", "FuenteAgua", "EstacionRespaldo"]:
		_ok("existe_" + nombre, nivel.find_child(nombre, true, false) != null)

	# Un fuego aparece solo al cumplirse el intervalo.
	nivel.simular(NivelConvergencia.INTERVALO_FUEGO + 0.1)
	_ok("fuego_aparece_con_el_tiempo", nivel.fuegos.size() == 1)

	# El daño va primero a la barricada del cuadrante.
	var fuego := nivel.fuegos[0]
	var barricada := nivel.barricadas[fuego.cuadrante]
	var antes := barricada.resistencia
	nivel.simular(2.0)
	_ok("barricada_recibe_dano", barricada.resistencia < antes)
	_ok(
		"plaza_intacta_con_barricada", is_equal_approx(nivel.salud, NivelConvergencia.SALUD_INICIAL)
	)
	barricada.desgastar(BarricadaConvergencia.RESISTENCIA_MAX)
	nivel.simular(2.0)
	_ok("plaza_recibe_dano_sin_barricada", nivel.salud < NivelConvergencia.SALUD_INICIAL)

	# Sin contener, se propaga.
	# (Se envejece el fuego y se simula menos que el intervalo de aparición,
	# para que ningún fuego nuevo al azar cuente como propagación.)
	var antes_fuegos := nivel.fuegos.size()
	fuego.edad = NivelConvergencia.PROPAGACION_SEG
	nivel.simular(0.1)
	_ok("fuego_se_propaga", nivel.fuegos.size() == antes_fuegos + 1)
	await _terminar(nivel)


func _herramientas() -> void:
	var nivel := await _nuevo_nivel()
	var fuego := nivel.aparecer_fuego(0)

	# Sin herramientas no pasa nada.
	fuego.interact()
	_ok("sin_herramientas_no_apaga", nivel.fuegos.has(fuego))

	# Pala: contiene y ya no se propaga.
	_dar(&"pala")
	_seleccionar(&"pala")
	fuego.interact()
	_ok("pala_contiene", fuego.contenido)
	var cuantos := nivel.fuegos.size()
	fuego.edad = NivelConvergencia.PROPAGACION_SEG
	nivel.simular(0.1)
	_ok("contenido_no_se_propaga", nivel.fuegos.size() == cuantos)

	# Cubeta: apaga y gasta agua; la fuente la llena.
	_dar(&"cubeta_agua")
	nivel.cargas_cubeta = 1
	_seleccionar(&"cubeta_agua")
	fuego.interact()
	_ok("cubeta_apaga", not nivel.fuegos.has(fuego))
	_ok("cubeta_gasta_agua", nivel.cargas_cubeta == 0)
	var otro := nivel.aparecer_fuego(1)
	otro.interact()
	_ok("cubeta_vacia_no_apaga", nivel.fuegos.has(otro))
	(nivel.find_child("FuenteAgua", true, false) as InteractTarget).interact()
	_ok("fuente_llena_cubeta", nivel.cargas_cubeta == NivelConvergencia.CARGAS_CUBETA)

	# Martillo: repara la barricada.
	var barricada := nivel.barricadas[2]
	barricada.desgastar(BarricadaConvergencia.RESISTENCIA_MAX)
	barricada.interact()
	_ok("sin_martillo_no_repara", is_zero_approx(barricada.resistencia))
	_dar(&"martillo")
	barricada.interact()
	_ok(
		"martillo_repara",
		is_equal_approx(barricada.resistencia, NivelConvergencia.REPARACION_MARTILLO)
	)
	await _terminar(nivel)


func _reliquias() -> void:
	var nivel := await _nuevo_nivel()
	var reliquia := nivel.find_child("ReliquiaIndependencia", true, false) as InteractTarget

	# Dos errores seguidos reinician el repaso.
	reliquia.interact()
	await _esperar(1)
	await _responder(1)
	await _responder(1)
	_ok("dos_errores_no_dan_reliquia", nivel.reliquias_obtenidas.is_empty())
	_ok("dos_errores_cierran_el_repaso", DialogueManager.state == DialogueManager.State.IDLE)

	# Respuestas correctas: se obtiene la reliquia y va al maletín.
	reliquia.interact()
	await _esperar(1)
	for indice: int in RESPUESTAS_INDEPENDENCIA:
		await _responder(indice)
	_ok("reliquia_obtenida", &"reliquia_independencia" in nivel.reliquias_obtenidas)
	_ok("reliquia_en_maletin", Inventory.has_item(&"reliquia_independencia"))
	await _esperar(2)
	_ok("reliquia_desaparece", nivel.find_child("ReliquiaIndependencia", true, false) == null)

	# Portal sin las tres: no hay victoria.
	(nivel.find_child("Portal", true, false) as InteractTarget).interact()
	_ok("portal_incompleto_no_gana", not nivel.victoria)
	await _terminar(nivel)


func _derrota_y_reintento() -> void:
	var nivel := await _nuevo_nivel()
	nivel.obtener_reliquia(&"reliquia_reforma")
	for barricada: BarricadaConvergencia in nivel.barricadas:
		barricada.desgastar(BarricadaConvergencia.RESISTENCIA_MAX)
	nivel.aparecer_fuego(3)
	nivel.salud = 0.5
	nivel.simular(1.0)
	_ok("derrota_sin_salud", not nivel.is_active)
	await _terminar(nivel)

	# Reintento: el nivel nuevo conserva la reliquia del maletín.
	var otro := await _nuevo_nivel(false)
	_ok("reintento_conserva_reliquia", &"reliquia_reforma" in otro.reliquias_obtenidas)
	_ok("reintento_sin_nodo_de_reliquia", otro.find_child("ReliquiaReforma", true, false) == null)
	_ok("reintento_salud_completa", is_equal_approx(otro.salud, NivelConvergencia.SALUD_INICIAL))
	await _terminar(otro)


func _victoria() -> void:
	var nivel := await _nuevo_nivel()
	for id: StringName in [&"reliquia_independencia", &"reliquia_reforma", &"reliquia_anomalias"]:
		nivel.obtener_reliquia(id)
	nivel.aparecer_fuego(0)
	(nivel.find_child("Portal", true, false) as InteractTarget).interact()
	_ok("portal_completo_gana", nivel.victoria)
	_ok("portal_apaga_fuegos", nivel.fuegos.is_empty())
	_ok("portal_consume_reliquias", not Inventory.has_item(&"reliquia_anomalias"))
	var guard := 0
	while DialogueManager.state != DialogueManager.State.IDLE and guard < 20:
		DialogueManager.advance()
		await _esperar(1)
		guard += 1
	_ok("juego_terminado", GameManager.get_flag(NivelConvergencia.BANDERA_VICTORIA))
