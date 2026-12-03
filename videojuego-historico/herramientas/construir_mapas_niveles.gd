extends SceneTree
## Genera los mapas de los niveles 2, 3 y 5 (plan maestro, sección 3) con tiles
## de 16 px del proyecto y de los packs CC0 de Kenney (`arte/terceros/`):
##   - Nivel 2: Palacio Nacional, salón de sesiones del Congreso (1857).
##   - Nivel 3: Guanajuato en cañada, Alhóndiga de Granaditas (1810).
##   - Nivel 5: Plaza de la Convergencia (de noche, cuatro épocas).
##
## Cada corrida rehace las tres escenas desde cero, así que no hay que editar
## a mano lo que se genera aquí: se cambia este script y se vuelve a correr.
## Los mapas son placeholders; la lógica de cada nivel va en su script.
##
## Uso (desde videojuego-historico/):
##   godot --headless --path . -s res://herramientas/construir_mapas_niveles.gd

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
const TIERRA: Array[Vector2i] = [Vector2i(0, 0), Vector2i(1, 0), Vector2i(3, 0), Vector2i(4, 0),
	Vector2i(5, 0), Vector2i(6, 0), Vector2i(0, 4), Vector2i(1, 4), Vector2i(2, 4), Vector2i(4, 4)]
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
const ESTANTE: Array[Vector2i] = [Vector2i(45, 12), Vector2i(46, 12), Vector2i(47, 12), Vector2i(48, 12),
	Vector2i(49, 12), Vector2i(50, 12), Vector2i(45, 13), Vector2i(46, 13), Vector2i(47, 13), Vector2i(48, 13),
	Vector2i(49, 13), Vector2i(50, 13)]
const PUERTA_DOBLE: Array[Vector2i] = [Vector2i(31, 5), Vector2i(32, 5), Vector2i(31, 6), Vector2i(32, 6)]
# Kenney Roguelike Indoors (CC0)
const CURUL: Array[Vector2i] = [Vector2i(4, 7), Vector2i(5, 7), Vector2i(6, 7), Vector2i(7, 7)]
const MESA_PRESIDENCIA: Array[Vector2i] = [Vector2i(16, 8), Vector2i(17, 8), Vector2i(18, 8),
	Vector2i(16, 9), Vector2i(17, 9), Vector2i(18, 9)]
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


func _initialize() -> void:
	_tileset = _crear_tileset()
	var err := ResourceSaver.save(_tileset, RUTA_TILESET)
	_tileset = load(RUTA_TILESET) as TileSet
	var resultados: Array[String] = ["tileset=%s" % ("OK" if err == OK else str(err))]
	resultados.append(_guardar(_nivel_2(), "res://escenas/niveles/nivel_02_congreso_1857/nivel_02_congreso_1857.tscn"))
	resultados.append(_guardar(_nivel_3(), "res://escenas/niveles/nivel_03_alhondiga_granaditas/nivel_03_alhondiga_granaditas.tscn"))
	resultados.append(_guardar(_nivel_5(), "res://escenas/niveles/nivel_05_convergencia/nivel_05_convergencia.tscn"))
	print("construir_mapas_niveles: ", ", ".join(resultados))
	quit(0)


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
	return "%s=%s (%dx%d)" % [ruta.get_file().get_basename(), "OK" if err == OK else str(err), _ancho, _alto]


## Arma el esqueleto de un nivel: raíz con su script, capas de suelo, perímetro,
## capa de objetos con el jugador, puntos de aparición, salida e interfaz.
func _nueva_escena(nombre: String, script: String, ancho: int, alto: int, aparicion: Vector2i,
		salida: Rect2i, spawn_regreso: String, semilla: int) -> void:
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
	for par: Array in [["HUD", ESCENA_HUD], ["Maletin", ESCENA_MALETIN],
			["MenuPausa", ESCENA_PAUSA], ["ControlesTactiles", ESCENA_TACTIL]]:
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
func _camino(fuente: int, desde: Vector2i, hasta: Vector2i, grosor: int, lista: Array[Vector2i]) -> void:
	var pasos := maxi(absi(hasta.x - desde.x), absi(hasta.y - desde.y))
	for i in pasos + 1:
		var t := float(i) / float(maxi(1, pasos))
		var c := Vector2i(roundi(lerpf(desde.x, hasta.x, t)), roundi(lerpf(desde.y, hasta.y, t)))
		var r := Rect2i(c - Vector2i(grosor / 2, grosor / 2), Vector2i(grosor, grosor))
		_rect(fuente, r, lista)
		_reservar(r)


