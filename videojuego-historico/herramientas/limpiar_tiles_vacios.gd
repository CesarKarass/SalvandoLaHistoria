extends SceneTree

## Quita de los tilesets las celdas totalmente transparentes y las fuentes
## que sólo contienen transparencia. Sirve para que al pintar en el editor
## no aparezcan tiles "invisibles" que se ven como huecos.
##
## Uso: flatpak run org.godotengine.Godot --headless --path . \
##          --script res://herramientas/limpiar_tiles_vacios.gd

const RUTAS_TILESETS: Array[String] = [
	"res://arte/tilesets/tileset_colonial.tres",
	"res://arte/tilesets/tileset_niveles.tres",
]

## Vacío a propósito: el arte del dibujo (Mapa Slavando la historia.pxo.png)
## se queda en la paleta porque se usa para pintar a mano.
const DIBUJOS_FUERA: Dictionary = {}

var _uso: Dictionary = {}


func _init() -> void:
	_recoger_uso("res://escenas")
	var total_quitados: int = 0
	var fuentes_quitadas: int = 0
	for ruta: String in RUTAS_TILESETS:
		var ts: TileSet = (load(ruta) as TileSet).duplicate(true) as TileSet
		if ts == null:
			continue
		var ids: Array[int] = []
		for i: int in ts.get_source_count():
			ids.append(ts.get_source_id(i))
		for id: int in ids:
			var fuente: TileSetAtlasSource = ts.get_source(id) as TileSetAtlasSource
			if fuente == null:
				continue
			var vacios: Array[Vector2i] = []
			var usados: int = 0
			for t: int in fuente.get_tiles_count():
				var coords: Vector2i = fuente.get_tile_id(t)
				var clave: String = "%s|%d|%d,%d" % [ruta, id, coords.x, coords.y]
				if _vacio(fuente, coords):
					vacios.append(coords)
				elif _uso.has(clave):
					usados += 1
			for coords: Vector2i in vacios:
				fuente.remove_tile(coords)
			total_quitados += vacios.size()
			var dibujo: String = str(DIBUJOS_FUERA.get(ruta, ""))
			var es_dibujo: bool = dibujo != "" and fuente.texture != null \
				and fuente.texture.resource_path.get_file() == dibujo and usados == 0
			var fuente_vacia: bool = fuente.get_tiles_count() == 0 or es_dibujo
			if es_dibujo:
				print(ruta.get_file(), " src=", id, " -> dibujo fuera de la paleta")
			if fuente_vacia:
				ts.remove_source(id)
				fuentes_quitadas += 1
				print(ruta.get_file(), " src=", id, " -> fuente vacía eliminada")
		var uid_previo: String = _uid_de(ruta)
		var err: int = ResourceSaver.save(ts, ruta)
		if err == OK and uid_previo != "":
			_restaurar_uid(ruta, uid_previo)
		print(ruta.get_file(), " guardado err=", err)
	print("TILES_QUITADOS=", total_quitados, " FUENTES_QUITADAS=", fuentes_quitadas)
	quit()


func _recoger_uso(dir: String) -> void:
	var d: DirAccess = DirAccess.open(dir)
	if d == null:
		return
	d.list_dir_begin()
	var n: String = d.get_next()
	while n != "":
		if n.begins_with("."):
			n = d.get_next()
			continue
		var p: String = dir + "/" + n
		if d.current_is_dir():
			_recoger_uso(p)
		elif n.ends_with(".tscn"):
			_recoger_escena(p)
		n = d.get_next()
	d.list_dir_end()


func _recoger_escena(ruta: String) -> void:
	var ps: PackedScene = load(ruta) as PackedScene
	if ps == null:
		return
	var raiz: Node = ps.instantiate()
	var capas: Array[TileMapLayer] = []
	_recoger_capas(raiz, capas)
	for capa: TileMapLayer in capas:
		if capa.tile_set == null or capa.tile_set.resource_path == "":
			continue
		for c: Vector2i in capa.get_used_cells():
			var clave: String = "%s|%d|%d,%d" % [
				capa.tile_set.resource_path,
				capa.get_cell_source_id(c),
				capa.get_cell_atlas_coords(c).x,
				capa.get_cell_atlas_coords(c).y,
			]
			_uso[clave] = true
	raiz.free()


func _recoger_capas(nodo: Node, lista: Array[TileMapLayer]) -> void:
	if nodo is TileMapLayer:
		lista.append(nodo as TileMapLayer)
	for hijo: Node in nodo.get_children():
		_recoger_capas(hijo, lista)


func _uid_de(ruta: String) -> String:
	var f: FileAccess = FileAccess.open(ruta, FileAccess.READ)
	if f == null:
		return ""
	var primera: String = f.get_line()
	f.close()
	var i: int = primera.find("uid=\"")
	if i < 0:
		return ""
	var j: int = primera.find("\"", i + 5)
	return primera.substr(i + 5, j - i - 5)


func _restaurar_uid(ruta: String, uid: String) -> void:
	var f: FileAccess = FileAccess.open(ruta, FileAccess.READ)
	if f == null:
		return
	var texto: String = f.get_as_text()
	f.close()
	var lineas: PackedStringArray = texto.split("\n", true, 1)
	if lineas.size() < 2 or lineas[0].contains("uid="):
		return
	lineas[0] = lineas[0].replace("]", " uid=\"%s\"]" % uid)
	f = FileAccess.open(ruta, FileAccess.WRITE)
	if f == null:
		return
	f.store_string("\n".join(lineas))
	f.close()


func _vacio(fuente: TileSetAtlasSource, coords: Vector2i) -> bool:
	var region: Rect2i = fuente.get_tile_texture_region(coords, 0)
	var img: Image = fuente.texture.get_image()
	if img == null:
		return false
	if img.is_compressed():
		img.decompress()
	for y: int in region.size.y:
		for x: int in region.size.x:
			if img.get_pixel(region.position.x + x, region.position.y + y).a > 0.0:
				return false
	return true
