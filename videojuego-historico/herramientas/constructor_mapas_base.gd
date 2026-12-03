extends SceneTree
## Base de `construir_mapas_niveles.gd`: constantes del tileset y de los packs
## de Kenney y ayudantes para pintar suelos, muros, casas, objetos y puntos
## clave. No se corre sola: la extiende el constructor de los niveles.

const TILE := 16
const CAPA_MUROS := 2
const SEPARACION_KENNEY := 1
## Con la cámara en zoom 2, 10 px de letra se ven como 20 en pantalla.
const TAMANO_LETRERO := 10
const RUTA_TILESET := "res://arte/tilesets/tileset_niveles.tres"
const MAPA_GENERAL := "res://escenas/mapa_general/mapa_general.tscn"

const HOJA_COLONIAL := "res://arte/tilesets/tileset_colonial.png"
const HOJA_RPG := "res://arte/terceros/kenney_roguelike_rpg/roguelike_rpg.png"
const HOJA_INTERIOR := "res://arte/terceros/kenney_roguelike_indoors/roguelike_indoors.png"

## Fuentes del TileSet.
const COLONIAL := 0
const RPG := 1
const INTERIOR := 2

# ------------------------------------------------- tileset del proyecto (16 px)
const TIERRA: Array[Vector2i] = [
	Vector2i(0, 0),
	Vector2i(1, 0),
	Vector2i(3, 0),
	Vector2i(4, 0),
	Vector2i(5, 0),
	Vector2i(6, 0),
	Vector2i(0, 4),
	Vector2i(1, 4),
	Vector2i(2, 4),
	Vector2i(4, 4)
]
const EMPEDRADO: Array[Vector2i] = [Vector2i(0, 1), Vector2i(1, 1), Vector2i(2, 1), Vector2i(3, 1)]
const BANQUETA: Array[Vector2i] = [Vector2i(0, 2), Vector2i(1, 2), Vector2i(2, 2), Vector2i(3, 2)]
const LADRILLO_ROJO: Array[Vector2i] = [Vector2i(8, 2), Vector2i(9, 2)]
const ALERO: Array[Vector2i] = [Vector2i(10, 2), Vector2i(11, 2)]
const PIEDRA_MURO: Array[Vector2i] = [Vector2i(12, 2), Vector2i(13, 2)]
const PIEDRA_TECHO: Array[Vector2i] = [Vector2i(14, 2), Vector2i(15, 2)]
const VIA: Array[Vector2i] = [Vector2i(0, 3), Vector2i(1, 3)]
const TEJA: Array[Vector2i] = [Vector2i(2, 3), Vector2i(3, 3), Vector2i(4, 3), Vector2i(5, 3)]
const ORNATO: Array[Vector2i] = [Vector2i(6, 3), Vector2i(7, 3), Vector2i(8, 3), Vector2i(9, 3)]
const AGUA: Array[Vector2i] = [Vector2i(10, 3), Vector2i(11, 3)]

# ------------------------------------------- Kenney Roguelike RPG pack (CC0)
const PASTO: Array[Vector2i] = [Vector2i(5, 0), Vector2i(5, 1)]
const TIERRA_K: Array[Vector2i] = [Vector2i(6, 0), Vector2i(6, 1)]
const PIEDRA_GRIS: Array[Vector2i] = [Vector2i(7, 0), Vector2i(7, 1)]
const ADOQUIN: Array[Vector2i] = [Vector2i(6, 2), Vector2i(6, 3)]
const LOSA: Array[Vector2i] = [Vector2i(7, 2), Vector2i(7, 3)]
const LADRILLO_CAFE: Array[Vector2i] = [Vector2i(5, 2), Vector2i(5, 3)]
const DUELA: Array[Vector2i] = [Vector2i(1, 26)]
const GRIETA: Array[Vector2i] = [Vector2i(3, 22)]
## Esquina superior izquierda de rectángulos de 3x3 con borde (alfombras, techos).
const PANEL_GRIS := Vector2i(3, 25)
const PANEL_BEIGE := Vector2i(6, 25)
const PANEL_VERDE := Vector2i(9, 25)
const PANEL_NARANJA := Vector2i(12, 25)
const PANEL_TURQUESA := Vector2i(15, 25)
const ALFOMBRA_NARANJA := Vector2i(10, 19)
const ALFOMBRA_TURQUESA := Vector2i(10, 22)