## Muro: tapa vista desde arriba y, en las últimas `filas_cara` filas, la cara.
func _muro(padre: Node, nombre: String, r: Rect2i, tapa: Array[Vector2i], cara: Array[Vector2i],
		filas_cara: int = 1, fuente_tapa: int = COLONIAL, fuente_cara: int = COLONIAL,
		capa_tapa: TileMapLayer = null) -> StaticBody2D:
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
func _objeto_k(padre: Node, nombre: String, fuente: int, celdas: Array[Vector2i], columnas: int,
		pies: Vector2, colision: Vector2 = Vector2.ZERO) -> Node2D:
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
		s.position = Vector2(col * TILE - columnas * TILE / 2.0 + TILE / 2.0,
				-(filas - fila) * TILE + TILE / 2.0)
		_agregar(nodo, s)
	if colision != Vector2.ZERO:
		_forma(nodo, "Colision", Rect2(pies - Vector2(colision.x / 2.0, colision.y), colision))
	return nodo


## Objeto con arte del proyecto (PNG a escala del juego), con los pies en `pies`.
func _objeto_arte(padre: Node, nombre: String, ruta: String, pies: Vector2,
		colision: Vector2 = Vector2.ZERO) -> Node2D:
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

## Palacio Nacional: plaza al sur, fachada de tezontle con la puerta principal,
## patio con arcadas y, al norte, el salón de sesiones del Congreso con el
## archivo (oeste) y el taller del carpintero (este). 176x104 tiles.
func _nivel_2() -> Node2D:
	const ANCHO := 176
	const ALTO := 104
	_nueva_escena("Nivel02Congreso1857", "res://escenas/niveles/nivel_02_congreso_1857/nivel_02_congreso_1857.gd",
			ANCHO, ALTO, Vector2i(88, 96), Rect2i(84, 101, 8, 3), "AparicionDesdeNivel2", 1857)
	var edificio := _nodo(_objetos, "Palacio")

	# Suelos: plaza de empedrado, interiores de losa, corredores con ornato.
	_rect(COLONIAL, Rect2i(0, 84, ANCHO, ALTO - 84), EMPEDRADO)
	_rect(COLONIAL, Rect2i(0, 84, ANCHO, 2), BANQUETA)
	_rect(RPG, Rect2i(0, 0, ANCHO, 84), LOSA)
	_rect(COLONIAL, Rect2i(52, 42, 72, 38), ORNATO)
	_rect(RPG, Rect2i(60, 50, 56, 22), ADOQUIN)
	_rect(RPG, Rect2i(40, 4, 96, 36), DUELA)
	_rect(RPG, Rect2i(126, 44, 44, 34), PASTO)

	# Muros exteriores: norte, oeste, este y la fachada de tezontle con la puerta.
	_muro(edificio, "MuroNorte", Rect2i(4, 2, 168, 2), PIEDRA_TECHO, PIEDRA_MURO)
	_muro(edificio, "MuroOeste", Rect2i(4, 4, 2, 76), PIEDRA_TECHO, PIEDRA_TECHO, 0)
	_muro(edificio, "MuroEste", Rect2i(170, 4, 2, 76), PIEDRA_TECHO, PIEDRA_TECHO, 0)
	_muro(edificio, "FachadaOeste", Rect2i(4, 80, 80, 4), PIEDRA_TECHO, LADRILLO_ROJO, 2)
	_muro(edificio, "FachadaEste", Rect2i(92, 80, 80, 4), PIEDRA_TECHO, LADRILLO_ROJO, 2)
	_rect(COLONIAL, Rect2i(84, 80, 8, 4), ORNATO)
	_reservar(Rect2i(84, 76, 8, 12))

	# Muro que separa el ala norte (archivo, salón, taller) del patio.
	_muro(edificio, "MuroAlaNorte1", Rect2i(6, 40, 12, 2), PIEDRA_TECHO, PIEDRA_MURO)
	_muro(edificio, "MuroAlaNorte2", Rect2i(22, 40, 63, 2), PIEDRA_TECHO, PIEDRA_MURO)
	_muro(edificio, "MuroAlaNorte3", Rect2i(91, 40, 59, 2), PIEDRA_TECHO, PIEDRA_MURO)
	_muro(edificio, "MuroAlaNorte4", Rect2i(154, 40, 16, 2), PIEDRA_TECHO, PIEDRA_MURO)
	# Paredes del salón (con una puerta lateral al archivo).
	_muro(edificio, "SalonOeste1", Rect2i(38, 4, 2, 24), PIEDRA_TECHO, PIEDRA_TECHO, 0)
	_muro(edificio, "SalonOeste2", Rect2i(38, 31, 2, 9), PIEDRA_TECHO, PIEDRA_TECHO, 0)
	_muro(edificio, "SalonEste", Rect2i(136, 4, 2, 36), PIEDRA_TECHO, PIEDRA_TECHO, 0)
	# Oficinas del ala oeste.
	_muro(edificio, "OficinasMuro1", Rect2i(6, 60, 20, 2), PIEDRA_TECHO, PIEDRA_MURO)
	_muro(edificio, "OficinasMuro2", Rect2i(30, 60, 20, 2), PIEDRA_TECHO, PIEDRA_MURO)

	_salon_de_sesiones(edificio)
	_archivo(edificio)
	_taller(edificio)
	_patio(edificio)
	_plaza_del_palacio(edificio)

	# Ala oeste: oficinas con escritorios.
	for i in 4:
		var x := 12 + i * 10
		_objeto_k(edificio, "EscritorioOficina%d" % i, INTERIOR, MESA_TRIBUNA, 3, _px(Vector2i(x, 50)), Vector2(44, 12))
		_objeto_k(edificio, "EscritorioOficinaSur%d" % i, INTERIOR, MESA_TRIBUNA, 3, _px(Vector2i(x, 70)), Vector2(44, 12))
	_recogible("RecogibleCabezaDeHierro", "res://datos/objetos/cabeza_de_hierro.tres", Vector2i(44, 74))

	_punto_clave("MesaPresidencia", Vector2i(88, 15))
	_punto_clave("LugarGomezFarias", Vector2i(80, 17))
	_punto_clave("LugarOidor", Vector2i(88, 17))
	_punto_clave("LugarComonfort", Vector2i(96, 17))
	_punto_clave("TribunaOeste", Vector2i(50, 14))
	_punto_clave("TribunaEste", Vector2i(126, 14))
	_punto_clave("Archivo", Vector2i(20, 32))
	_punto_clave("Taller", Vector2i(154, 24))
	_punto_clave("PatioPrincipal", Vector2i(88, 66))
	_punto_clave("Oficinas", Vector2i(28, 66))
	_punto_clave("Jardin", Vector2i(146, 60))
	_interfaz()
	return _raiz


