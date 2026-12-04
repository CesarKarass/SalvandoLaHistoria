extends SceneTree
## Reconstruye el mapa del Nivel 1 ("Rescate en la Plaza de Dolores") con el
## plano de la imagen de referencia del pueblo (2752x1536 px, escala 1:1).
##
## No crea el nivel desde cero: carga `event1.tscn`, conserva todos sus nodos
## (duelo, campana, NPC con sus diálogos, objetos, HUD...) y sólo:
##   1. repinta el suelo (`GroundLayer`) a 172x96 tiles de 16 px: calles de
##      empedrado, plaza con fuente, fuerte, vía del tren, río con puente y el
##      camino de entrada por el este;
##   2. agrega las construcciones pintadas con tiles (techo + muro) y su
##      colisión, dentro de `BuildingsLayer/Generado` (se borra y rehace en
##      cada corrida, así que el script se puede volver a correr);
##   3. mueve edificios, NPC, duelo, objetos y decoración a su lugar según las
##      anotaciones de la imagen (entrada, Personajes 1 y 2, lugar del objeto,
##      NPC con objeto, NPC interacción, dúo, secreto);
##   4. quita los `scale` de los sprites (regla: un pixel del arte = un pixel);
##   5. pone la salida al mapa general al final del camino del este, por donde
##      entra el jugador (como la `Salida` de los demás niveles).
##
## Las coordenadas se escriben en pixeles de la imagen mostrada a 2000 px de
## ancho (como se ven en el visor) y se convierten con `K`.
##
## Uso (desde videojuego-historico/):
##   godot --headless --path . -s res://herramientas/construir_nivel1.gd

const ESCENA := "res://escenas/niveles/nivel_01_plaza_dolores/nivel_01_plaza_dolores.tscn"
const K := 1.376                     ## imagen de 2000 px -> mundo de 2752 px
const TILE := 16
const ANCHO := 172                   ## tiles (2752 px)
const ALTO := 96                     ## tiles (1536 px)
const CAPA_MUROS := 2                ## la misma que usan edificios y árboles
const MAPA_GENERAL := "res://escenas/mapa_general/mapa_general.tscn"
## Ancho y alto de la zona de salida en el borde este, en px.
const SALIDA_TAMANO := Vector2(24, 64)

# ------------------------------------------------------------ atlas del tileset
## Sólo los tiles naranjas: los rojizos (2,0), (7,0), (3,4)... manchaban el desierto.
const TIERRA: Array[Vector2i] = [Vector2i(0, 0), Vector2i(1, 0), Vector2i(3, 0), Vector2i(4, 0),
	Vector2i(5, 0), Vector2i(6, 0), Vector2i(0, 4), Vector2i(1, 4), Vector2i(2, 4), Vector2i(4, 4)]
const EMPEDRADO: Array[Vector2i] = [Vector2i(0, 1), Vector2i(1, 1), Vector2i(2, 1), Vector2i(3, 1)]
const BANQUETA: Array[Vector2i] = [Vector2i(0, 2), Vector2i(1, 2), Vector2i(2, 2), Vector2i(3, 2)]
const ADOBE_MURO: Array[Vector2i] = [Vector2i(8, 2), Vector2i(9, 2)]
const ADOBE_ALERO: Array[Vector2i] = [Vector2i(10, 2), Vector2i(11, 2)]
const PIEDRA_MURO: Array[Vector2i] = [Vector2i(12, 2), Vector2i(13, 2)]
const PIEDRA_TECHO: Array[Vector2i] = [Vector2i(14, 2), Vector2i(15, 2)]
const VIA: Array[Vector2i] = [Vector2i(0, 3), Vector2i(1, 3)]
const TECHO: Array[Vector2i] = [Vector2i(2, 3), Vector2i(3, 3), Vector2i(4, 3), Vector2i(5, 3)]
const AGUA: Array[Vector2i] = [Vector2i(10, 3), Vector2i(11, 3)]

var _raiz: Node2D
var _suelo: TileMapLayer
var _fuente_id: int = 0
var _rng := RandomNumberGenerator.new()
## Celdas de agua (para su colisión) y del puente (sin colisión).
var _agua: Dictionary = {}