# ------------------------------------------------ objetos de Kenney (celdas)
const ARBOL_PINO: Array[Vector2i] = [Vector2i(16, 10), Vector2i(16, 11)]
const FOGATA: Array[Vector2i] = [Vector2i(15, 8)]
const BARRIL_K: Array[Vector2i] = [Vector2i(23, 0)]
const LETRERO: Array[Vector2i] = [Vector2i(19, 0)]
const MESA_LARGA: Array[Vector2i] = [Vector2i(26, 4), Vector2i(27, 4), Vector2i(28, 4)]
const VENTANA_ALTA: Array[Vector2i] = [Vector2i(41, 3)]
const COLUMNA: Array[Vector2i] = [Vector2i(20, 18), Vector2i(20, 19), Vector2i(20, 20)]
const ESTANTE: Array[Vector2i] = [
	Vector2i(45, 12),
	Vector2i(46, 12),
	Vector2i(47, 12),
	Vector2i(48, 12),
	Vector2i(49, 12),
	Vector2i(50, 12),
	Vector2i(45, 13),
	Vector2i(46, 13),
	Vector2i(47, 13),
	Vector2i(48, 13),
	Vector2i(49, 13),
	Vector2i(50, 13)
]
const PUERTA_DOBLE: Array[Vector2i] = [
	Vector2i(31, 5), Vector2i(32, 5), Vector2i(31, 6), Vector2i(32, 6)
]
# Kenney Roguelike Indoors (CC0)
const CURUL: Array[Vector2i] = [Vector2i(4, 7), Vector2i(5, 7), Vector2i(6, 7), Vector2i(7, 7)]
const MESA_PRESIDENCIA: Array[Vector2i] = [
	Vector2i(16, 8),
	Vector2i(17, 8),
	Vector2i(18, 8),
	Vector2i(16, 9),
	Vector2i(17, 9),
	Vector2i(18, 9)
]
const MESA_TRIBUNA: Array[Vector2i] = [Vector2i(0, 9), Vector2i(1, 9), Vector2i(2, 9)]
const CANDELABRO: Array[Vector2i] = [Vector2i(20, 4), Vector2i(20, 5)]
const RETRATO_VERDE: Array[Vector2i] = [Vector2i(19, 15), Vector2i(19, 16)]
const RETRATO_NARANJA: Array[Vector2i] = [Vector2i(20, 15), Vector2i(20, 16)]
const RETRATO_TURQUESA: Array[Vector2i] = [Vector2i(21, 15), Vector2i(21, 16)]
const ACTA_ENMARCADA: Array[Vector2i] = [Vector2i(20, 12), Vector2i(21, 12)]
const ALFOMBRA_PASILLO: Array[Vector2i] = [Vector2i(23, 1), Vector2i(24, 1), Vector2i(25, 1)]

# --------------------------------------------------- arte del proyecto (PNG)
const ARTE_IGLESIA := "res://arte/edificios/iglesia.png"
const ARTE_CASA_ADOBE := "res://arte/edificios/casa_adobe.png"
const ARTE_CASA_BLANCA := "res://arte/edificios/casa_blanca.png"
const ARTE_FUENTE := "res://arte/decoracion/fuente.png"
const ARTE_ARBOL := "res://arte/decoracion/arbol.png"
const ARTE_CACTUS := "res://arte/decoracion/cactus_grande.png"
const ARTE_ROCAS := "res://arte/decoracion/rocas.png"
const ARTE_CAJAS := "res://arte/decoracion/cajas_y_barriles.png"
const ARTE_MADERA := "res://arte/decoracion/pila_de_madera.png"
const ARTE_FAROLA := "res://arte/objetos/farola.png"
const ARTE_BARRIL := "res://arte/objetos/barril.png"
const ARTE_CAMPANA := "res://arte/objetos/campana_con_cuerda.png"
const ARTE_COSTAL := "res://arte/objetos/costal.png"