func _salon_de_sesiones(padre: Node2D) -> void:
	var salon := _nodo(padre, "SalonDeSesiones")
	# Estrado con la mesa de la presidencia, el dosel (retratos y acta) y candelabros.
	_nueve(RPG, ALFOMBRA_NARANJA, Rect2i(76, 5, 25, 10))
	_objeto_k(salon, "MesaDeLaPresidencia", INTERIOR, MESA_PRESIDENCIA, 3, _px(Vector2i(88, 12)), Vector2(44, 20))
	_objeto_k(salon, "ActaDeIndependencia", INTERIOR, ACTA_ENMARCADA, 2, _px(Vector2i(88, 5)))
	_objeto_k(salon, "RetratoOeste", INTERIOR, RETRATO_VERDE, 1, _px(Vector2i(82, 5)))
	_objeto_k(salon, "RetratoEste", INTERIOR, RETRATO_TURQUESA, 1, _px(Vector2i(94, 5)))
	_objeto_k(salon, "CandelabroOeste", INTERIOR, CANDELABRO, 1, _px(Vector2i(84, 11)), Vector2(10, 8))
	_objeto_k(salon, "CandelabroEste", INTERIOR, CANDELABRO, 1, _px(Vector2i(92, 11)), Vector2(10, 8))
	# Pasillo central con alfombra, de la puerta al estrado.
	for y in range(15, 40):
		for i in 3:
			_detalle.set_cell(Vector2i(87 + i, y), INTERIOR, ALFOMBRA_PASILLO[i])
	_reservar(Rect2i(84, 14, 9, 30))
	# Curules en semicírculo: las filas lejanas son más largas.
	for fila in 7:
		var y := 19 + fila * 3
		var por_lado := 2 + fila / 2
		for i in por_lado:
			var x_oeste := 84 - (i + 1) * 5 + 1
			var x_este := 92 + i * 5
			_objeto_k(salon, "CurulO%d_%d" % [fila, i], INTERIOR, CURUL, 4, _px(Vector2i(x_oeste + 2, y)), Vector2(60, 10))
			_objeto_k(salon, "CurulE%d_%d" % [fila, i], INTERIOR, CURUL, 4, _px(Vector2i(x_este + 2, y)), Vector2(60, 10))
	# Tribunas y galerías del público.
	_nueve(RPG, ALFOMBRA_TURQUESA, Rect2i(44, 9, 9, 6))
	_nueve(RPG, ALFOMBRA_TURQUESA, Rect2i(123, 9, 9, 6))
	_objeto_k(salon, "TribunaOesteMesa", INTERIOR, MESA_TRIBUNA, 3, _px(Vector2i(48, 11)), Vector2(44, 12))
	_objeto_k(salon, "TribunaEsteMesa", INTERIOR, MESA_TRIBUNA, 3, _px(Vector2i(127, 11)), Vector2(44, 12))
	_nueve(RPG, PANEL_GRIS, Rect2i(40, 18, 6, 21))
	_nueve(RPG, PANEL_GRIS, Rect2i(130, 18, 6, 21))
	for i in 4:
		_objeto_k(salon, "RetratoGaleriaO%d" % i, INTERIOR, RETRATO_NARANJA, 1, _px(Vector2i(42 + (i % 2) * 2, 20 + i * 5)))
		_objeto_k(salon, "RetratoGaleriaE%d" % i, INTERIOR, RETRATO_VERDE, 1, _px(Vector2i(132 + (i % 2) * 2, 20 + i * 5)))
	_recogible("RecogibleMangoDeMadera", "res://datos/objetos/mango_de_madera.tres", Vector2i(60, 38))
	_punto_clave("GaleriaOeste", Vector2i(43, 36))
	_punto_clave("GaleriaEste", Vector2i(133, 36))


