extends SceneTree
## Genera el arte que reemplaza los cuadros de color de los niveles 2, 3 y 5:
## personajes, objetos del mundo e iconos del maletín. Todo queda en
## `arte/generado/` y lo carga `ArteGenerado`; si falta un PNG, el juego vuelve
## al cuadro de color.
##
## Los personajes salen de los NPC del Nivel 1 (`arte/personajes/npc/`): se
## conserva la piel y el contorno, se recolorea la ropa y el pelo y se agregan
## accesorios (peluca, delantal, cántaro…). Los originales no se tocan.
## Los objetos e iconos se dibujan pixel por pixel con una paleta corta.
##
## Uso (desde videojuego-historico/): correrlo, importar y correrlo otra vez
## (la segunda vuelta pone los iconos en los .tres, que necesitan el PNG importado):
##   godot --headless --path . -s res://herramientas/generar_arte_provisional.gd
##   godot --headless --path . --import
##   godot --headless --path . -s res://herramientas/generar_arte_provisional.gd

const SALIDA := "res://arte/generado/"
const BASES := "res://arte/personajes/npc/"

# ------------------------------------------------------------------ paleta
const TRANSPARENTE := Color(0, 0, 0, 0)
const CONTORNO := Color("#2a1d17")
const BLANCO := Color("#efe8dc")
const MADERA: Array[Color] = [Color("#5a3a22"), Color("#7a5230"), Color("#9c6c40")]
const PIEDRA: Array[Color] = [Color("#5f5a55"), Color("#837c74"), Color("#a8a096")]
const FUEGO: Array[Color] = [Color("#b8321a"), Color("#e8661e"), Color("#f6b23c"), Color("#fff1a8")]
const FUEGO_FRIO: Array[Color] = [
	Color("#5a6f8c"), Color("#7f98b8"), Color("#a9c1dc"), Color("#e4efff")
]
const AGUA: Array[Color] = [Color("#2f5f8f"), Color("#4f86c6"), Color("#9cc8ee")]
const PAPEL: Array[Color] = [Color("#b9a27a"), Color("#d9c7a0"), Color("#efe2c0")]
const ORO: Array[Color] = [Color("#9a7420"), Color("#d9a93a"), Color("#f3d77a")]
const TIERRA: Array[Color] = [Color("#5b4128"), Color("#7d5a37"), Color("#a07a4e")]
const BARRO := Color("#b5653a")
const ROJO := Color("#a8322a")
const VERDE := Color("#3f7a4a")