const ESCENA_JUGADOR := "res://escenas/personajes/jugador/jugador.tscn"
const ESCENA_HUD := "res://escenas/interfaz/hud/hud.tscn"
const ESCENA_MALETIN := "res://escenas/interfaz/maletin/maletin.tscn"
const ESCENA_PAUSA := "res://escenas/interfaz/menus/menu_pausa.tscn"
const ESCENA_TACTIL := "res://escenas/interfaz/controles_tactiles/controles_tactiles.tscn"
const ESCENA_RECOGIBLE := "res://escenas/objetos/objeto_recogible.tscn"
const ESCENA_MESA := "res://escenas/objetos/mesa_fabricacion.tscn"
const SCRIPT_APARICION_UNICA := "res://codigo/objetos/aparicion_herramienta_unica.gd"

var _tileset: TileSet
var _raiz: Node2D
var _suelo: TileMapLayer
var _detalle: TileMapLayer
var _objetos: Node2D
var _ancho: int = 0
var _alto: int = 0
var _rng := RandomNumberGenerator.new()
## Celdas que ya tienen uso (calles, plazas, zonas clave): ahí no se ponen casas.
var _reservado: Dictionary = {}
var _atlas_cache: Dictionary = {}

# ================================================================== tileset


func _crear_tileset() -> TileSet:
	var ts := TileSet.new()
	ts.tile_size = Vector2i(TILE, TILE)
	_agregar_fuente(ts, COLONIAL, HOJA_COLONIAL, 0)
	_agregar_fuente(ts, RPG, HOJA_RPG, SEPARACION_KENNEY)
	_agregar_fuente(ts, INTERIOR, HOJA_INTERIOR, SEPARACION_KENNEY)
	return ts


func _agregar_fuente(ts: TileSet, id: int, ruta: String, separacion: int) -> void:
	var textura := load(ruta) as Texture2D
	var fuente := TileSetAtlasSource.new()
	fuente.texture = textura
	fuente.texture_region_size = Vector2i(TILE, TILE)
	fuente.separation = Vector2i(separacion, separacion)
	var columnas := (textura.get_width() + separacion) / (TILE + separacion)
	var filas := (textura.get_height() + separacion) / (TILE + separacion)
	for y in filas:
		for x in columnas:
			fuente.create_tile(Vector2i(x, y))
	ts.add_source(fuente, id)


# ============================================================ escena común


func _guardar(raiz: Node2D, ruta: String) -> String:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(ruta.get_base_dir()))
	var paquete := PackedScene.new()
	var err := paquete.pack(raiz)
	if err == OK:
		err = ResourceSaver.save(paquete, ruta)
	raiz.free()
	return (
		"%s=%s (%dx%d)"
		% [ruta.get_file().get_basename(), "OK" if err == OK else str(err), _ancho, _alto]
	)