func _initialize() -> void:
	_rng.seed = 1810
	var empaquetada := load(ESCENA) as PackedScene
	_raiz = empaquetada.instantiate(PackedScene.GEN_EDIT_STATE_INSTANCE) as Node2D
	_suelo = _raiz.get_node("CapaSuelo") as TileMapLayer
	_fuente_id = _suelo.tile_set.get_source_id(0)

	var capa := _raiz.get_node("CapaEdificios") as Node2D
	var previo := capa.get_node_or_null("Generado")
	if previo != null:
		capa.remove_child(previo)
		previo.free()
	var generado := Node2D.new()
	generado.name = "Generado"
	generado.y_sort_enabled = true
	capa.add_child(generado)
	generado.owner = _raiz

	_pintar_suelo()
	_construcciones(generado)
	_fuerte(generado)
	_edificios_de_epoca(generado)
	_colision_agua(generado)
	_perimetro()
	_acomodar_edificios(capa)
	_acomodar_plaza(capa)
	_acomodar_personas(capa)
	_decoracion(capa, generado)
	_sin_escalas(capa)
	_salida_al_mapa()

	var salida := PackedScene.new()
	var err := salida.pack(_raiz)
	if err == OK:
		err = ResourceSaver.save(salida, ESCENA)
	print("construir_nivel1: %s — mapa de %dx%d tiles (%dx%d px)" % [
		"OK" if err == OK else "ERROR %d" % err, ANCHO, ALTO, ANCHO * TILE, ALTO * TILE])
	_raiz.free()
	quit(0 if err == OK else 1)


# ===================================================================== utilidades

## Punto de la imagen (visor de 2000 px) a coordenadas del mundo.
func _d(x: float, y: float) -> Vector2:
	return Vector2(roundf(x * K), roundf(y * K))


## Coordenada de la imagen a tile.
func _t(v: float) -> int:
	return int(roundf(v * K / TILE))


func _al_azar(lista: Array[Vector2i]) -> Vector2i:
	return lista[_rng.randi_range(0, lista.size() - 1)]


func _celda(x: int, y: int, lista: Array[Vector2i]) -> void:
	if x < 0 or y < 0 or x >= ANCHO or y >= ALTO:
		return
	_suelo.set_cell(Vector2i(x, y), _fuente_id, _al_azar(lista))


## Rectángulo de la imagen (x0, y0, x1, y1) pintado con `lista`.
func _rect(x0: float, y0: float, x1: float, y1: float, lista: Array[Vector2i]) -> void:
	for y in range(_t(y0), _t(y1)):
		for x in range(_t(x0), _t(x1)):
			_celda(x, y, lista)


func _asignar_dueno(n: Node) -> void:
	n.owner = _raiz
	if n.scene_file_path != "":
		return
	for h in n.get_children():
		_asignar_dueno(h)


func _cuerpo(padre: Node, nombre: String, rect_mundo: Rect2) -> StaticBody2D:
	var cuerpo := StaticBody2D.new()
	cuerpo.name = nombre
	cuerpo.collision_layer = CAPA_MUROS
	cuerpo.collision_mask = 0
	cuerpo.position = rect_mundo.get_center()
	var forma := CollisionShape2D.new()
	forma.name = "Colision"          # sin nombre, Godot pone "@CollisionShape2D@92"
	var rect := RectangleShape2D.new()
	rect.size = rect_mundo.size
	forma.shape = rect
	cuerpo.add_child(forma)
	padre.add_child(cuerpo)
	_asignar_dueno(cuerpo)
	return cuerpo


func _rect_mundo_tiles(x0: int, y0: int, x1: int, y1: int) -> Rect2:
	return Rect2(x0 * TILE, y0 * TILE, (x1 - x0) * TILE, (y1 - y0) * TILE)


# ======================================================================== suelo

