@tool
extends EditorScript
## Editor: pasa los tiles de `EdificiosDibujo` a escenas sueltas en
## `EdificiosColocados` (que sí hace y-sort con el jugador) y deja la capa vacía.
##
## Uso: abre el Nivel 1, pinta lo que quieras y ejecuta este script
## (Archivo > Ejecutar script… con este archivo abierto, o el botón «Run» del
## EditorScript). Se puede deshacer con Ctrl+Z.

const NOMBRE_CAPA: String = "EdificiosDibujo"
const NOMBRE_DESTINO: String = "EdificiosColocados"


func _run() -> void:
	var raiz := get_editor_interface().get_edited_scene_root()
	if raiz == null:
		push_error("Abre primero el nivel en el editor.")
		return
	var capa := raiz.find_child(NOMBRE_CAPA, true, false) as TileMapLayer
	if capa == null:
		push_error("No encuentro la capa %s." % NOMBRE_CAPA)
		return
	var destino := raiz.find_child(NOMBRE_DESTINO, true, false) as Node2D
	var celdas := capa.get_used_cells()
	if celdas.is_empty():
		print("No hay edificios pintados.")
		return
	var ur := get_editor_interface().get_editor_undo_redo()
	ur.create_action("Convertir edificios pintados")
	if destino == null:
		destino = Node2D.new()
		destino.name = NOMBRE_DESTINO
		ur.add_do_method(capa.get_parent(), "add_child", destino)
		ur.add_do_method(destino, "set_owner", raiz)
		ur.add_do_reference(destino)
		ur.add_undo_method(capa.get_parent(), "remove_child", destino)
	var colocados: int = 0
	for celda in celdas:
		var escena := ConversorEdificios.escena_de(capa, celda)
		if escena == null:
			continue
		var tamano := ConversorEdificios.tamano_de(capa, celda)
		var nodo := escena.instantiate() as Node2D
		nodo.position = Vector2(celda * ConversorEdificios.LADO) + Vector2(tamano.x * 0.5, tamano.y)
		ur.add_do_method(destino, "add_child", nodo)
		ur.add_do_method(nodo, "set_owner", raiz)
		ur.add_do_reference(nodo)
		ur.add_undo_method(destino, "remove_child", nodo)
		ur.add_do_method(capa, "erase_cell", celda)
		ur.add_undo_method(
			capa,
			"set_cell",
			celda,
			capa.get_cell_source_id(celda),
			capa.get_cell_atlas_coords(celda),
			capa.get_cell_alternative_tile(celda)
		)
		colocados += 1
	ur.commit_action()
	print("Convertidos %d edificios." % colocados)
