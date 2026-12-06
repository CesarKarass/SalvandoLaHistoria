class_name ConversorEdificios
extends RefCounted
## Convierte los tiles pintados en una capa de edificios a escenas sueltas.
##
## Una `TileMapLayer` sólo ordena sus tiles entre sí: no se intercalan con el
## jugador, así que un edificio pintado nunca lo tapa. Este conversor cambia
## cada tile por su escena de `escenas/mapa_piezas/`, que sí participa del
## y-sort, y deja la capa vacía.

const LADO: int = 16
const CARPETA: String = "res://escenas/mapa_piezas"


static func convertir(capa: TileMapLayer, destino: Node2D) -> int:
	if capa.tile_set == null:
		return 0
	var colocados: int = 0
	for celda in capa.get_used_cells():
		var fuente := _fuente(capa, celda)
		if fuente == null:
			continue
		var escena := _escena(fuente.resource_name)
		if escena == null:
			push_warning("ConversorEdificios: no hay escena para '%s'" % fuente.resource_name)
			continue
		var tamano := _tamano(capa, fuente, celda)
		var nodo := escena.instantiate() as Node2D
		nodo.position = Vector2(celda * LADO) + Vector2(tamano.x * 0.5, tamano.y)
		destino.add_child(nodo)
		capa.erase_cell(celda)
		colocados += 1
	return colocados


static func escena_de(capa: TileMapLayer, celda: Vector2i) -> PackedScene:
	var fuente := _fuente(capa, celda)
	if fuente == null:
		return null
	return _escena(fuente.resource_name)


static func tamano_de(capa: TileMapLayer, celda: Vector2i) -> Vector2i:
	var fuente := _fuente(capa, celda)
	if fuente == null:
		return Vector2i.ZERO
	return _tamano(capa, fuente, celda)


static func _fuente(capa: TileMapLayer, celda: Vector2i) -> TileSetAtlasSource:
	var id := capa.get_cell_source_id(celda)
	if id == -1:
		return null
	return capa.tile_set.get_source(id) as TileSetAtlasSource


static func _tamano(capa: TileMapLayer, fuente: TileSetAtlasSource, celda: Vector2i) -> Vector2i:
	var atlas := capa.get_cell_atlas_coords(celda)
	return fuente.texture_region_size * fuente.get_tile_size_in_atlas(atlas)


static func _escena(nombre: String) -> PackedScene:
	var ruta := "%s/%s.tscn" % [CARPETA, nombre]
	if not ResourceLoader.exists(ruta):
		return null
	return load(ruta) as PackedScene