func _pintar_suelo() -> void:
	_suelo.clear()
	for y in ALTO:
		for x in ANCHO:
			_celda(x, y, TIERRA)

	# --- Pisos de las manzanas: piedra clara. Con el ladrillo rojo de la imagen,
	#     los techos naranjas se perdían contra el piso.
	_rect(225, 310, 418, 565, BANQUETA)     # manzana noroeste
	_rect(440, 310, 940, 565, BANQUETA)     # manzana norte (cantina, mercado, farmacia)
	_rect(270, 250, 940, 283, BANQUETA)     # frente de la fila norte
	_rect(225, 600, 570, 860, BANQUETA)     # manzana suroeste
	_rect(600, 600, 935, 860, BANQUETA)     # manzana sureste
	_rect(965, 520, 1100, 565, BANQUETA)    # frente de la parroquia

	# --- Calles de empedrado.
	_rect(0, 565, 1100, 600, EMPEDRADO)     # calle principal (este-oeste)
	_rect(245, 283, 965, 310, EMPEDRADO)    # calle norte
	_rect(418, 310, 440, 565, EMPEDRADO)    # calle norte-sur oeste
	_rect(940, 283, 965, 600, EMPEDRADO)    # calle norte-sur este
	_rect(570, 600, 600, 860, EMPEDRADO)    # calle sur, desde la fuente
	_rect(245, 250, 270, 283, EMPEDRADO)    # salida del fuerte

	# --- Plaza redonda de la fuente (piedra clara, como en la imagen).
	var centro := Vector2(_t(580), _t(582))
	for y in range(int(centro.y) - 8, int(centro.y) + 9):
		for x in range(int(centro.x) - 8, int(centro.x) + 9):
			if Vector2(x, y).distance_to(centro) <= 7.5:
				_celda(x, y, BANQUETA)

	# --- Camino de tierra de la entrada (este): banqueta para que se lea.
	_rect(1100, 558, 2000, 605, BANQUETA)   # 4 tiles: cabe el jugador con holgura

	# --- Vía del tren.
	for x in range(_t(780), ANCHO):
		_celda(x, _t(108), VIA)
		_celda(x, _t(108) + 1, VIA)

	# --- Río (de noreste a sur) con el puente del camino de entrada.
	var rio: Array[Vector2] = [Vector2(2000, 365), Vector2(1700, 400), Vector2(1520, 450),
		Vector2(1462, 520), Vector2(1450, 600), Vector2(1440, 720), Vector2(1430, 860),
		Vector2(1420, 1000), Vector2(1415, 1116)]
	for i in rio.size() - 1:
		var a := Vector2(rio[i].x * K / TILE, rio[i].y * K / TILE)
		var b := Vector2(rio[i + 1].x * K / TILE, rio[i + 1].y * K / TILE)
		var pasos := int(ceil(a.distance_to(b) * 2.0))
		for p in pasos + 1:
			var c := a.lerp(b, float(p) / float(pasos))
			for dy in range(-2, 3):
				for dx in range(-2, 3):
					if Vector2(dx, dy).length() <= 2.2:
						var celda := Vector2i(int(c.x) + dx, int(c.y) + dy)
						if celda.x >= 0 and celda.y >= 0 and celda.x < ANCHO and celda.y < ALTO:
							_agua[celda] = true
	var puente := range(_t(552), _t(612))     # un poco más ancho que el camino
	for celda: Vector2i in _agua.keys():
		if celda.y in puente:
			_agua.erase(celda)        # el camino cruza por el puente
			_celda(celda.x, celda.y, PIEDRA_TECHO)
		else:
			_celda(celda.x, celda.y, AGUA)


# =============================================================== construcciones

## Construcción pintada: techo arriba, alero y dos hileras de muro al frente.
## `rect` en pixeles de la imagen; `piedra` cambia adobe por piedra.
func _construccion(padre: Node, nombre: String, x0: float, y0: float, x1: float, y1: float,
		piedra: bool = false) -> void:
	var tx0 := _t(x0)
	var ty0 := _t(y0)
	var tx1 := _t(x1)
	var ty1 := _t(y1)
	for y in range(ty0, ty1):
		for x in range(tx0, tx1):
			if y >= ty1 - 2:
				_celda(x, y, PIEDRA_MURO if piedra else ADOBE_ALERO)
			elif y == ty1 - 3:
				_celda(x, y, PIEDRA_TECHO if piedra else ADOBE_ALERO)
			else:
				_celda(x, y, PIEDRA_TECHO if piedra else TECHO)
	_cuerpo(padre, nombre, _rect_mundo_tiles(tx0, ty0, tx1, ty1))