func _archivo(padre: Node2D) -> void:
	var archivo := _nodo(padre, "Archivo")
	_rect(RPG, Rect2i(6, 4, 32, 36), LADRILLO_CAFE)
	for fila in 6:
		for col in 2:
			var x := 9 + col * 14
			_objeto_k(archivo, "Estante%d_%d" % [fila, col], RPG, ESTANTE, 6,
					_px(Vector2i(x + 3, 8 + fila * 4)), Vector2(94, 12))
	_recogible("AparicionPalanca", "res://datos/objetos/palanca.tres", Vector2i(30, 36), true)


func _taller(padre: Node2D) -> void:
	var taller := _nodo(padre, "TallerDelCarpintero")
	_rect(RPG, Rect2i(138, 4, 32, 36), TIERRA_K)
	_objeto_k(taller, "BancoDeTrabajo", RPG, MESA_LARGA, 3, _px(Vector2i(150, 12)), Vector2(44, 12))
	_objeto_arte(taller, "PilaDeMadera", ARTE_MADERA, _px(Vector2i(162, 9)), Vector2(56, 14))
	_objeto_arte(taller, "CajasYBarriles", ARTE_CAJAS, _px(Vector2i(146, 34)), Vector2(100, 16))
	_objeto_k(taller, "Barril1", RPG, BARRIL_K, 1, _px(Vector2i(166, 30)), Vector2(12, 8))
	_objeto_k(taller, "Barril2", RPG, BARRIL_K, 1, _px(Vector2i(166, 33)), Vector2(12, 8))
	_mesa("MesaDelCarpintero", "res://datos/recetas/martillo.tres", Vector2i(150, 18))
	_recogible("AparicionMartillo", "res://datos/objetos/martillo.tres", Vector2i(160, 20), true)


func _patio(padre: Node2D) -> void:
	var patio := _nodo(padre, "PatioPrincipal")
	_objeto_arte(patio, "Fuente", ARTE_FUENTE, _px(Vector2i(88, 62)), Vector2(100, 26))
	# Arcadas: columnas cada 4 tiles alrededor del patio.
	var n := 0
	for x in range(60, 117, 4):
		for y: int in [50, 71]:
			_objeto_k(patio, "Columna%02d" % n, RPG, COLUMNA, 1, _px(Vector2i(x, y)), Vector2(12, 8))
			n += 1
	for y in range(54, 71, 4):
		for x: int in [60, 115]:
			_objeto_k(patio, "Columna%02d" % n, RPG, COLUMNA, 1, _px(Vector2i(x, y)), Vector2(12, 8))
			n += 1
	# Jardín del ala este.
	for i in 8:
		var c := Vector2i(130 + (i % 4) * 10, 48 + (i / 4) * 20)
		_objeto_arte(patio, "ArbolJardin%d" % i, ARTE_ARBOL, _px(c), Vector2(20, 12))


func _plaza_del_palacio(padre: Node2D) -> void:
	var plaza := _nodo(padre, "PlazaDeLaConstitucion")
	for i in 10:
		var x := 8 + i * 18
		if absi(x - 88) < 8:
			continue
		_objeto_arte(plaza, "Farola%d" % i, ARTE_FAROLA, _px(Vector2i(x, 87)), Vector2(10, 8))
		if absi(x + 4 - 88) > 12:
			_objeto_arte(plaza, "ArbolPlaza%d" % i, ARTE_ARBOL, _px(Vector2i(x + 4, 99)), Vector2(20, 12))
	_objeto_k(plaza, "PuertaPrincipal", RPG, PUERTA_DOBLE, 2, _px(Vector2i(80, 83)))
	_objeto_k(plaza, "PuertaPrincipal2", RPG, PUERTA_DOBLE, 2, _px(Vector2i(95, 83)))


# =================================== Nivel 3: Guanajuato, 28-sep-1810

