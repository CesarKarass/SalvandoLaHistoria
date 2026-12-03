extends Node2D
## Guardar y cargar la partida conserva banderas, herramientas únicas y maletín
## (con la posición de cada objeto). Usa un archivo propio de prueba, no el
## guardado real del jugador.
## Ejecuta: godot --headless --path <proyecto> res://pruebas/prueba_guardado.tscn

const RUTA := "user://prueba_guardado.save"
const MARTILLO := "res://datos/objetos/martillo.tres"


func _ready() -> void:
	_run()


func _run() -> void:
	var r: Array[String] = []
	GameManager.reset_progress()
	Inventory.clear()

	GameManager.set_flag("is_hidalgo_saved", true)
	Inventory.add_item(load("res://datos/objetos/cubeta_agua.tres") as Item)
	Inventory.add_item(load(MARTILLO) as Item)
	var posicion_martillo: Vector2i = Inventory.items[1]["position"]
	r.append("guardado=" + str(GameManager.guardar(RUTA)))
	r.append("existe_archivo=" + str(GameManager.hay_partida_guardada(RUTA)))

	GameManager.reset_progress()
	Inventory.clear()
	r.append(
		"vacio_tras_reiniciar=" + str(GameManager.flags.is_empty() and Inventory.items.is_empty())
	)

	r.append("cargado=" + str(GameManager.cargar(RUTA)))
	r.append("bandera=" + str(GameManager.get_flag("is_hidalgo_saved")))
	r.append(
		(
			"herramientas="
			+ str(
				(
					GameManager.herramienta_obtenida(&"cubeta_agua")
					and GameManager.herramienta_obtenida(&"martillo")
				)
			)
		)
	)
	r.append(
		"maletin=" + str(Inventory.has_item(&"cubeta_agua") and Inventory.has_item(&"martillo"))
	)
	var misma_posicion := false
	for entrada: Dictionary in Inventory.items:
		if (entrada["item"] as Item).id == &"martillo":
			misma_posicion = entrada["position"] == posicion_martillo
	r.append("misma_posicion=" + str(misma_posicion))
	r.append("unicidad_tras_cargar=" + str(not Inventory.add_item(load(MARTILLO) as Item)))
	r.append("sin_archivo_no_carga=" + str(not GameManager.cargar("user://no_existe.save")))

	DirAccess.remove_absolute(ProjectSettings.globalize_path(RUTA))
	GameManager.reset_progress()
	Inventory.clear()
	for linea: String in r:
		print("TEST: ", linea)
	print("TEST_DONE")
	get_tree().quit()