func _construcciones(padre: Node) -> void:
	var c := Node2D.new()
	c.name = "Construcciones"
	padre.add_child(c)
	_asignar_dueno(c)
	# Manzana norte y fila norte.
	_construccion(c, "Cantina", 500, 322, 665, 492)
	_construccion(c, "Salon", 835, 125, 925, 250)
	_construccion(c, "CasaVerde", 985, 135, 1075, 245, true)
	_construccion(c, "CasaAmarilla", 1085, 150, 1220, 240)
	# Manzana noroeste.
	_construccion(c, "CasaGrandeNO", 245, 330, 350, 505)
	# Al norte de la vía: graneros y estación.
	_construccion(c, "Granero1", 1000, 12, 1095, 95)
	_construccion(c, "Granero2", 1105, 12, 1205, 95)
	_construccion(c, "Estacion", 1250, 30, 1445, 100, true)
	_construccion(c, "Establo", 1350, 148, 1460, 225)
	# Este (junto a la parroquia).
	# (1005, 300)-(1120, 405): ahí va la Casa del Curato (_edificios_de_epoca).
	_construccion(c, "Patio", 1160, 300, 1290, 410, true)
	_construccion(c, "Caballeriza", 985, 610, 1065, 820)   # al sur de la calle principal
	_construccion(c, "Pajar", 1065, 610, 1185, 665)
	# Manzana suroeste.
	_construccion(c, "CasaSO1", 245, 600, 330, 680)
	_construccion(c, "CasaSO2", 245, 735, 365, 820)
	_construccion(c, "CasaSO3", 445, 660, 540, 740)
	_construccion(c, "Abarrotes", 460, 760, 545, 850, true)
	# Manzana sureste.
	_construccion(c, "CasaSE1", 630, 655, 730, 760)
	_construccion(c, "CasaSE2", 735, 615, 850, 760, true)
	_construccion(c, "CasaSE3", 850, 605, 930, 700)
	# Oeste.
	_construccion(c, "CasaOeste1", 80, 600, 170, 700, true)
	_construccion(c, "CasaOeste2", 80, 740, 170, 815)
	# Fila sur (la del "NPC con objeto" es el granero de la cubeta).
	_construccion(c, "CasaSur1", 245, 880, 330, 950)
	_construccion(c, "CasaSur2", 445, 880, 540, 950)
	_construccion(c, "GraneroCubeta", 632, 875, 715, 960)


## Ajustes de época (plan maestro 6.1): la Casa del Curato junto a la
## parroquia y la cárcel junto al fuerte. Arte de herramientas/generar_edificios_nivel1.gd.
func _edificios_de_epoca(padre: Node) -> void:
	_edificio(padre, "CasaDelCurato", "res://arte/edificios/casa_del_curato.png",
			Vector2(1462, 557), Vector2(156, 44), "Casa del Curato")
	_edificio(padre, "Carcel", "res://arte/edificios/carcel.png",
			Vector2(690, 200), Vector2(128, 60), "Cárcel")


## Edificio de un solo sprite con el pivote en los pies, colisión en la base
## (capa de muros) y letrero con su nombre.
func _edificio(padre: Node, nombre: String, ruta: String, pie: Vector2, base: Vector2,
		letrero: String) -> void:
	var textura := load(ruta) as Texture2D
	var cuerpo := StaticBody2D.new()
	cuerpo.name = nombre
	cuerpo.position = pie
	cuerpo.collision_layer = CAPA_MUROS
	cuerpo.collision_mask = 0
	padre.add_child(cuerpo)
	_asignar_dueno(cuerpo)
	var sprite := Sprite2D.new()
	sprite.texture = textura
	sprite.position = Vector2(0, -textura.get_height() / 2.0)
	cuerpo.add_child(sprite)
	_asignar_dueno(sprite)
	var forma := RectangleShape2D.new()
	forma.size = base
	var colision := CollisionShape2D.new()
	colision.name = "Colision"
	colision.shape = forma
	colision.position = Vector2(0, -base.y / 2.0)
	cuerpo.add_child(colision)
	_asignar_dueno(colision)
	var etiqueta := Label.new()
	etiqueta.name = "Letrero"
	etiqueta.text = letrero
	etiqueta.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	etiqueta.size = Vector2(160, 18)
	etiqueta.position = Vector2(-80, -base.y - 22)
	etiqueta.add_theme_font_size_override("font_size", 11)
	etiqueta.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.85))
	etiqueta.add_theme_constant_override("outline_size", 4)
	cuerpo.add_child(etiqueta)
	_asignar_dueno(etiqueta)