## Personajes: base, fila donde empieza la ropa, rampas de ropa y pelo
## (oscuro → claro; vacía = se conserva) y accesorios.
const PERSONAJES: Array[Dictionary] = [
	{
		"nombre": "gomez_farias",
		"base": "sacristan",
		"cuello": 37,
		"ropa": ["#262230", "#3a3546", "#55506a"],
		"pelo": ["#9e9a94", "#cfcac2", "#efe9e0"],
		"extra": "corbata_blanca",
	},
	{
		"nombre": "comonfort",
		"base": "sacristan",
		"cuello": 37,
		"ropa": ["#1c2440", "#2c3a66", "#45598f"],
		"pelo": ["#24170f", "#3a261a", "#563a28"],
		"extra": "charreteras",
	},
	{
		"nombre": "oidor",
		"base": "sacristan",
		"cuello": 37,
		"ropa": ["#141216", "#222026", "#36333c"],
		"pelo": [],
		"extra": "peluca",
	},
	{
		"nombre": "juarez",
		"base": "sacristan",
		"cuello": 37,
		"ropa": ["#18171c", "#26252d", "#3a3843"],
		"pelo": ["#0f0c0b", "#1d1715", "#2c2421"],
		"extra": "camisa_blanca",
		"piel": 0.82,
	},
	{
		"nombre": "pipila",
		"base": "testigo",
		"cuello": 40,
		"ropa": ["#4d3a24", "#6e5434", "#8f714a"],
		"pelo": ["#3b2a1c", "#57402b", "#735a40"],
		"extra": "losa",
	},
	{
		"nombre": "barretero",
		"base": "testigo",
		"cuello": 40,
		"ropa": ["#4a4640", "#66605a", "#857e76"],
		"pelo": ["#3a3631", "#57524b", "#736d64"],
		"extra": "barreta",
	},
	{
		"nombre": "tendero",
		"base": "testigo",
		"cuello": 40,
		"ropa": ["#5e4630", "#7f6244", "#a1825c"],
		"pelo": ["#2e2118", "#463226", "#5e4636"],
		"extra": "delantal",
	},
	{
		"nombre": "aguador",
		"base": "testigo",
		"cuello": 40,
		"ropa": ["#3e5566", "#567286", "#7593a8"],
		"pelo": ["#5a4a2c", "#7d6a42", "#a08b5c"],
		"extra": "cantaro",
	},
	{
		"nombre": "saboteador",
		"base": "mateo",
		"cuello": 41,
		"ropa": ["#8a3c12", "#c25a1c", "#ec8a3a"],
		"pelo": ["#141214", "#24212a", "#36323e"],
		"extra": "extintor",
	},
	{
		"nombre": "jesus_garcia",
		"base": "testigo",
		"cuello": 40,
		"ropa": ["#263a5a", "#35507a", "#4c6a9a"],
		"pelo": ["#2b3440", "#3f4a58", "#596577"],
		"extra": "paliacate",
	},
]

## Iconos de los objetos del maletín que no tenían: id → dibujo.
const ICONOS: Dictionary = {
	&"doc_cedula_1760": "rollo",
	&"doc_derechos": "hoja",
	&"doc_federal": "rollo",
	&"doc_fueros": "hoja",
	&"doc_imprenta": "rollo",
	&"doc_nobleza": "hoja",
	&"doc_sello_real": "rollo",
	&"doc_soberania": "hoja",
	&"losa_piedra": "losa",
	&"brea": "brea",
	&"tea": "tea",
	&"tea_encendida": "tea_encendida",
	&"reliquia_independencia": "campana",
	&"reliquia_reforma": "libro",
	&"reliquia_anomalias": "reloj_arena",
	&"gallo": "gallo",
	&"recado": "recado",
}
## Dónde está el .tres de cada objeto con icono nuevo.
const RUTAS_OBJETOS: Array[String] = [
	"res://datos/objetos/",
	"res://datos/objetos/nivel2/",
	"res://datos/objetos/nivel3/",
	"res://datos/objetos/nivel5/",
]

var _img: Image
var _escritos := 0


func _initialize() -> void:
	for carpeta: String in ["personajes", "objetos", "iconos"]:
		DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(SALIDA + carpeta))
	for datos: Dictionary in PERSONAJES:
		_personaje(datos)
	_objetos()
	for id: StringName in ICONOS:
		_icono(String(ICONOS[id]))
		_guardar("iconos/" + String(id))
	print("generar_arte_provisional: %d PNG en %s" % [_escritos, SALIDA])
	_asignar_iconos()
	quit()


## Pone cada icono en el .tres de su objeto (sólo si ya está importado).
func _asignar_iconos() -> void:
	var puestos := 0
	var sin_importar := 0
	for id: StringName in ICONOS:
		var icono := ArteGenerado.icono(id)
		if icono == null:
			sin_importar += 1
			continue
		for carpeta: String in RUTAS_OBJETOS:
			var ruta := carpeta + String(id) + ".tres"
			if not ResourceLoader.exists(ruta):
				continue
			var item := load(ruta) as Item
			if item.icon != null and item.icon.resource_path == icono.resource_path:
				continue
			item.icon = icono
			if ResourceSaver.save(item, ruta) == OK:
				puestos += 1
	print("iconos puestos: %d; sin importar todavía: %d" % [puestos, sin_importar])