## Ciudad minera en cañada: río al fondo, calle baja, la Cuesta de Mendizábal
## que sube en diagonal hasta la Alhóndiga (cantera verdosa y rojiza), cerros
## del Cuarto y de San Miguel, casas de colores. 184x112 tiles.
func _nivel_3() -> Node2D:
	const ANCHO := 184
	const ALTO := 112
	_nueva_escena("Nivel03AlhondigaGranaditas",
			"res://escenas/niveles/nivel_03_alhondiga_granaditas/nivel_03_alhondiga_granaditas.gd",
			ANCHO, ALTO, Vector2i(33, 106), Rect2i(12, 109, 10, 3), "AparicionDesdeNivel3", 1810)
	var ciudad := _nodo(_objetos, "Ciudad")
	var cantera := TileMapLayer.new()
	cantera.name = "CapaCantera"
	cantera.z_index = -10
	cantera.tile_set = _tileset
	cantera.modulate = Color(0.78, 0.92, 0.78)
	_agregar(_raiz, cantera)

	_rect(COLONIAL, Rect2i(0, 0, ANCHO, ALTO), TIERRA)
	# Cerros: del Cuarto (noroeste) y de San Miguel (noreste).
	_rect(RPG, Rect2i(0, 0, 58, 38), PASTO)
	_rect(RPG, Rect2i(152, 0, 32, 48), PASTO)
	# Río al fondo de la cañada, con dos puentes.
	var rio := _nodo(ciudad, "Rio")
	_rect(COLONIAL, Rect2i(0, 100, ANCHO, 4), AGUA)
	_reservar(Rect2i(0, 99, ANCHO, 6))
	for tramo: Rect2i in [Rect2i(0, 100, 30, 4), Rect2i(36, 100, 104, 4), Rect2i(146, 100, 38, 4)]:
		_cuerpo(rio, "Agua%d" % tramo.position.x, tramo)
	_rect(COLONIAL, Rect2i(30, 99, 6, 6), EMPEDRADO)
	_rect(COLONIAL, Rect2i(140, 99, 6, 6), EMPEDRADO)
	_rect(COLONIAL, Rect2i(0, 104, ANCHO, 8), TIERRA)
	_reservar(Rect2i(0, 104, ANCHO, 8))

	# Calles: la calle baja, la Cuesta de Mendizábal y la plaza de Granaditas.
	_camino(COLONIAL, Vector2i(0, 92), Vector2i(ANCHO - 1, 92), 6, EMPEDRADO)
	_camino(COLONIAL, Vector2i(33, 98), Vector2i(33, 92), 6, EMPEDRADO)
	_camino(COLONIAL, Vector2i(143, 98), Vector2i(143, 92), 6, EMPEDRADO)
	_camino(COLONIAL, Vector2i(62, 92), Vector2i(124, 46), 7, EMPEDRADO)
	_camino(COLONIAL, Vector2i(143, 92), Vector2i(150, 46), 5, EMPEDRADO)
	_camino(COLONIAL, Vector2i(20, 92), Vector2i(26, 60), 5, EMPEDRADO)
	_camino(COLONIAL, Vector2i(26, 60), Vector2i(44, 30), 4, TIERRA)
	_rect(COLONIAL, Rect2i(96, 42, 60, 9), EMPEDRADO)
	_reservar(Rect2i(96, 42, 60, 9))

	_alhondiga(ciudad, cantera)
	_cerros(ciudad)
	_cantera_de_losas(ciudad)

	# Tienda de enfrente (de donde, según la tradición, salieron la brea y el ocote).
	_casa(ciudad, "TiendaDeEnfrente", Rect2i(84, 32, 12, 9), PANEL_NARANJA, LADRILLO_ROJO)
	_objeto_k(ciudad, "LetreroTienda", RPG, LETRERO, 1, _px(Vector2i(97, 42)))
	_objeto_arte(ciudad, "CostalesTienda", ARTE_COSTAL, _px(Vector2i(92, 43)), Vector2(40, 10))
	_punto_clave("LugarBrea", Vector2i(90, 44))

	# Plazuela con el fogón para encender la tea.
	_rect(COLONIAL, Rect2i(60, 70, 16, 12), EMPEDRADO)
	_reservar(Rect2i(59, 69, 18, 14))
	_objeto_k(ciudad, "Fogon", RPG, FOGATA, 1, _px(Vector2i(68, 75)), Vector2(14, 8))
	_punto_clave("Fogon", Vector2i(68, 77))
	# Pozo del aguador junto a la calle baja.
	_objeto_arte(ciudad, "Pozo", ARTE_FUENTE, _px(Vector2i(112, 87)), Vector2(100, 24))
	_reservar(Rect2i(104, 82, 17, 6))
	_punto_clave("LugarAguador", Vector2i(104, 89))

	_casas_de_colores(ciudad)

	_punto_clave("PuertaAlhondiga", Vector2i(126, 44))
	_punto_clave("ZonaFuegoOeste", Vector2i(108, 46))
	_punto_clave("ZonaFuegoEste", Vector2i(144, 46))
	_punto_clave("Trinchera", Vector2i(118, 54))
	_punto_clave("LugarPipila", Vector2i(100, 66))
	_punto_clave("PuenteOeste", Vector2i(33, 101))
	_punto_clave("PuenteEste", Vector2i(143, 101))
	_interfaz()
	return _raiz