## Fuerte de piedra (arriba a la izquierda): muros de 2 tiles y puerta al sur.
func _fuerte(padre: Node) -> void:
	var f := Node2D.new()
	f.name = "Fuerte"
	padre.add_child(f)
	_asignar_dueno(f)
	var x0 := _t(100)
	var y0 := _t(25)
	var x1 := _t(415)
	var y1 := _t(250)
	var puerta0 := _t(245)
	var puerta1 := _t(270)
	for y in range(y0, y1):
		for x in range(x0, x1):
			var borde := x < x0 + 2 or x >= x1 - 2 or y < y0 + 2 or y >= y1 - 2
			if not borde:
				_celda(x, y, BANQUETA)
			elif y >= y1 - 2:
				if x < puerta0 or x >= puerta1:
					_celda(x, y, PIEDRA_MURO)
				else:
					_celda(x, y, EMPEDRADO)
			else:
				_celda(x, y, PIEDRA_TECHO)
	_cuerpo(f, "MuroNorte", _rect_mundo_tiles(x0, y0, x1, y0 + 2))
	_cuerpo(f, "MuroOeste", _rect_mundo_tiles(x0, y0, x0 + 2, y1))
	_cuerpo(f, "MuroEste", _rect_mundo_tiles(x1 - 2, y0, x1, y1))
	_cuerpo(f, "MuroSurOeste", _rect_mundo_tiles(x0, y1 - 2, puerta0, y1))
	_cuerpo(f, "MuroSurEste", _rect_mundo_tiles(puerta1, y1 - 2, x1, y1))


## El río no se cruza a nado: una colisión por cada tramo horizontal de agua.
func _colision_agua(padre: Node) -> void:
	var r := Node2D.new()
	r.name = "Rio"
	padre.add_child(r)
	_asignar_dueno(r)
	var n := 0
	for y in ALTO:
		var x := 0
		while x < ANCHO:
			if _agua.has(Vector2i(x, y)):
				var inicio := x
				while x < ANCHO and _agua.has(Vector2i(x, y)):
					x += 1
				_cuerpo(r, "Agua%03d" % n, _rect_mundo_tiles(inicio, y, x, y + 1))
				n += 1
			else:
				x += 1


## El perímetro del mapa crece con el mapa (las formas son compartidas).
func _perimetro() -> void:
	var w := float(ANCHO * TILE)
	var h := float(ALTO * TILE)
	var norte := _raiz.get_node("Perimetro/MuroNorte") as CollisionShape2D
	var sur := _raiz.get_node("Perimetro/MuroSur") as CollisionShape2D
	var oeste := _raiz.get_node("Perimetro/MuroOeste") as CollisionShape2D
	var este := _raiz.get_node("Perimetro/MuroEste") as CollisionShape2D
	(norte.shape as RectangleShape2D).size = Vector2(w, 16)
	(oeste.shape as RectangleShape2D).size = Vector2(16, h)
	norte.position = Vector2(w / 2.0, -8)
	sur.position = Vector2(w / 2.0, h + 8)
	oeste.position = Vector2(-8, h / 2.0)
	este.position = Vector2(w + 8, h / 2.0)


# ============================================================ acomodo de nodos

func _mover(capa: Node, ruta: String, pos: Vector2) -> void:
	var n := capa.get_node_or_null(ruta) as Node2D
	if n == null:
		push_warning("construir_nivel1: no existe " + ruta)
		return
	n.position = pos


func _acomodar_edificios(capa: Node) -> void:
	_mover(capa, "Taller", _d(500, 248))
	_mover(capa, "Posada", _d(597, 250))
	_mover(capa, "CasaFilaNorte", _d(724, 250))
	_mover(capa, "Parroquia", _d(1057, 542))      # "NPC interacción": el sacristán
	_mover(capa, "Mercado", _d(755, 522))         # mercado
	_mover(capa, "Farmacia", _d(868, 522))          # farmacia
	_mover(capa, "Almacen", _d(107, 420))
	_mover(capa, "CasaAdobeOeste", _d(107, 532))


