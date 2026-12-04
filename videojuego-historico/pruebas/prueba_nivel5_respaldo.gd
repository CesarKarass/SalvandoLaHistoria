extends Node2D
## Estación de respaldo del Nivel 5: sólo presta las herramientas del nivel
## que el jugador NO trae (cubeta, martillo, pala), una por vez, y nunca
## duplica una que ya está en el maletín (regla de unicidad).
## Ejecuta: godot --headless --path <proyecto> res://pruebas/prueba_nivel5_respaldo.tscn

var _r: Array[String] = []
var _entregas: Array[StringName] = []
var _avisos_sin_faltantes := 0


func _ready() -> void:
	_run()


func _ok(nombre: String, valor: bool) -> void:
	_r.append("%s=%s" % [nombre, str(valor)])


func _estacion() -> EstacionRespaldo:
	var estacion := EstacionRespaldo.new()
	ObjetivoMundo.preparar(estacion, "Estacion", "Estación", "Pedir", Color.GRAY)
	estacion.entregada.connect(func(item: Item) -> void: _entregas.append(item.id))
	estacion.sin_faltantes.connect(func() -> void: _avisos_sin_faltantes += 1)
	add_child(estacion)
	return estacion


func _run() -> void:
	GameManager.reset_progress()
	Inventory.clear()

	# Maletín vacío: ofrece las tres, una por vez y en orden.
	var estacion := _estacion()
	_ok("ofrece_tres", estacion.faltantes().size() == 3)
	estacion.interact()
	estacion.interact()
	estacion.interact()
	_ok(
		"entrega_en_orden",
		_entregas == ([&"cubeta_agua", &"martillo", &"pala"] as Array[StringName])
	)
	_ok("ya_no_ofrece_nada", estacion.faltantes().is_empty())
	estacion.interact()
	_ok("avisa_sin_faltantes", _avisos_sin_faltantes == 1)
	for id: StringName in EstacionRespaldo.HERRAMIENTAS:
		_ok("una_sola_" + String(id), Inventory.count(id) == 1)
	_ok("capa_3", (estacion.collision_layer & 4) != 0)

	# Si ya trae el martillo, no lo ofrece.
	Inventory.clear()
	_entregas.clear()
	Inventory.add_item(load("res://datos/objetos/martillo.tres") as Item)
	_ok("no_ofrece_lo_que_trae", not (&"martillo" in estacion.faltantes()))
	estacion.interact()
	estacion.interact()
	_ok("da_solo_lo_que_falta", _entregas == ([&"cubeta_agua", &"pala"] as Array[StringName]))
	_ok("martillo_sin_duplicar", Inventory.count(&"martillo") == 1)

	GameManager.reset_progress()
	Inventory.clear()
	for linea: String in _r:
		print("TEST: ", linea)
	print("TEST_DONE")
	get_tree().quit()