## Arma el esqueleto de un nivel: raíz con su script, capas de suelo, perímetro,
## capa de objetos con el jugador, puntos de aparición, salida e interfaz.
func _nueva_escena(
	nombre: String,
	script: String,
	ancho: int,
	alto: int,
	aparicion: Vector2i,
	salida: Rect2i,
	spawn_regreso: String,
	semilla: int
) -> void:
	_ancho = ancho
	_alto = alto
	_rng.seed = semilla
	_reservado.clear()
	_raiz = Node2D.new()
	_raiz.name = nombre
	_raiz.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_raiz.set_script(load(script))
	_raiz.set("use_timer", false)

	var puntos := _nodo(_raiz, "PuntosDeAparicion")
	var inicial := Marker2D.new()
	inicial.name = "AparicionInicial"
	inicial.position = _centro(aparicion)
	_agregar(puntos, inicial)

	_suelo = TileMapLayer.new()
	_suelo.name = "CapaSuelo"
	_suelo.z_index = -10
	_suelo.tile_set = _tileset
	_agregar(_raiz, _suelo)
	_detalle = TileMapLayer.new()
	_detalle.name = "CapaDetalles"
	_detalle.z_index = -9
	_detalle.tile_set = _tileset
	_agregar(_raiz, _detalle)

	var perimetro := StaticBody2D.new()
	perimetro.name = "Perimetro"
	perimetro.collision_layer = CAPA_MUROS
	perimetro.collision_mask = 0
	_agregar(_raiz, perimetro)
	var w := float(ancho * TILE)
	var h := float(alto * TILE)
	_forma(perimetro, "MuroNorte", Rect2(0, -16, w, 16))
	_forma(perimetro, "MuroSur", Rect2(0, h, w, 16))
	_forma(perimetro, "MuroOeste", Rect2(-16, 0, 16, h))
	_forma(perimetro, "MuroEste", Rect2(w, 0, 16, h))

	_objetos = _nodo(_raiz, "CapaObjetos")
	_objetos.y_sort_enabled = true
	var jugador := (load(ESCENA_JUGADOR) as PackedScene).instantiate() as Node2D
	jugador.name = "Jugador"
	jugador.position = _centro(aparicion)
	_agregar(_objetos, jugador)

	_nodo(_raiz, "PuntosClave")

	var entrada := Area2D.new()
	entrada.name = "Salida"
	entrada.set_script(load("res://codigo/niveles/entrada_evento.gd"))
	entrada.set("scene_path", MAPA_GENERAL)
	entrada.set("spawn_id", spawn_regreso)
	entrada.position = Vector2(salida.get_center() * TILE)
	_agregar(_raiz, entrada)
	var forma := CollisionShape2D.new()
	forma.name = "Colision"
	var rect := RectangleShape2D.new()
	rect.size = Vector2(salida.size * TILE)
	forma.shape = rect
	_agregar(entrada, forma)
	var etiqueta := Label.new()
	etiqueta.name = "Label"
	etiqueta.text = "Mapa general"
	etiqueta.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	etiqueta.add_theme_font_size_override("font_size", TAMANO_LETRERO)
	etiqueta.position = Vector2(-60, -float(salida.size.y * TILE) / 2.0 - 26.0)
	etiqueta.size = Vector2(120, 24)
	_agregar(entrada, etiqueta)
	_reservar(Rect2i(aparicion - Vector2i(4, 4), Vector2i(9, 9)))
	_reservar(salida.grow(2))


func _interfaz() -> void:
	for par: Array in [
		["HUD", ESCENA_HUD],
		["Maletin", ESCENA_MALETIN],
		["MenuPausa", ESCENA_PAUSA],
		["ControlesTactiles", ESCENA_TACTIL]
	]:
		var nodo := (load(par[1]) as PackedScene).instantiate()
		nodo.name = par[0]
		_agregar(_raiz, nodo)


func _nodo(padre: Node, nombre: String) -> Node2D:
	var n := Node2D.new()
	n.name = nombre
	_agregar(padre, n)
	return n


func _agregar(padre: Node, hijo: Node) -> void:
	padre.add_child(hijo)
	hijo.owner = _raiz


func _forma(cuerpo: Node, nombre: String, rect: Rect2) -> void:
	var forma := CollisionShape2D.new()
	forma.name = nombre
	var r := RectangleShape2D.new()
	r.size = rect.size
	forma.shape = r
	forma.position = rect.get_center() - (cuerpo as Node2D).position
	_agregar(cuerpo, forma)


func _centro(celda: Vector2i) -> Vector2:
	return Vector2(celda * TILE) + Vector2(TILE / 2.0, TILE / 2.0)


func _punto_clave(nombre: String, celda: Vector2i) -> void:
	var m := Marker2D.new()
	m.name = nombre
	m.position = _centro(celda)
	_agregar(_raiz.get_node("PuntosClave"), m)
	_reservar(Rect2i(celda - Vector2i(3, 3), Vector2i(7, 7)))


func _reservar(r: Rect2i) -> void:
	for y in range(r.position.y, r.end.y):
		for x in range(r.position.x, r.end.x):
			_reservado[Vector2i(x, y)] = true


func _libre(r: Rect2i) -> bool:
	if r.position.x < 1 or r.position.y < 1 or r.end.x > _ancho - 1 or r.end.y > _alto - 1:
		return false
	for y in range(r.position.y, r.end.y):
		for x in range(r.position.x, r.end.x):
			if _reservado.has(Vector2i(x, y)):
				return false
	return true


# ================================================================== pintura


func _al_azar(lista: Array[Vector2i]) -> Vector2i:
	return lista[_rng.randi_range(0, lista.size() - 1)]


