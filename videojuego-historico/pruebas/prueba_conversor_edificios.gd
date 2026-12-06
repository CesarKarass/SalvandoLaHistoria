extends Node2D
## Prueba: los tiles pintados se convierten en escenas con pivote en los pies.
## Ejecuta: godot --headless --path <proyecto> res://pruebas/prueba_conversor_edificios.tscn

const NIVEL: String = "res://escenas/niveles/nivel_01_plaza_dolores/nivel_01_plaza_dolores.tscn"


func _ready() -> void:
	_run()


func _run() -> void:
	var nivel := (load(NIVEL) as PackedScene).instantiate()
	add_child(nivel)
	var capa := nivel.get_node("CapaEdificios/EdificiosDibujo") as TileMapLayer
	var destino := Node2D.new()
	destino.name = "EdificiosColocados"
	nivel.get_node("CapaEdificios").add_child(destino)

	capa.clear()
	capa.set_cell(Vector2i(10, 10), 1, Vector2i.ZERO)
	capa.set_cell(Vector2i(12, 10), 15, Vector2i.ZERO)
	var convertidos := ConversorEdificios.convertir(capa, destino)

	print("TEST convertidos=", convertidos == 2)
	print("TEST hijos=", destino.get_child_count() == 2)
	print("TEST capa_vacia=", capa.get_used_cells().is_empty())
	print("TEST mercado=", destino.get_child(0).name == "MercadoGeneral")
	print("TEST posicion=", (destino.get_child(0) as Node2D).position == Vector2(248, 432))
	print("TEST barril=", destino.get_child(1).name == "BarrilPatio1")
	print("TEST_DONE")
	get_tree().quit()
