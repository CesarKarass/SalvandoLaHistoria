extends "res://herramientas/constructor_mapas_base.gd"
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


func _initialize() -> void:
	_tileset = _crear_tileset()
	var err := ResourceSaver.save(_tileset, RUTA_TILESET)
	_tileset = load(RUTA_TILESET) as TileSet
	var resultados: Array[String] = ["tileset=%s" % ("OK" if err == OK else str(err))]
	resultados.append(
		_guardar(
			_nivel_2(), "res://escenas/niveles/nivel_02_congreso_1857/nivel_02_congreso_1857.tscn"
		)
	)
	resultados.append(
		_guardar(
			_nivel_3(),
			"res://escenas/niveles/nivel_03_alhondiga_granaditas/nivel_03_alhondiga_granaditas.tscn"
		)
	)
	resultados.append(
		_guardar(
			_nivel_5(), "res://escenas/niveles/nivel_05_convergencia/nivel_05_convergencia.tscn"
		)
	)
	print("construir_mapas_niveles: ", ", ".join(resultados))
	quit(0)


## Palacio Nacional: plaza al sur, fachada de tezontle con la puerta principal,
## patio con arcadas y, al norte, el salón de sesiones del Congreso con el
## archivo (oeste) y el taller del carpintero (este). 176x104 tiles.
func _nivel_2() -> Node2D:
	const ANCHO := 176
	const ALTO := 104
	_nueva_escena(
		"Nivel02Congreso1857",
		"res://escenas/niveles/nivel_02_congreso_1857/nivel_02_congreso_1857.gd",
		ANCHO,
		ALTO,
		Vector2i(88, 96),
		Rect2i(84, 101, 8, 3),
		"AparicionDesdeNivel2",
		1857
	)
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
		_objeto_k(
			edificio,
			"EscritorioOficina%d" % i,
			INTERIOR,
			MESA_TRIBUNA,
			3,
			_px(Vector2i(x, 50)),
			Vector2(44, 12)
		)
		_objeto_k(
			edificio,
			"EscritorioOficinaSur%d" % i,
			INTERIOR,
			MESA_TRIBUNA,
			3,
			_px(Vector2i(x, 70)),
			Vector2(44, 12)
		)
	_recogible(
		"RecogibleCabezaDeHierro", "res://datos/objetos/cabeza_de_hierro.tres", Vector2i(44, 74)
	)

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
	_objeto_k(
		salon,
		"MesaDeLaPresidencia",
		INTERIOR,
		MESA_PRESIDENCIA,
		3,
		_px(Vector2i(88, 12)),
		Vector2(44, 20)
	)
	_objeto_k(salon, "ActaDeIndependencia", INTERIOR, ACTA_ENMARCADA, 2, _px(Vector2i(88, 5)))
	_objeto_k(salon, "RetratoOeste", INTERIOR, RETRATO_VERDE, 1, _px(Vector2i(82, 5)))
	_objeto_k(salon, "RetratoEste", INTERIOR, RETRATO_TURQUESA, 1, _px(Vector2i(94, 5)))
	_objeto_k(
		salon, "CandelabroOeste", INTERIOR, CANDELABRO, 1, _px(Vector2i(84, 11)), Vector2(10, 8)
	)
	_objeto_k(
		salon, "CandelabroEste", INTERIOR, CANDELABRO, 1, _px(Vector2i(92, 11)), Vector2(10, 8)
	)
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
			_objeto_k(
				salon,
				"CurulO%d_%d" % [fila, i],
				INTERIOR,
				CURUL,
				4,
				_px(Vector2i(x_oeste + 2, y)),
				Vector2(60, 10)
			)
			_objeto_k(
				salon,
				"CurulE%d_%d" % [fila, i],
				INTERIOR,
				CURUL,
				4,
				_px(Vector2i(x_este + 2, y)),
				Vector2(60, 10)
			)
	# Tribunas y galerías del público.
	_nueve(RPG, ALFOMBRA_TURQUESA, Rect2i(44, 9, 9, 6))
	_nueve(RPG, ALFOMBRA_TURQUESA, Rect2i(123, 9, 9, 6))
	_objeto_k(
		salon, "TribunaOesteMesa", INTERIOR, MESA_TRIBUNA, 3, _px(Vector2i(48, 11)), Vector2(44, 12)
	)
	_objeto_k(
		salon, "TribunaEsteMesa", INTERIOR, MESA_TRIBUNA, 3, _px(Vector2i(127, 11)), Vector2(44, 12)
	)
	_nueve(RPG, PANEL_GRIS, Rect2i(40, 18, 6, 21))
	_nueve(RPG, PANEL_GRIS, Rect2i(130, 18, 6, 21))
	for i in 4:
		_objeto_k(
			salon,
			"RetratoGaleriaO%d" % i,
			INTERIOR,
			RETRATO_NARANJA,
			1,
			_px(Vector2i(42 + (i % 2) * 2, 20 + i * 5))
		)
		_objeto_k(
			salon,
			"RetratoGaleriaE%d" % i,
			INTERIOR,
			RETRATO_VERDE,
			1,
			_px(Vector2i(132 + (i % 2) * 2, 20 + i * 5))
		)
	_recogible(
		"RecogibleMangoDeMadera", "res://datos/objetos/mango_de_madera.tres", Vector2i(60, 38)
	)
	_punto_clave("GaleriaOeste", Vector2i(43, 36))
	_punto_clave("GaleriaEste", Vector2i(133, 36))