func _acomodar_plaza(capa: Node) -> void:
	_mover(capa, "Fuente", _d(580, 600))
	for p: Array in [
		["FarolNO", 505, 548], ["FarolNE", 655, 548], ["FarolSO", 505, 632], ["FarolSE", 655, 632]
	]:
		_mover(capa, p[0], _d(p[1], p[2]))
	for p: Array in [
		["MacetaNO", 535, 548], ["MacetaNE", 625, 548], ["MacetaSO", 535, 632], ["MacetaSE", 625, 632]
	]:
		_mover(capa, p[0], _d(p[1], p[2]))
	# Bancas a los lados y al sur de la fuente. Las del sur no tenían ni sprite
	# ni colisión: se les copian los de las del norte.
	_mover(capa, "BancaFuenteOeste", _d(515, 585))
	_mover(capa, "BancaFuenteEste", _d(645, 585))
	_mover(capa, "BancaFuenteSur1", _d(545, 645))
	_mover(capa, "BancaFuenteSur2", _d(615, 645))
	var modelo := capa.get_node("BancaFuenteOeste")
	for nombre: String in ["BancaFuenteSur1", "BancaFuenteSur2"]:
		var banca := capa.get_node(nombre)
		for hijo in modelo.get_children():
			if banca.get_node_or_null(NodePath(hijo.name)) == null:
				var copia := hijo.duplicate()
				banca.add_child(copia)
				_asignar_dueno(copia)

	# Duelo ("Personajes 1 y 2"): al norte de la fuente, frente a la cantina.
	var hidalgo := _d(578, 528)
	_mover(capa, "Duelo/Hidalgo", hidalgo)
	_mover(capa, "Duelo/DuelistaA", hidalgo + Vector2(-48, 0))
	_mover(capa, "Duelo/DuelistaB", hidalgo + Vector2(48, 0))
	(_raiz.get_node("ZonaPeligroDuelo") as Node2D).position = hidalgo
	(_raiz.get_node("Destello") as Node2D).position = hidalgo

	# Campana junto a la parroquia.
	_mover(capa, "Campana", _d(1095, 552))


func _acomodar_personas(capa: Node) -> void:
	var c := "Ciudadanos/"
	_mover(capa, c + "Sacristan", _d(1030, 556))       # NPC interacción (puerta de la parroquia)
	_mover(capa, c + "MujerMorada", _d(372, 642))      # NPC (oeste de la plaza)
	_mover(capa, c + "DonTomas", _d(1135, 556))        # dúo, junto a la carreta
	_mover(capa, c + "Mateo", _d(1190, 556))           # dúo
	_mover(capa, c + "VecinoAsustado", _d(600, 935))   # NPC con objeto (la cubeta)
	_mover(capa, c + "DonaClara", _d(830, 545))        # frente al mercado y la farmacia
	# Objetos.
	_mover(capa, "RecogibleBolsa", _d(425, 175))          # "lugar del objeto"
	# Entrada al nivel: el camino del borde este.
	var entrada := _d(1955, 585)
	(_raiz.get_node("PuntosDeAparicion/AparicionInicial") as Node2D).position = entrada
	_mover(capa, "Jugador", entrada)


## Salida al mapa general en el borde este, a la altura del camino de entrada.
## Se borra y rehace en cada corrida.
func _salida_al_mapa() -> void:
	var previa := _raiz.get_node_or_null("Salida")
	if previa != null:
		_raiz.remove_child(previa)
		previa.free()
	var entrada := (_raiz.get_node("PuntosDeAparicion/AparicionInicial") as Node2D).position
	var zona := Area2D.new()
	zona.name = "Salida"
	zona.set_script(load("res://codigo/niveles/entrada_evento.gd"))
	zona.set("scene_path", MAPA_GENERAL)
	zona.set("spawn_id", "AparicionDesdeNivel1")
	zona.position = Vector2(ANCHO * TILE - SALIDA_TAMANO.x / 2.0, entrada.y)
	_raiz.add_child(zona)
	zona.owner = _raiz
	var forma := CollisionShape2D.new()
	forma.name = "Colision"
	var rect := RectangleShape2D.new()
	rect.size = SALIDA_TAMANO
	forma.shape = rect
	zona.add_child(forma)
	forma.owner = _raiz
	var etiqueta := Label.new()
	etiqueta.name = "Label"
	etiqueta.text = "Mapa general"
	etiqueta.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	etiqueta.add_theme_font_size_override("font_size", 10)
	# Termina antes de la zona, para que no quede pegado al borde de la pantalla.
	etiqueta.position = Vector2(-120 - SALIDA_TAMANO.x / 2.0 - 4.0, -SALIDA_TAMANO.y / 2.0 - 26.0)
	etiqueta.size = Vector2(120, 24)
	zona.add_child(etiqueta)
	etiqueta.owner = _raiz