func _celda(capa: TileMapLayer, fuente: int, x: int, y: int, lista: Array[Vector2i]) -> void:
	if x < 0 or y < 0 or x >= _ancho or y >= _alto:
		return
	capa.set_cell(Vector2i(x, y), fuente, _al_azar(lista))


func _rect(fuente: int, r: Rect2i, lista: Array[Vector2i], capa: TileMapLayer = null) -> void:
	var destino := _suelo if capa == null else capa
	for y in range(r.position.y, r.end.y):
		for x in range(r.position.x, r.end.x):
			_celda(destino, fuente, x, y, lista)


## Rectángulo con borde a partir de un bloque de 3x3 de la hoja (alfombra, panel).
func _nueve(fuente: int, base: Vector2i, r: Rect2i, capa: TileMapLayer = null) -> void:
	var destino := _detalle if capa == null else capa
	for y in range(r.position.y, r.end.y):
		for x in range(r.position.x, r.end.x):
			var cx := 0 if x == r.position.x else (2 if x == r.end.x - 1 else 1)
			var cy := 0 if y == r.position.y else (2 if y == r.end.y - 1 else 1)
			destino.set_cell(Vector2i(x, y), fuente, base + Vector2i(cx, cy))


## Calle o camino recto de `grosor` tiles entre dos celdas (también en diagonal).
func _camino(
	fuente: int, desde: Vector2i, hasta: Vector2i, grosor: int, lista: Array[Vector2i]
) -> void:
	var pasos := maxi(absi(hasta.x - desde.x), absi(hasta.y - desde.y))
	for i in pasos + 1:
		var t := float(i) / float(maxi(1, pasos))
		var c := Vector2i(roundi(lerpf(desde.x, hasta.x, t)), roundi(lerpf(desde.y, hasta.y, t)))
		var r := Rect2i(c - Vector2i(grosor / 2, grosor / 2), Vector2i(grosor, grosor))
		_rect(fuente, r, lista)
		_reservar(r)


## Muro: tapa vista desde arriba y, en las últimas `filas_cara` filas, la cara.
func _muro(
	padre: Node,
	nombre: String,
	r: Rect2i,
	tapa: Array[Vector2i],
	cara: Array[Vector2i],
	filas_cara: int = 1,
	fuente_tapa: int = COLONIAL,
	fuente_cara: int = COLONIAL,
	capa_tapa: TileMapLayer = null
) -> StaticBody2D:
	for y in range(r.position.y, r.end.y):
		var es_cara := y >= r.end.y - filas_cara
		for x in range(r.position.x, r.end.x):
			if es_cara:
				_celda(_suelo, fuente_cara, x, y, cara)
			else:
				_celda(_suelo if capa_tapa == null else capa_tapa, fuente_tapa, x, y, tapa)
	_reservar(r)
	return _cuerpo(padre, nombre, r)


func _cuerpo(padre: Node, nombre: String, r: Rect2i) -> StaticBody2D:
	var cuerpo := StaticBody2D.new()
	cuerpo.name = nombre
	cuerpo.collision_layer = CAPA_MUROS
	cuerpo.collision_mask = 0
	var mundo := Rect2(r.position * TILE, r.size * TILE)
	cuerpo.position = mundo.get_center()
	_agregar(padre, cuerpo)
	_forma(cuerpo, "Colision", mundo)
	return cuerpo


## Casa vista desde arriba: techo con borde (panel de color o teja) y cara de muro.
func _casa(padre: Node, nombre: String, r: Rect2i, techo: Vector2i, cara: Array[Vector2i]) -> void:
	var techo_r := Rect2i(r.position, Vector2i(r.size.x, r.size.y - 2))
	if techo.x < 0:
		_rect(COLONIAL, techo_r, TEJA)
	else:
		_nueve(RPG, techo, techo_r, _suelo)
	_rect(COLONIAL, Rect2i(r.position.x, r.end.y - 2, r.size.x, 2), cara)
	_reservar(r.grow(1))
	_cuerpo(padre, nombre, r)


# ================================================================== objetos