func _alhondiga(padre: Node2D, cantera: TileMapLayer) -> void:
	var a := _nodo(padre, "AlhondigaDeGranaditas")
	var r := Rect2i(104, 10, 44, 31)
	# Gran cuadro de cantera verdosa (tapa) con la cara rojiza; sin ventanas bajas.
	_muro(a, "Edificio", r, PIEDRA_GRIS, LADRILLO_ROJO, 3, RPG, COLONIAL, cantera)
	_rect(RPG, Rect2i(110, 15, 32, 18), LOSA, cantera)
	_nueve(RPG, PANEL_GRIS, Rect2i(110, 15, 32, 18), cantera)
	_rect(RPG, Rect2i(114, 19, 24, 10), LOSA, cantera)
	_objeto_k(a, "PuertaDeMaderaConHierro", RPG, PUERTA_DOBLE, 2, _px(Vector2i(126, 40)))
	for i in 10:
		_objeto_k(a, "Ventana%d" % i, RPG, VENTANA_ALTA, 1,
				_px(Vector2i(106 + i * 4 + (2 if i >= 5 else 0), 37)))


func _cerros(padre: Node2D) -> void:
	var cerros := _nodo(padre, "Cerros")
	var n := 0
	for i in 40:
		var c := Vector2i(_rng.randi_range(2, 55), _rng.randi_range(2, 35))
		if not _libre(Rect2i(c - Vector2i(2, 2), Vector2i(5, 5))):
			continue
		_reservar(Rect2i(c - Vector2i(2, 2), Vector2i(5, 5)))
		if i % 3 == 0:
			_objeto_arte(cerros, "RocaCuarto%d" % n, ARTE_ROCAS, _px(c), Vector2(36, 14))
		elif i % 3 == 1:
			_objeto_arte(cerros, "ArbolCuarto%d" % n, ARTE_ARBOL, _px(c), Vector2(20, 12))
		else:
			_objeto_k(cerros, "PinoCuarto%d" % n, RPG, ARBOL_PINO, 1, _px(c), Vector2(10, 8))
		n += 1
	for i in 30:
		var c := Vector2i(_rng.randi_range(154, 181), _rng.randi_range(2, 40))
		if not _libre(Rect2i(c - Vector2i(2, 2), Vector2i(5, 5))):
			continue
		_reservar(Rect2i(c - Vector2i(2, 2), Vector2i(5, 5)))
		if i % 3 == 0:
			_objeto_arte(cerros, "RocaSanMiguel%d" % n, ARTE_ROCAS, _px(c), Vector2(36, 14))
		elif i % 3 == 1:
			_objeto_arte(cerros, "ArbolSanMiguel%d" % n, ARTE_ARBOL, _px(c), Vector2(20, 12))
		else:
			_objeto_k(cerros, "PinoSanMiguel%d" % n, RPG, ARBOL_PINO, 1, _px(c), Vector2(10, 8))
		n += 1
	_objeto_arte(cerros, "BocaminaRocas", ARTE_ROCAS, _px(Vector2i(46, 24)), Vector2(36, 14))
	_punto_clave("LugarBarretero", Vector2i(44, 28))
	_punto_clave("CerroDelCuarto", Vector2i(20, 16))
	_punto_clave("CerroDeSanMiguel", Vector2i(166, 30))


func _cantera_de_losas(padre: Node2D) -> void:
	var c := _nodo(padre, "CanteraDeLosas")
	_rect(RPG, Rect2i(4, 44, 14, 28), PIEDRA_GRIS)
	_rect(RPG, Rect2i(30, 62, 14, 12), PIEDRA_GRIS)
	_reservar(Rect2i(3, 43, 16, 30))
	_reservar(Rect2i(29, 61, 16, 14))
	for p: Vector2i in [Vector2i(6, 48), Vector2i(14, 54), Vector2i(7, 66), Vector2i(40, 64)]:
		_objeto_arte(c, "Roca%d_%d" % [p.x, p.y], ARTE_ROCAS, _px(p), Vector2(36, 14))
	_punto_clave("LugarLosa1", Vector2i(10, 58))
	_punto_clave("LugarLosa2", Vector2i(36, 68))