func _archivo(padre: Node2D) -> void:
	var archivo := _nodo(padre, "Archivo")
	_rect(RPG, Rect2i(6, 4, 32, 36), LADRILLO_CAFE)
	for fila in 6:
		for col in 2:
			var x := 9 + col * 14
			_objeto_k(
				archivo,
				"Estante%d_%d" % [fila, col],
				RPG,
				ESTANTE,
				6,
				_px(Vector2i(x + 3, 8 + fila * 4)),
				Vector2(94, 12)
			)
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
			_objeto_k(
				patio, "Columna%02d" % n, RPG, COLUMNA, 1, _px(Vector2i(x, y)), Vector2(12, 8)
			)
			n += 1
	for y in range(54, 71, 4):
		for x: int in [60, 115]:
			_objeto_k(
				patio, "Columna%02d" % n, RPG, COLUMNA, 1, _px(Vector2i(x, y)), Vector2(12, 8)
			)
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
			_objeto_arte(
				plaza, "ArbolPlaza%d" % i, ARTE_ARBOL, _px(Vector2i(x + 4, 99)), Vector2(20, 12)
			)
	_objeto_k(plaza, "PuertaPrincipal", RPG, PUERTA_DOBLE, 2, _px(Vector2i(80, 83)))
	_objeto_k(plaza, "PuertaPrincipal2", RPG, PUERTA_DOBLE, 2, _px(Vector2i(95, 83)))


# =================================== Nivel 3: Guanajuato, 28-sep-1810


## Ciudad minera en cañada: río al fondo, calle baja, la Cuesta de Mendizábal
## que sube en diagonal hasta la Alhóndiga (cantera verdosa y rojiza), cerros
## del Cuarto y de San Miguel, casas de colores. 184x112 tiles.
func _nivel_3() -> Node2D:
	const ANCHO := 184
	const ALTO := 112
	_nueva_escena(
		"Nivel03AlhondigaGranaditas",
		"res://escenas/niveles/nivel_03_alhondiga_granaditas/nivel_03_alhondiga_granaditas.gd",
		ANCHO,
		ALTO,
		Vector2i(33, 106),
		Rect2i(12, 109, 10, 3),
		"AparicionDesdeNivel3",
		1810
	)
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
		_objeto_k(
			a,
			"Ventana%d" % i,
			RPG,
			VENTANA_ALTA,
			1,
			_px(Vector2i(106 + i * 4 + (2 if i >= 5 else 0), 37))
		)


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
	var techos: Array[Vector2i] = [
		PANEL_NARANJA, PANEL_TURQUESA, PANEL_VERDE, PANEL_BEIGE, Vector2i(-1, -1)
	]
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
	_nueva_escena(
		"Nivel05Convergencia",
		"res://escenas/niveles/nivel_05_convergencia/nivel_05_convergencia.gd",
		ANCHO,
		ALTO,
		Vector2i(88, 102),
		Rect2i(84, 108, 8, 4),
		"AparicionDesdeNivel5",
		2026
	)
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
		_objeto_arte(
			plaza, "FarolaZocalo%d" % i, ARTE_FAROLA, _px(Vector2i(p.round())), Vector2(10, 8)
		)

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
	_objeto_k(
		f,
		"MesaDeLaPresidencia",
		INTERIOR,
		MESA_PRESIDENCIA,
		3,
		_px(Vector2i(132, 11)),
		Vector2(44, 20)
	)
	_objeto_k(f, "Candelabro1", INTERIOR, CANDELABRO, 1, _px(Vector2i(126, 10)), Vector2(10, 8))
	_objeto_k(f, "Candelabro2", INTERIOR, CANDELABRO, 1, _px(Vector2i(138, 10)), Vector2(10, 8))
	for fila in 4:
		for i in 3:
			_objeto_k(
				f,
				"Curul%d_%d" % [fila, i],
				INTERIOR,
				CURUL,
				4,
				_px(Vector2i(112 + i * 8 + (fila % 2) * 2, 20 + fila * 4)),
				Vector2(60, 10)
			)
			_objeto_k(
				f,
				"CurulEste%d_%d" % [fila, i],
				INTERIOR,
				CURUL,
				4,
				_px(Vector2i(140 + i * 8 - (fila % 2) * 2, 20 + fila * 4)),
				Vector2(60, 10)
			)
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
	_muro(
		f,
		"MuroAlhondiga1",
		Rect2i(6, 64, 26, 6),
		PIEDRA_GRIS,
		LADRILLO_ROJO,
		2,
		RPG,
		COLONIAL,
		cantera
	)
	_muro(
		f,
		"MuroAlhondiga2",
		Rect2i(50, 66, 8, 14),
		PIEDRA_GRIS,
		LADRILLO_ROJO,
		2,
		RPG,
		COLONIAL,
		cantera
	)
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
	for p: Vector2i in [
		Vector2i(100, 70),
		Vector2i(120, 98),
		Vector2i(150, 68),
		Vector2i(168, 104),
		Vector2i(160, 80),
		Vector2i(110, 106)
	]:
		_objeto_arte(f, "Cactus%d_%d" % [p.x, p.y], ARTE_CACTUS, _px(p), Vector2(20, 10))
	_objeto_arte(f, "Barriles", ARTE_BARRIL, _px(Vector2i(146, 84)), Vector2(40, 10))
	_objeto_arte(f, "Estacion", ARTE_CASA_BLANCA, _px(Vector2i(160, 80)), Vector2(104, 40))