# ================================================================ utilidades


func _lienzo(ancho: int, alto: int) -> void:
	_img = Image.create(ancho, alto, false, Image.FORMAT_RGBA8)
	_img.fill(TRANSPARENTE)


func _guardar(nombre: String) -> void:
	var ruta := ProjectSettings.globalize_path(SALIDA + nombre + ".png")
	if _img.save_png(ruta) != OK:
		push_error("No se pudo guardar " + ruta)
	else:
		_escritos += 1


func _p(x: int, y: int, c: Color) -> void:
	if x >= 0 and y >= 0 and x < _img.get_width() and y < _img.get_height():
		_img.set_pixel(x, y, c)


func _r(x: int, y: int, w: int, h: int, c: Color) -> void:
	for yy: int in range(y, y + h):
		for xx: int in range(x, x + w):
			_p(xx, yy, c)


func _disco(cx: float, cy: float, radio: float, c: Color) -> void:
	for y: int in range(int(cy - radio) - 1, int(cy + radio) + 2):
		for x: int in range(int(cx - radio) - 1, int(cx + radio) + 2):
			if Vector2(x + 0.5 - cx, y + 0.5 - cy).length() <= radio:
				_p(x, y, c)


func _linea(a: Vector2i, b: Vector2i, c: Color) -> void:
	var pasos := maxi(absi(b.x - a.x), absi(b.y - a.y))
	for i: int in pasos + 1:
		var t := float(i) / float(maxi(pasos, 1))
		_p(roundi(lerpf(a.x, b.x, t)), roundi(lerpf(a.y, b.y, t)), c)


## Contorno de 1 px alrededor de todo lo pintado.
func _contorno(c: Color = CONTORNO) -> void:
	var copia := _img.duplicate() as Image
	for y: int in _img.get_height():
		for x: int in _img.get_width():
			if copia.get_pixel(x, y).a > 0.5:
				continue
			for d: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
				var n := Vector2i(x, y) + d
				if n.x < 0 or n.y < 0 or n.x >= copia.get_width() or n.y >= copia.get_height():
					continue
				if copia.get_pixel(n.x, n.y).a > 0.5:
					_img.set_pixel(x, y, c)
					break


## Rectángulo sombreado: claro arriba, oscuro abajo, borde oscuro.
func _bloque(x: int, y: int, w: int, h: int, rampa: Array[Color]) -> void:
	_r(x, y, w, h, rampa[1])
	_r(x, y, w, 1, rampa[2])
	_r(x, y + h - 1, w, 1, rampa[0])
	_r(x, y, 1, h, rampa[0])
	_r(x + w - 1, y, 1, h, rampa[0])


## Llama con forma de gota: borde rojo, interior naranja y núcleo amarillo.
func _llama(cx: float, base_y: int, alto: int, ancho: float, rampa: Array[Color]) -> void:
	for capa: int in 4:
		var escala := [1.0, 0.72, 0.45, 0.22][capa] as float
		var h := int(alto * (0.6 + 0.4 * escala))
		for i: int in h:
			var t := float(i) / float(h)
			var medio := ancho * escala / 2.0 * sqrt(t) * (1.0 - maxf(0.0, t - 0.82) * 2.5)
			var y := base_y - h + i
			for x: int in range(int(cx - medio), int(cx + medio) + 1):
				_p(x, y, rampa[capa])


# ================================================================ personajes