## Casas apretadas en las laderas, en las celdas que no son calle ni lugar clave.
func _casas_de_colores(padre: Node2D) -> void:
	var casas := _nodo(padre, "CasasDeColores")
	var techos: Array[Vector2i] = [PANEL_NARANJA, PANEL_TURQUESA, PANEL_VERDE, PANEL_BEIGE, Vector2i(-1, -1)]
	var caras: Array[Array] = [LADRILLO_ROJO, ALERO, PIEDRA_MURO]
	var n := 0
	for y in range(4, 98, 2):
		for x in range(2, _ancho - 10, 2):
			var w := _rng.randi_range(7, 11)
			var h := _rng.randi_range(6, 8)
			var r := Rect2i(x, y, w, h)
			if not _libre(r.grow(1)):
				continue
			if _rng.randf() < 0.35:
				continue
			var cara: Array[Vector2i] = []
			cara.assign(caras[_rng.randi_range(0, caras.size() - 1)])
			_casa(casas, "Casa%03d" % n, r, techos[_rng.randi_range(0, techos.size() - 1)], cara)
			n += 1


# =================================== Nivel 5: Plaza de la Convergencia

## Zócalo fracturado de noche: fuente-portal al centro y, alrededor, cuatro
## fragmentos de época separados por costuras del tiempo. 176x112 tiles.
func _nivel_5() -> Node2D:
	const ANCHO := 176
	const ALTO := 112
	_nueva_escena("Nivel05Convergencia", "res://escenas/niveles/nivel_05_convergencia/nivel_05_convergencia.gd",
			ANCHO, ALTO, Vector2i(88, 102), Rect2i(84, 108, 8, 4), "AparicionDesdeNivel5", 2026)
	var plaza := _nodo(_objetos, "Convergencia")
	var noche := CanvasModulate.new()
	noche.name = "Noche"
	noche.color = Color(0.62, 0.64, 0.9)
	_agregar(_raiz, noche)

	_rect(COLONIAL, Rect2i(0, 0, 84, 52), TIERRA)
	_rect(RPG, Rect2i(92, 0, 84, 52), DUELA)
	_rect(COLONIAL, Rect2i(0, 60, 84, 52), EMPEDRADO)
	_rect(RPG, Rect2i(92, 60, 84, 52), TIERRA_K)
	# Costuras del tiempo.
	_rect(RPG, Rect2i(84, 0, 8, ALTO), GRIETA)
	_rect(RPG, Rect2i(0, 52, ANCHO, 8), GRIETA)
	# Zócalo central con la fuente-portal.
	var centro := Vector2i(88, 56)
	for y in range(centro.y - 18, centro.y + 19):
		for x in range(centro.x - 26, centro.x + 27):
			var d := Vector2(x - centro.x, (y - centro.y) * 1.45).length()
			if d <= 26.0:
				_celda(_suelo, COLONIAL, x, y, BANQUETA if d > 23.5 else EMPEDRADO)
	_reservar(Rect2i(centro - Vector2i(26, 18), Vector2i(53, 37)))
	_reservar(Rect2i(84, 0, 8, ALTO))
	_reservar(Rect2i(0, 52, ANCHO, 8))
	_objeto_arte(plaza, "FuentePortal", ARTE_FUENTE, _px(centro), Vector2(100, 26))
	var portal := ZonaAnomalia.new()
	portal.name = "AuraDelPortal"
	portal.position = _px(centro) - Vector2(0, 20)
	_agregar(plaza, portal)
	for i in 8:
		var ang := TAU * i / 8.0
		var p := Vector2(centro) + Vector2(cos(ang) * 20.0, sin(ang) * 13.0)
		_objeto_arte(plaza, "FarolaZocalo%d" % i, ARTE_FAROLA, _px(Vector2i(p.round())), Vector2(10, 8))

	_fragmento_dolores(plaza)
	_fragmento_congreso(plaza)
	_fragmento_granaditas(plaza)
	_fragmento_nacozari(plaza)

	_punto_clave("Portal", centro + Vector2i(0, 4))
	_punto_clave("AliadoHidalgo", Vector2i(40, 40))
	_punto_clave("AliadoJuarez", Vector2i(132, 40))
	_punto_clave("AliadoPipila", Vector2i(40, 72))
	_punto_clave("AliadoJesusGarcia", Vector2i(132, 72))
	_punto_clave("Reliquia1", Vector2i(12, 10))
	_punto_clave("Reliquia2", Vector2i(164, 10))
	_punto_clave("Reliquia3", Vector2i(12, 104))
	_punto_clave("EstacionRespaldo", Vector2i(108, 66))
	_interfaz()
	return _raiz