func _decoracion(capa: Node, generado: Node) -> void:
	# Árboles: al este (río y oasis) y al sur, como en la imagen.
	var arboles: Array = [[1600, 200], [1655, 250], [1965, 235], [1395, 500], [1605, 505],
		[1755, 450], [1395, 795], [1235, 955], [1300, 990], [1390, 1035], [1285, 1070],
		[1880, 255], [1520, 1065], [1700, 185], [1180, 1000]]
	var nombres := ["Arbol00", "Arbol01", "Arbol02", "Arbol03", "Arbol04", "Arbol05", "Arbol06",
		"Arbol07", "Arbol08", "Arbol09", "Arbol10", "Arbol11", "Arbol13", "Arbol14", "Arbol15"]
	for i in nombres.size():
		_mover(capa, nombres[i], _d(arboles[i][0], arboles[i][1]))
	# Arbol11 tenía el sprite corrido 130 px a la izquierda de su colisión.
	var sprite_11 := capa.get_node_or_null("Arbol11/Sprite2D") as Sprite2D
	if sprite_11 != null:
		sprite_11.position = Vector2(0, -64)

	for p: Array in [
		["Roca00", 1850, 1000], ["Roca01", 1700, 560], ["Roca02", 470, 30], ["Roca03", 1950, 700]
	]:
		_mover(capa, p[0], _d(p[1], p[2]))
	var arbustos: Array = [[60, 290], [120, 300], [170, 285], [1185, 470], [1300, 430],
		[1750, 520], [1800, 620], [1400, 700]]
	for i in arbustos.size():
		_mover(capa, "Arbusto%02d" % i, _d(arbustos[i][0], arbustos[i][1]))
	_mover(capa, "HelechoOeste", _d(1240, 520))
	_mover(capa, "HelechoEste", _d(1310, 520))
	_mover(capa, "CajasCallejon", _d(150, 432))
	_mover(capa, "BarrilCallejon", _d(178, 428))
	_mover(capa, "CactusOeste", _d(40, 250))
	_mover(capa, "CactusEste", _d(1580, 690))

	# "Secreto": el rincón de pasto al oeste (marca para el diseño del secreto).
	var secreto := Marker2D.new()
	secreto.name = "Secreto"
	secreto.position = _d(110, 275)
	generado.add_child(secreto)
	_asignar_dueno(secreto)

	# Cactus del desierto (copias del cactus existente, sin colisión).
	var modelo := capa.get_node("CactusOeste") as Node2D
	var cactus: Array = [[460, 40], [505, 55], [560, 60], [700, 40], [820, 60], [880, 40],
		[20, 620], [40, 660], [140, 905], [160, 945], [120, 965], [300, 1005], [640, 1015],
		[980, 1005], [1000, 1065], [1620, 705], [1650, 765], [1700, 705], [1740, 795],
		[1690, 865], [1760, 885], [1800, 825], [1850, 905], [1900, 765], [1960, 805],
		[1610, 985], [1700, 1055], [1840, 1065], [1930, 1035], [1650, 475], [1730, 525],
		[1820, 475], [1900, 525], [1960, 485]]
	var grupo := Node2D.new()
	grupo.name = "Cactus"
	grupo.y_sort_enabled = true
	generado.add_child(grupo)
	_asignar_dueno(grupo)
	for i in cactus.size():
		var copia := modelo.duplicate() as Node2D
		copia.name = "Cactus%02d" % i
		copia.position = _d(cactus[i][0], cactus[i][1])
		grupo.add_child(copia)
		_asignar_dueno(copia)


## Un pixel del arte = un pixel del juego: ningún sprite del nivel va escalado.
func _sin_escalas(capa: Node) -> void:
	for n in capa.find_children("*", "Sprite2D", true, false):
		(n as Sprite2D).scale = Vector2.ONE
	var destello := _raiz.get_node_or_null("Destello") as Sprite2D
	if destello != null:
		destello.scale = Vector2.ONE
	for ruta: String in ["RecogibleBolsa", "RecogibleCubeta"]:
		var pickup := capa.get_node_or_null(ruta)
		if pickup != null:
			pickup.set("sprite_scale", Vector2.ONE)