func _personaje(datos: Dictionary) -> void:
	var base := Image.load_from_file(
		ProjectSettings.globalize_path(BASES + String(datos["base"]) + ".png")
	)
	base.convert(Image.FORMAT_RGBA8)
	_lienzo(64, 64)
	var extra := String(datos["extra"])
	if extra == "losa":
		# La losa va a la espalda: asoma por los lados y sobre los hombros.
		_bloque(20, 33, 24, 13, PIEDRA)
	var ropa := _rampa(datos["ropa"])
	var pelo := _rampa(datos["pelo"])
	var piel := float(datos.get("piel", 1.0))
	var cuello := int(datos["cuello"])
	for y: int in 64:
		for x: int in 64:
			var c := base.get_pixel(x, y)
			if c.a < 0.5:
				continue
			# Debajo del cuello sólo las manos (a los lados) son piel: los tonos
			# cálidos del pecho son ropa.
			var zona_piel := y < cuello or x < 27 or x > 37
			if zona_piel and _es_piel(c):
				c = Color(c.r * piel, c.g * piel * 0.98, c.b * piel * 0.96, 1.0)
			elif c.get_luminance() >= 0.11:
				var rampa := ropa if y >= cuello else pelo
				if not rampa.is_empty():
					c = _de_rampa(rampa, c.get_luminance())
			_img.set_pixel(x, y, c)
	_accesorio(extra)
	_guardar("personajes/" + String(datos["nombre"]))


func _rampa(hex: Array) -> Array[Color]:
	var colores: Array[Color] = []
	for h: Variant in hex:
		colores.append(Color(String(h)))
	return colores


func _es_piel(c: Color) -> bool:
	return c.r > 0.5 and c.r > c.g and c.g > c.b and (c.r - c.b) > 0.16 and c.s < 0.55


## Lleva la luminancia original (sombra → luz) a la rampa nueva.
func _de_rampa(rampa: Array[Color], luminancia: float) -> Color:
	var t := clampf((luminancia - 0.11) / 0.4, 0.0, 1.0) * (rampa.size() - 1)
	var i := mini(int(t), rampa.size() - 2)
	return rampa[i].lerp(rampa[i + 1], t - i)


func _accesorio(extra: String) -> void:
	match extra:
		"corbata_blanca":
			_r(30, 37, 4, 3, BLANCO)
		"charreteras":
			_r(24, 38, 4, 2, ORO[1])
			_r(36, 38, 4, 2, ORO[1])
			_r(31, 41, 2, 8, ORO[2])
		"peluca":
			# Peluca empolvada de magistrado y golilla blanca.
			_r(26, 23, 12, 3, BLANCO)
			_r(24, 25, 3, 12, BLANCO)
			_r(37, 25, 3, 12, BLANCO)
			_r(24, 33, 3, 2, Color("#cfc8bb"))
			_r(37, 33, 3, 2, Color("#cfc8bb"))
			_r(29, 37, 6, 3, BLANCO)
		"camisa_blanca":
			_r(30, 37, 4, 6, BLANCO)
			_r(31, 37, 2, 2, Color("#18171c"))
		"barreta":
			_linea(Vector2i(44, 30), Vector2i(40, 58), Color("#4a4a52"))
			_linea(Vector2i(45, 30), Vector2i(41, 58), Color("#7d7d86"))
		"delantal":
			_r(27, 45, 10, 12, BLANCO)
			_r(27, 45, 10, 1, Color("#cfc8bb"))
		"cantaro":
			_disco(44.5, 49.5, 4.5, BARRO)
			_disco(43.5, 48.5, 2.0, Color("#d98a5c"))
			_r(42, 43, 5, 2, BARRO)
		"extintor":
			_r(41, 42, 5, 11, ROJO)
			_r(42, 43, 1, 9, Color("#d4554a"))
			_r(41, 40, 4, 2, Color("#2a2a2a"))
			_linea(Vector2i(44, 40), Vector2i(47, 38), Color("#2a2a2a"))
		"paliacate":
			_r(28, 38, 8, 3, ROJO)
			_p(31, 41, ROJO)
			_p(32, 41, ROJO)


# ================================================================ objetos