func _fragmento_dolores(padre: Node2D) -> void:
	var f := _nodo(padre, "FragmentoDolores1810")
	_objeto_arte(f, "Parroquia", ARTE_IGLESIA, _px(Vector2i(40, 26)), Vector2(112, 40))
	_reservar(Rect2i(32, 14, 18, 14))
	_objeto_arte(f, "Campana", ARTE_CAMPANA, _px(Vector2i(52, 30)), Vector2(20, 10))
	_objeto_arte(f, "CasaAdobe1", ARTE_CASA_ADOBE, _px(Vector2i(14, 24)), Vector2(104, 40))
	_objeto_arte(f, "CasaAdobe2", ARTE_CASA_ADOBE, _px(Vector2i(68, 24)), Vector2(104, 40))
	_objeto_arte(f, "CasaBlanca", ARTE_CASA_BLANCA, _px(Vector2i(20, 46)), Vector2(104, 40))
	for p: Vector2i in [Vector2i(6, 34), Vector2i(62, 44), Vector2i(76, 36), Vector2i(30, 6)]:
		_objeto_arte(f, "Cactus%d_%d" % [p.x, p.y], ARTE_CACTUS, _px(p), Vector2(20, 10))


func _fragmento_congreso(padre: Node2D) -> void:
	var f := _nodo(padre, "FragmentoCongreso1857")
	_nueve(RPG, ALFOMBRA_NARANJA, Rect2i(120, 6, 25, 8))
	_objeto_k(f, "MesaDeLaPresidencia", INTERIOR, MESA_PRESIDENCIA, 3, _px(Vector2i(132, 11)), Vector2(44, 20))
	_objeto_k(f, "Candelabro1", INTERIOR, CANDELABRO, 1, _px(Vector2i(126, 10)), Vector2(10, 8))
	_objeto_k(f, "Candelabro2", INTERIOR, CANDELABRO, 1, _px(Vector2i(138, 10)), Vector2(10, 8))
	for fila in 4:
		for i in 3:
			_objeto_k(f, "Curul%d_%d" % [fila, i], INTERIOR, CURUL, 4,
					_px(Vector2i(112 + i * 8 + (fila % 2) * 2, 20 + fila * 4)), Vector2(60, 10))
			_objeto_k(f, "CurulEste%d_%d" % [fila, i], INTERIOR, CURUL, 4,
					_px(Vector2i(140 + i * 8 - (fila % 2) * 2, 20 + fila * 4)), Vector2(60, 10))
	# Muros rotos del salón.
	_muro(f, "MuroRoto1", Rect2i(96, 2, 14, 2), PIEDRA_TECHO, PIEDRA_MURO)
	_muro(f, "MuroRoto2", Rect2i(150, 2, 22, 2), PIEDRA_TECHO, PIEDRA_MURO)
	_muro(f, "MuroRoto3", Rect2i(170, 8, 2, 20), PIEDRA_TECHO, PIEDRA_TECHO, 0)


func _fragmento_granaditas(padre: Node2D) -> void:
	var f := _nodo(padre, "FragmentoGranaditas1810")
	var cantera := TileMapLayer.new()
	cantera.name = "CapaCanteraConvergencia"
	cantera.z_index = -9
	cantera.tile_set = _tileset
	cantera.modulate = Color(0.78, 0.92, 0.78)
	_agregar(_raiz, cantera)
	_muro(f, "MuroAlhondiga1", Rect2i(6, 64, 26, 6), PIEDRA_GRIS, LADRILLO_ROJO, 2, RPG, COLONIAL, cantera)
	_muro(f, "MuroAlhondiga2", Rect2i(50, 66, 8, 14), PIEDRA_GRIS, LADRILLO_ROJO, 2, RPG, COLONIAL, cantera)
	_objeto_k(f, "PuertaQuemada", RPG, PUERTA_DOBLE, 2, _px(Vector2i(19, 69)))
	_objeto_k(f, "Fogata", RPG, FOGATA, 1, _px(Vector2i(30, 88)), Vector2(14, 8))
	_objeto_arte(f, "Cajas", ARTE_CAJAS, _px(Vector2i(60, 96)), Vector2(100, 16))
	for p: Vector2i in [Vector2i(10, 84), Vector2i(70, 76), Vector2i(44, 100)]:
		_objeto_arte(f, "Rocas%d_%d" % [p.x, p.y], ARTE_ROCAS, _px(p), Vector2(36, 14))


func _fragmento_nacozari(padre: Node2D) -> void:
	var f := _nodo(padre, "FragmentoNacozari1907")
	for x in range(92, 176):
		_detalle.set_cell(Vector2i(x, 88), COLONIAL, VIA[x % 2])
		_detalle.set_cell(Vector2i(x, 89), COLONIAL, VIA[(x + 1) % 2])
	for p: Vector2i in [Vector2i(100, 70), Vector2i(120, 98), Vector2i(150, 68), Vector2i(168, 104),
			Vector2i(160, 80), Vector2i(110, 106)]:
		_objeto_arte(f, "Cactus%d_%d" % [p.x, p.y], ARTE_CACTUS, _px(p), Vector2(20, 10))
	_objeto_arte(f, "Barriles", ARTE_BARRIL, _px(Vector2i(146, 84)), Vector2(40, 10))
	_objeto_arte(f, "Estacion", ARTE_CASA_BLANCA, _px(Vector2i(160, 80)), Vector2(104, 40))