func _atlas(fuente: int, celda: Vector2i) -> AtlasTexture:
	var clave := "%d:%d:%d" % [fuente, celda.x, celda.y]
	if _atlas_cache.has(clave):
		return _atlas_cache[clave]
	var tex := AtlasTexture.new()
	tex.atlas = load(HOJA_RPG if fuente == RPG else HOJA_INTERIOR) as Texture2D
	var paso := TILE + SEPARACION_KENNEY
	tex.region = Rect2(celda.x * paso, celda.y * paso, TILE, TILE)
	_atlas_cache[clave] = tex
	return tex


## Objeto armado con celdas de Kenney (`columnas` de ancho), con los pies en `pies`.
## Si `colision` no es cero, es un cuerpo sólido de ese tamaño sobre los pies.
func _objeto_k(
	padre: Node,
	nombre: String,
	fuente: int,
	celdas: Array[Vector2i],
	columnas: int,
	pies: Vector2,
	colision: Vector2 = Vector2.ZERO
) -> Node2D:
	var nodo: Node2D
	if colision != Vector2.ZERO:
		var cuerpo := StaticBody2D.new()
		cuerpo.collision_layer = CAPA_MUROS
		cuerpo.collision_mask = 0
		nodo = cuerpo
	else:
		nodo = Node2D.new()
	nodo.name = nombre
	nodo.position = pies
	_agregar(padre, nodo)
	var filas := int(ceil(float(celdas.size()) / float(columnas)))
	for i in celdas.size():
		var s := Sprite2D.new()
		s.name = "Pieza%d" % i
		s.texture = _atlas(fuente, celdas[i])
		var col := i % columnas
		var fila := i / columnas
		s.position = Vector2(
			col * TILE - columnas * TILE / 2.0 + TILE / 2.0, -(filas - fila) * TILE + TILE / 2.0
		)
		_agregar(nodo, s)
	if colision != Vector2.ZERO:
		_forma(nodo, "Colision", Rect2(pies - Vector2(colision.x / 2.0, colision.y), colision))
	return nodo


## Objeto con arte del proyecto (PNG a escala del juego), con los pies en `pies`.
func _objeto_arte(
	padre: Node, nombre: String, ruta: String, pies: Vector2, colision: Vector2 = Vector2.ZERO
) -> Node2D:
	var tex := load(ruta) as Texture2D
	var nodo: Node2D
	if colision != Vector2.ZERO:
		var cuerpo := StaticBody2D.new()
		cuerpo.collision_layer = CAPA_MUROS
		cuerpo.collision_mask = 0
		nodo = cuerpo
	else:
		nodo = Node2D.new()
	nodo.name = nombre
	nodo.position = pies
	_agregar(padre, nodo)
	var s := Sprite2D.new()
	s.name = "Sprite2D"
	s.texture = tex
	s.offset = Vector2(0, -tex.get_height() / 2.0)
	_agregar(nodo, s)
	if colision != Vector2.ZERO:
		_forma(nodo, "Colision", Rect2(pies - Vector2(colision.x / 2.0, colision.y), colision))
	return nodo


func _recogible(nombre: String, ruta_item: String, celda: Vector2i, unica: bool = false) -> void:
	var nodo := (load(ESCENA_RECOGIBLE) as PackedScene).instantiate() as Area2D
	if unica:
		nodo.set_script(load(SCRIPT_APARICION_UNICA))
	nodo.name = nombre
	nodo.set("item", load(ruta_item))
	nodo.position = _centro(celda)
	_agregar(_objetos, nodo)
	_reservar(Rect2i(celda - Vector2i(2, 2), Vector2i(5, 5)))


func _mesa(nombre: String, ruta_receta: String, celda: Vector2i) -> void:
	var nodo := (load(ESCENA_MESA) as PackedScene).instantiate() as Area2D
	nodo.name = nombre
	nodo.set("receta", load(ruta_receta))
	nodo.position = _centro(celda)
	_agregar(_objetos, nodo)
	_reservar(Rect2i(celda - Vector2i(2, 2), Vector2i(5, 5)))


func _px(celda: Vector2i) -> Vector2:
	return Vector2(celda * TILE) + Vector2(TILE / 2.0, TILE)

# =========================================== Nivel 2: Congreso, 5-feb-1857