func _objetos() -> void:
	# Fuegos del Nivel 5 y de las zonas del Nivel 3 (24×24).
	_lienzo(24, 24)
	_troncos()
	_llama(12, 20, 18, 14.0, FUEGO)
	_guardar("objetos/fuego")
	_lienzo(24, 24)
	_troncos()
	_llama(12, 20, 16, 13.0, FUEGO_FRIO)
	_guardar("objetos/fuego_protegido")
	_lienzo(24, 24)
	_troncos()
	for p: Vector2i in [Vector2i(9, 18), Vector2i(13, 19), Vector2i(15, 17), Vector2i(11, 16)]:
		_p(p.x, p.y, FUEGO[1])
	_disco(12, 9, 3, Color(0.55, 0.55, 0.55, 0.7))
	_disco(9, 5, 2, Color(0.6, 0.6, 0.6, 0.5))
	_guardar("objetos/fuego_contenido")

	# Barricada de tablas del Nivel 5 (32×24).
	_lienzo(32, 24)
	_bloque(3, 6, 3, 17, MADERA)
	_bloque(26, 6, 3, 17, MADERA)
	for y: int in [8, 13, 18]:
		_bloque(1, y, 30, 4, MADERA)
	_linea(Vector2i(4, 21), Vector2i(27, 8), MADERA[0])
	_linea(Vector2i(4, 22), Vector2i(27, 9), MADERA[2])
	_contorno()
	_guardar("objetos/barricada_tablas")

	# Muebles apilados de la barricada del Congreso (24×24).
	_lienzo(24, 24)
	_bloque(2, 12, 20, 10, MADERA)
	_r(4, 15, 7, 1, MADERA[0])
	_r(13, 15, 7, 1, MADERA[0])
	_bloque(5, 3, 7, 9, MADERA)
	_r(5, 9, 1, 3, MADERA[0])
	_r(11, 9, 1, 3, MADERA[0])
	_bloque(13, 6, 8, 6, MADERA)
	_r(14, 7, 6, 4, Color("#8c3a30"))
	_contorno()
	_guardar("objetos/barricada_muebles")

	# Cajas de documentos del Nivel 2 (24×24): sin pistas de cuál es cuál.
	for variante: String in ["ley", "epoca"]:
		_lienzo(24, 24)
		_bloque(2, 10, 20, 12, MADERA)
		_r(4, 6, 16, 5, PAPEL[2])
		_r(5, 4, 12, 3, PAPEL[1])
		_r(6, 8, 10, 1, PAPEL[0])
		var placa := BLANCO if variante == "ley" else PAPEL[1]
		_r(8, 14, 8, 4, placa)
		_contorno()
		_guardar("objetos/caja_documentos_" + variante)

	# Mesa de carpintero (32×24).
	_lienzo(32, 24)
	_bloque(1, 8, 30, 5, MADERA)
	_r(3, 13, 3, 10, MADERA[0])
	_r(26, 13, 3, 10, MADERA[0])
	_r(5, 18, 22, 2, MADERA[1])
	_r(8, 5, 10, 3, Color("#9aa0a8"))
	_r(18, 6, 4, 2, MADERA[2])
	_contorno()
	_guardar("objetos/mesa_carpintero")

	# Cantera del Nivel 3 (32×24): bloques de cantera verdosa y rosada.
	_lienzo(32, 24)
	_bloque(1, 12, 14, 11, [Color("#5f6b55"), Color("#7f8c72"), Color("#a3ae94")])
	_bloque(15, 12, 16, 11, [Color("#7a5450"), Color("#9c706a"), Color("#bf948c")])
	_bloque(7, 3, 16, 10, [Color("#5f6b55"), Color("#7f8c72"), Color("#a3ae94")])
	_contorno()
	_guardar("objetos/cantera")

	# Fogón (24×24): aro de piedras con lumbre.
	_lienzo(24, 24)
	_troncos()
	_llama(12, 19, 12, 10.0, FUEGO)
	for x: int in [2, 6, 10, 14, 18]:
		_bloque(x, 18, 5, 5, PIEDRA)
	_contorno()
	_guardar("objetos/fogon")

	# Trinchera (32×20): bordo de tierra con costales.
	_lienzo(32, 20)
	_r(0, 10, 32, 10, TIERRA[1])
	_r(0, 10, 32, 2, TIERRA[2])
	for x: int in [1, 9, 17, 25]:
		_bloque(x, 4, 7, 7, [Color("#8a7350"), Color("#b39a6e"), Color("#d1bd92")])
	_contorno()
	_guardar("objetos/trinchera")

	# Reliquias del Nivel 5 sobre su pedestal (24×32).
	for reliquia: String in ["campana", "libro", "reloj_arena"]:
		_lienzo(24, 32)
		_disco(12, 9, 9, Color(0.62, 0.84, 0.95, 0.35))
		_bloque(5, 20, 14, 11, PIEDRA)
		_bloque(3, 18, 18, 3, PIEDRA)
		_dibujo_reliquia(reliquia, 12, 10)
		_guardar("objetos/reliquia_" + reliquia)

	# Fuente-portal (48×48): pila de piedra con remolino luminoso.
	_lienzo(48, 48)
	_disco(24, 24, 22, PIEDRA[0])
	_disco(24, 24, 20, PIEDRA[1])
	_disco(24, 24, 16, Color("#2c3f73"))
	for i: int in 3:
		var radio := 13.0 - i * 4.0
		for a: int in 24:
			var ang := a * TAU / 24.0 + i * 0.7
			var largo := 0.55 + 0.45 * float(a % 6) / 5.0
			_p(
				roundi(24 + cos(ang) * radio * largo),
				roundi(24 + sin(ang) * radio * largo),
				[Color("#7fb0ff"), Color("#b6d4ff"), Color("#eaf3ff")][i]
			)
	_disco(24, 24, 2.5, Color("#eaf3ff"))
	_contorno()
	_guardar("objetos/portal")

	# Fuente de agua (32×32).
	_lienzo(32, 32)
	_disco(16, 19, 12, PIEDRA[0])
	_disco(16, 19, 10.5, PIEDRA[1])
	_disco(16, 19, 9, AGUA[0])
	_disco(15, 18, 6, AGUA[1])
	_bloque(13, 6, 6, 12, PIEDRA)
	_r(14, 2, 4, 4, AGUA[2])
	_p(12, 4, AGUA[2])
	_p(19, 4, AGUA[2])
	_contorno()
	_guardar("objetos/fuente")

	# Estación de respaldo (32×32): repisa con cubeta, martillo y pala.
	_lienzo(32, 32)
	_bloque(2, 4, 28, 3, MADERA)
	_r(3, 7, 2, 24, MADERA[0])
	_r(27, 7, 2, 24, MADERA[0])
	_bloque(2, 20, 28, 3, MADERA)
	_r(7, 13, 6, 7, Color("#7d8794"))
	_r(7, 13, 6, 1, Color("#aab3bf"))
	_r(16, 9, 2, 11, MADERA[2])
	_r(14, 9, 6, 3, Color("#5a5e66"))
	_r(23, 8, 2, 10, MADERA[2])
	_r(21, 16, 6, 4, Color("#9aa0a8"))
	_contorno()
	_guardar("objetos/estacion_respaldo")


func _troncos() -> void:
	_linea(Vector2i(4, 22), Vector2i(19, 19), MADERA[0])
	_linea(Vector2i(4, 21), Vector2i(19, 18), MADERA[1])
	_linea(Vector2i(5, 18), Vector2i(20, 22), MADERA[0])
	_linea(Vector2i(5, 19), Vector2i(20, 21), MADERA[2])


func _dibujo_reliquia(tipo: String, cx: int, cy: int) -> void:
	match tipo:
		"campana":
			_disco(cx, cy - 2, 4, ORO[1])
			_r(cx - 5, cy, 11, 4, ORO[1])
			_r(cx - 6, cy + 3, 13, 2, ORO[0])
			_r(cx - 3, cy - 4, 2, 3, ORO[2])
			_p(cx, cy + 6, ORO[0])
			_r(cx - 1, cy - 8, 3, 2, ORO[0])
		"libro":
			_r(cx - 6, cy - 5, 12, 11, VERDE)
			_r(cx - 5, cy - 4, 10, 9, Color("#4f9a5c"))
			_r(cx - 1, cy - 5, 2, 11, Color("#2c5a35"))
			_r(cx - 4, cy - 2, 2, 2, ORO[2])
			_r(cx + 2, cy - 2, 2, 2, ORO[2])
			_r(cx - 6, cy + 5, 12, 1, PAPEL[2])
		"reloj_arena":
			_r(cx - 5, cy - 7, 11, 2, ORO[0])
			_r(cx - 5, cy + 6, 11, 2, ORO[0])
			for i: int in 6:
				var medio := 4 - mini(i, 5 - i) * 1
				_r(cx - medio, cy - 5 + i, medio * 2 + 1, 1, Color("#cfe6f5"))
				_r(cx - medio, cy + 5 - i, medio * 2 + 1, 1, Color("#cfe6f5"))
			_r(cx - 2, cy + 3, 5, 2, Color("#e6c27a"))
			_p(cx, cy, Color("#e6c27a"))
	_contorno()


# ================================================================ iconos 16×16


func _icono(tipo: String) -> void:
	_lienzo(16, 16)
	match tipo:
		"rollo":
			_r(3, 4, 10, 8, PAPEL[2])
			_r(2, 3, 2, 10, PAPEL[1])
			_r(12, 3, 2, 10, PAPEL[1])
			_r(5, 6, 6, 1, PAPEL[0])
			_r(5, 8, 6, 1, PAPEL[0])
			_r(5, 10, 4, 1, PAPEL[0])
		"hoja":
			_r(3, 2, 10, 12, PAPEL[2])
			_r(10, 2, 3, 3, PAPEL[1])
			for y: int in [5, 7, 9, 11]:
				_r(5, y, 6, 1, PAPEL[0])
		"losa":
			_bloque(1, 4, 14, 9, PIEDRA)
			_p(5, 7, PIEDRA[0])
			_p(10, 9, PIEDRA[0])
		"brea":
			_r(3, 6, 10, 8, Color("#2b2522"))
			_r(2, 5, 12, 2, Color("#4a403b"))
			_r(4, 4, 8, 2, Color("#141110"))
			_p(6, 3, Color("#141110"))
		"tea", "tea_encendida":
			_linea(Vector2i(4, 14), Vector2i(10, 6), MADERA[1])
			_linea(Vector2i(5, 14), Vector2i(11, 6), MADERA[0])
			_r(9, 4, 4, 4, Color("#6b5a48"))
			if tipo == "tea_encendida":
				_llama(11, 5, 6, 6.0, FUEGO)
		"campana", "libro", "reloj_arena":
			_dibujo_reliquia(tipo, 8, 8)
			return
		"gallo":
			_disco(7, 9, 4.5, Color("#b5622e"))
			_disco(11, 5, 2.5, Color("#c9753a"))
			_r(10, 1, 3, 2, ROJO)
			_p(14, 5, ORO[1])
			_r(1, 4, 3, 5, Color("#2f5a3a"))
			_r(6, 13, 1, 2, ORO[0])
			_r(9, 13, 1, 2, ORO[0])
		"recado":
			_r(2, 4, 12, 9, PAPEL[2])
			_linea(Vector2i(2, 4), Vector2i(8, 9), PAPEL[0])
			_linea(Vector2i(13, 4), Vector2i(8, 9), PAPEL[0])
			_disco(8, 9, 1.6, ROJO)
	_contorno()
