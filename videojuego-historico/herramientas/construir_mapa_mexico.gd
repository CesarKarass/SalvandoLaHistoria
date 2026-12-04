extends SceneTree
## Genera el arte del mapa general de México (paso 3 del plan maestro).
## Produce en `arte/mapa/`:
##   · mapa_mexico.png  (960×544, pergamino, país completo)
##   · mapa_bajio.png   (960×544, recorte del Bajío a escala ×4)
##   · marcador.png / marcador_bloqueado.png (sellos de cera de los niveles)
##   · postal_n1..n5.png (ilustraciones de la ficha de cada nivel)
##
## Se ejecuta sin editor y se puede volver a correr cuando cambie el arte:
##   flatpak run org.godotengine.Godot --headless --path . \
##       --script res://herramientas/construir_mapa_mexico.gd
##
## La proyección es la del plan maestro: 26.4 px por grado, con el mapa
## completo de 960×544 dentro de lon 119.98°O … 83.6°O y lat 33.89°N … 13.3°N.
## Las coordenadas de los niveles son las del plan (sección 3.2) y se dibujan
## tal cual para que el mapa y los marcadores coincidan.

const ANCHO := 960
const ALTO := 544
const PX_GRADO := 26.4
const LON_OESTE := 119.98
const LAT_NORTE := 33.89
const RUTA_ARTE := "res://arte/mapa/"

# Paleta pergamino: mar verde apagado, tierra arena, tinta sepia.
const MAR := Color("#6f8377")
const MAR_OSCURO := Color("#5d7266")
const TIERRA := Color("#d8be8c")
const TIERRA_CLARA := Color("#e3cda1")
const SOMBRA := Color("#b99b6b")
const COSTA := Color("#4e3a28")
const TINTA := Color("#5b4530")
const TINTA_CLARA := Color("#8a6e50")
const PAPEL := Color("#e8d5a8")
const PAPEL_OSCURO := Color("#d9c193")

# Recorte del Bajío: centro (499, 340) con escala ×4.
const CENTRO_BAJIO := Vector2(499.0, 340.0)
const ESCALA_BAJIO := 4.0

var _img: Image
var _escala := 1.0
var _centro := Vector2.ZERO
var _rng := RandomNumberGenerator.new()


func _init() -> void:
	_rng.seed = 1810
	_crear_directorio()
	_dibujar_mapa(RUTA_ARTE + "mapa_mexico.png", 1.0, Vector2.ZERO, false)
	_dibujar_mapa(RUTA_ARTE + "mapa_bajio.png", ESCALA_BAJIO, CENTRO_BAJIO, true)
	_dibujar_marcadores()
	_dibujar_postales()
	print("MAPA_MEXICO_OK")
	quit()


func _crear_directorio() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(RUTA_ARTE))


## Convierte latitud/longitud a píxeles del lienzo (según la escala activa).
## `lon` va en grados negativos al oeste (p. ej. -100.93 para Dolores).
func _pt(lon: float, lat: float) -> Vector2:
	var base := Vector2((LON_OESTE + lon) * PX_GRADO, (LAT_NORTE - lat) * PX_GRADO)
	if _escala == 1.0:
		return base
	return (base - _centro) * _escala + Vector2(ANCHO, ALTO) / 2.0


func _dibujar_mapa(ruta: String, escala: float, centro: Vector2, recorte: bool) -> void:
	_escala = escala
	_centro = centro
	_img = Image.create(ANCHO, ALTO, false, Image.FORMAT_RGBA8)
	_img.fill(PAPEL)
	_pintar_mar()
	_pintar_tierra()
	if not recorte:
		_pintar_mar_rayado()
		_pintar_montanas()
		_pintar_rios()
		_pintar_recuadro_bajio()
		_pintar_compass()
		_pintar_marco()
	else:
		_pintar_mar_rayado()
		_pintar_montanas()
		_pintar_rios()
		_pintar_caminos_bajio()
		_pintar_marco()
	var err := _img.save_png(ProjectSettings.globalize_path(ruta))
	print("MAPA: ", ruta.get_file(), " escala=", escala, " -> ", "OK" if err == OK else str(err))


func _pintar_mar() -> void:
	_img.fill(MAR)
	# Manchas suaves para que el mar no quede plano.
	for i: int in 1400:
		var x := _rng.randi_range(0, ANCHO - 1)
		var y := _rng.randi_range(0, ALTO - 1)
		var c := MAR_OSCURO if i % 2 == 0 else Color("#7b9083")
		_punto(x, y, c)


func _pintar_mar_rayado() -> void:
	# Rayado corto horizontal, típico de los mapas antiguos.
	for y: int in range(6, ALTO, 14):
		var x := (y * 7) % 24
		while x < ANCHO:
			if _es_mar(x, y):
				for d: int in 5:
					_punto(x + d, y, MAR_OSCURO)
			x += 26


func _es_mar(x: int, y: int) -> bool:
	if x < 0 or y < 0 or x >= ANCHO or y >= ALTO:
		return false
	return _img.get_pixel(x, y).is_equal_approx(MAR) \
			or _img.get_pixel(x, y).is_equal_approx(MAR_OSCURO) \
			or _img.get_pixel(x, y).is_equal_approx(Color("#7b9083"))


func _pintar_tierra() -> void:
	var continente: PackedVector2Array = [
		_pt(-117.02, 32.53), _pt(-115.47, 32.66), _pt(-114.80, 32.49),
		_pt(-110.97, 31.33), _pt(-109.55, 31.33), _pt(-106.47, 31.78),
		_pt(-104.42, 29.56), _pt(-100.53, 28.70), _pt(-99.52, 27.50),
		_pt(-97.50, 25.88), _pt(-97.75, 23.75), _pt(-97.86, 22.25),
		_pt(-97.35, 20.60), _pt(-96.13, 19.20), _pt(-95.20, 18.40),
		_pt(-94.42, 18.13), _pt(-91.80, 18.65), _pt(-90.53, 19.85),
		_pt(-90.40, 20.95), _pt(-89.65, 21.30), _pt(-86.80, 21.20),
		_pt(-87.45, 19.60), _pt(-88.30, 18.50), _pt(-89.15, 17.80),
		_pt(-90.45, 17.25), _pt(-90.45, 16.10), _pt(-92.00, 15.90),
		_pt(-92.26, 14.90), _pt(-93.80, 15.70), _pt(-95.20, 16.20),
		_pt(-99.90, 16.85), _pt(-101.50, 17.60), _pt(-102.20, 17.94),
		_pt(-104.30, 19.05), _pt(-105.25, 20.60), _pt(-105.70, 22.10),
		_pt(-106.42, 23.20), _pt(-108.90, 25.60), _pt(-110.90, 27.90),
		_pt(-113.50, 31.30), _pt(-114.60, 31.90), _pt(-114.80, 32.49),
	]
	var peninsula: PackedVector2Array = [
		_pt(-117.02, 32.53), _pt(-116.60, 31.90), _pt(-115.90, 30.50),
		_pt(-114.10, 28.00), _pt(-112.30, 27.30), _pt(-111.30, 26.00),
		_pt(-110.30, 24.10), _pt(-109.90, 22.88), _pt(-110.10, 23.20),
		_pt(-110.70, 24.50), _pt(-111.80, 26.50), _pt(-113.20, 28.00),
		_pt(-114.40, 29.80), _pt(-114.80, 31.00), _pt(-114.90, 32.40),
	]
	_poligono(continente, TIERRA)
	_poligono(peninsula, TIERRA)
	# Sombreado interior y contorno de costa.
	for p: Vector2 in continente:
		_disco(p, 2.4, COSTA)
	for p: Vector2 in peninsula:
		_disco(p, 2.4, COSTA)
	_contorno(continente, COSTA, 1)
	_contorno(peninsula, COSTA, 1)
	# Ruido de papel sobre la tierra.
	for i: int in 2200:
		var x := _rng.randi_range(0, ANCHO - 1)
		var y := _rng.randi_range(0, ALTO - 1)
		if not _es_mar(x, y) and _img.get_pixel(x, y).is_equal_approx(TIERRA):
			_punto(x, y, TIERRA_CLARA if i % 3 == 0 else SOMBRA)


func _pintar_montanas() -> void:
	var sierras: Array[Vector2] = [
		Vector2(-107.0, 28.5), Vector2(-106.6, 27.2), Vector2(-106.2, 25.9),
		Vector2(-105.8, 24.6), Vector2(-105.2, 23.2), Vector2(-104.6, 21.9),
		Vector2(-104.0, 20.7), Vector2(-103.4, 19.8),
		Vector2(-100.6, 26.0), Vector2(-100.1, 24.6), Vector2(-99.7, 23.2),
		Vector2(-99.3, 21.9), Vector2(-98.9, 20.7),
		Vector2(-103.0, 19.4), Vector2(-101.5, 19.2), Vector2(-100.0, 19.1),
		Vector2(-98.5, 19.1), Vector2(-97.0, 19.0),
		Vector2(-99.0, 17.4), Vector2(-97.8, 17.0), Vector2(-96.8, 16.8),
		Vector2(-113.5, 28.0), Vector2(-112.0, 25.5), Vector2(-110.5, 23.5),
		Vector2(-92.0, 16.4), Vector2(-90.5, 17.0),
	]
	for i: int in sierras.size():
		var p := _pt(sierras[i].x, sierras[i].y)
		_montana(p, 7.0 if i % 2 == 0 else 6.0, TINTA if i % 2 == 0 else TINTA_CLARA)


func _pintar_rios() -> void:
	var rios: Array[PackedVector2Array] = [
		PackedVector2Array([
			_pt(-106.5, 31.8), _pt(-105.0, 30.0), _pt(-103.0, 28.5),
			_pt(-101.0, 26.5), _pt(-99.5, 25.8),
		]),
		PackedVector2Array([_pt(-100.2, 19.3), _pt(-101.5, 20.0), _pt(-103.0, 20.2)]),
		PackedVector2Array([_pt(-99.5, 17.9), _pt(-101.0, 18.2), _pt(-102.5, 18.6)]),
	]
	for rio: PackedVector2Array in rios:
		_contorno(rio, Color("#5b7f86"), 1)


func _pintar_recuadro_bajio() -> void:
	var a := Vector2(481.0, 320.0)
	var b := Vector2(573.0, 404.0)
	_marco_punteado(Rect2(a, b - a), Color("#7a2d22"), 1)


func _pintar_caminos_bajio() -> void:
	var dolores := _pt_a_px(Vector2(503.0, 336.0))
	var guanajuato := _pt_a_px(Vector2(495.0, 340.0))
	var cdmx := _pt_a_px(Vector2(547.0, 381.0))
	_linea_punteada(dolores, guanajuato, COSTA, 2)
	_linea_punteada(guanajuato, cdmx, COSTA, 2)
	_linea_punteada(dolores, cdmx, TINTA_CLARA, 1)
	for p: Vector2 in [dolores, guanajuato, cdmx]:
		_casita(p, 9.0 * _escala)


## Convierte una coordenada del mapa principal (px) a la escala activa.
func _pt_a_px(p: Vector2) -> Vector2:
	if _escala == 1.0:
		return p
	return (p - _centro) * _escala + Vector2(ANCHO, ALTO) / 2.0


func _pintar_compass() -> void:
	var c := Vector2(886.0, 468.0)
	_disco(c, 20.0, PAPEL_OSCURO)
	_anillo(c, 20.0, TINTA)
	_anillo(c, 15.0, TINTA_CLARA)
	_triangulo(c + Vector2(0.0, -17.0), c + Vector2(-4.0, 0.0), c + Vector2(4.0, 0.0),
			Color("#7a2d22"))
	_triangulo(c + Vector2(0.0, 17.0), c + Vector2(-4.0, 0.0), c + Vector2(4.0, 0.0), TINTA)
	_linea(c + Vector2(-17.0, 0.0), c + Vector2(17.0, 0.0), TINTA, 1)
	_linea(c + Vector2(0.0, -17.0), c + Vector2(0.0, 17.0), TINTA, 1)


func _pintar_marco() -> void:
	_marco(Rect2(6, 6, ANCHO - 12, ALTO - 12), COSTA, 2)
	_marco(Rect2(11, 11, ANCHO - 22, ALTO - 22), TINTA_CLARA, 1)


func _dibujar_marcadores() -> void:
	var sello := Image.create(28, 28, false, Image.FORMAT_RGBA8)
	sello.fill(Color(0, 0, 0, 0))
	_disco_img(sello, Vector2(14, 14), 12.0, Color("#8c3226"))
	_anillo_img(sello, Vector2(14, 14), 12.0, Color("#3b2117"))
	_disco_img(sello, Vector2(14, 14), 8.0, Color("#c25a3a"))
	_disco_img(sello, Vector2(14, 14), 3.0, Color("#f2ce44"))
	sello.save_png(ProjectSettings.globalize_path(RUTA_ARTE + "marcador.png"))
	var gris := Image.create(28, 28, false, Image.FORMAT_RGBA8)
	gris.fill(Color(0, 0, 0, 0))
	_disco_img(gris, Vector2(14, 14), 12.0, Color("#6b6257"))
	_anillo_img(gris, Vector2(14, 14), 12.0, Color("#2e2a24"))
	_disco_img(gris, Vector2(14, 14), 8.0, Color("#8a8072"))
	_disco_img(gris, Vector2(14, 14), 3.0, Color("#b5aca0"))
	gris.save_png(ProjectSettings.globalize_path(RUTA_ARTE + "marcador_bloqueado.png"))


func _dibujar_postales() -> void:
	var tipos := ["n1", "n2", "n3", "n4", "n5"]
	for tipo: String in tipos:
		var img := Image.create(240, 140, false, Image.FORMAT_RGBA8)
		img.fill(PAPEL)
		_pintar_postal(img, tipo)
		# Viñeta y marco.
		for x: int in 240:
			for d: int in 3:
				img.set_pixel(x, d, Color("#3b2a1a"))
				img.set_pixel(x, 139 - d, Color("#3b2a1a"))
		for y: int in 140:
			for d: int in 3:
				img.set_pixel(d, y, Color("#3b2a1a"))
				img.set_pixel(239 - d, y, Color("#3b2a1a"))
		img.save_png(ProjectSettings.globalize_path(RUTA_ARTE + "postal_" + tipo + ".png"))


func _pintar_postal(img: Image, tipo: String) -> void:
	match tipo:
		"n1":
			_sol(img, Vector2(190, 40), 18.0, Color("#c98b3a"))
			_rect_img(img, Rect2(60, 70, 70, 50), Color("#5a4030"))
			_rect_img(img, Rect2(130, 46, 34, 74), Color("#5a4030"))
			_tri_img(img, Vector2(52, 70), Vector2(138, 70), Vector2(95, 40), Color("#7a4a30"))
			_tri_img(img, Vector2(126, 46), Vector2(168, 46), Vector2(147, 26), Color("#7a4a30"))
			_linea_img(img, Vector2(147, 26), Vector2(147, 12), Color("#3b2a1a"), 2)
			_linea_img(img, Vector2(141, 17), Vector2(153, 17), Color("#3b2a1a"), 2)
			_rect_img(img, Rect2(86, 96, 16, 24), Color("#3b2a1a"))
			_rect_img(img, Rect2(138, 80, 10, 12), Color("#e8d5a8"))
		"n2":
			_rect_img(img, Rect2(50, 86, 140, 12), Color("#5a4030"))
			_rect_img(img, Rect2(58, 60, 124, 26), Color("#7a5a3a"))
			for i: int in 5:
				_rect_img(img, Rect2(66 + i * 24, 60, 8, 26), Color("#c9a97a"))
			_tri_img(img, Vector2(48, 60), Vector2(192, 60), Vector2(120, 30), Color("#7a5a3a"))
			_rect_img(img, Rect2(108, 40, 24, 8), Color("#c9a97a"))
			_disco_img(img, Vector2(120, 44), 4.0, Color("#3b2a1a"))
		"n3":
			_rect_img(img, Rect2(52, 56, 136, 60), Color("#6b4a32"))
			for i: int in 4:
				_rect_img(img, Rect2(52 + i * 34, 46, 12, 12), Color("#4a3322"))
			for i: int in 3:
				_rect_img(img, Rect2(52 + i * 34, 104, 12, 12), Color("#4a3322"))
			_rect_img(img, Rect2(96, 84, 30, 32), Color("#2e2118"))
			_tri_img(img, Vector2(82, 56), Vector2(140, 56), Vector2(111, 36), Color("#4a3322"))
		"n4":
			_rect_img(img, Rect2(40, 84, 130, 26), Color("#3f4a44"))
			_rect_img(img, Rect2(150, 66, 44, 44), Color("#3f4a44"))
			_rect_img(img, Rect2(58, 66, 26, 18), Color("#3f4a44"))
			_rect_img(img, Rect2(64, 52, 10, 16), Color("#2e2a24"))
			for i: int in 3:
				_disco_img(img, Vector2(142 + i * 12, 58 - i * 10), 6.0 - i, Color("#8a8072"))
			_disco_img(img, Vector2(66, 108), 9.0, Color("#2e2a24"))
			_disco_img(img, Vector2(100, 108), 9.0, Color("#2e2a24"))
			_disco_img(img, Vector2(136, 108), 9.0, Color("#2e2a24"))
			_linea_img(img, Vector2(30, 112), Vector2(210, 112), Color("#5a4030"), 2)
		"n5":
			_rect_img(img, Rect2(98, 70, 12, 46), Color("#5a4030"))
			_rect_img(img, Rect2(130, 70, 12, 46), Color("#5a4030"))
			_rect_img(img, Rect2(92, 52, 56, 18), Color("#5a4030"))
			_disco_img(img, Vector2(120, 120), 16.0, Color("#4a6a7a"))
			_disco_img(img, Vector2(120, 120), 12.0, Color("#7aa0ae"))
			for p: Vector2 in [Vector2(60, 40), Vector2(72, 30), Vector2(190, 34), Vector2(82, 26)]:
				_estrella(img, p, 4.0, Color("#c98b3a"))


func _sol(img: Image, c: Vector2, r: float, color: Color) -> void:
	_disco_img(img, c, r, color)
	for i: int in 8:
		var a := TAU * float(i) / 8.0
		_linea_img(img, c + Vector2(cos(a), sin(a)) * (r + 3.0),
				c + Vector2(cos(a), sin(a)) * (r + 9.0), color, 2)


func _estrella(img: Image, c: Vector2, r: float, color: Color) -> void:
	_disco_img(img, c, r, color)


func _casita(p: Vector2, tam: float) -> void:
	_rect_img(_img, Rect2(p.x - tam / 2.0, p.y - tam / 2.0, tam, tam), TINTA)
	_tri_img(_img, Vector2(p.x - tam / 2.0 - 1.0, p.y - tam / 2.0),
			Vector2(p.x + tam / 2.0 + 1.0, p.y - tam / 2.0),
			Vector2(p.x, p.y - tam), COSTA)


func _montana(c: Vector2, tam: float, color: Color) -> void:
	_triangulo(c + Vector2(-tam, tam), c + Vector2(tam, tam), c + Vector2(0.0, -tam), color)
	_triangulo(c + Vector2(-tam * 0.45, tam), c + Vector2(0.0, tam),
			c + Vector2(-tam * 0.35, -tam * 0.2), SOMBRA)


# --------------------------------------------------------------------------
# Utilidades de dibujo
# --------------------------------------------------------------------------

func _punto(x: int, y: int, color: Color) -> void:
	if x >= 0 and y >= 0 and x < ANCHO and y < ALTO:
		_img.set_pixel(x, y, color)


func _poligono(pts: PackedVector2Array, color: Color) -> void:
	if pts.size() < 3:
		return
	var min_y := 1e9
	var max_y := -1e9
	for p: Vector2 in pts:
		min_y = minf(min_y, p.y)
		max_y = maxf(max_y, p.y)
	for y: int in range(int(min_y), int(max_y) + 1):
		var xs: Array[float] = []
		for i: int in pts.size():
			var a := pts[i]
			var b := pts[(i + 1) % pts.size()]
			if (a.y <= float(y) and b.y > float(y)) or (b.y <= float(y) and a.y > float(y)):
				xs.append(a.x + (float(y) - a.y) / (b.y - a.y) * (b.x - a.x))
		xs.sort()
		var k := 0
		while k + 1 < xs.size():
			for x: int in range(int(ceil(xs[k])), int(floor(xs[k + 1])) + 1):
				_punto(x, y, color)
			k += 2


func _contorno(pts: PackedVector2Array, color: Color, grosor: int) -> void:
	for i: int in pts.size():
		_linea(pts[i], pts[(i + 1) % pts.size()], color, grosor)


func _linea(a: Vector2, b: Vector2, color: Color, grosor: int) -> void:
	_linea_img(_img, a, b, color, grosor)


func _linea_img(img: Image, a: Vector2, b: Vector2, color: Color, grosor: int) -> void:
	var d := b - a
	var pasos := int(maxf(absf(d.x), absf(d.y))) + 1
	for i: int in pasos + 1:
		var p := a + d * (float(i) / float(pasos))
		for dx: int in grosor:
			for dy: int in grosor:
				var x := int(p.x) + dx
				var y := int(p.y) + dy
				if x >= 0 and y >= 0 and x < img.get_width() and y < img.get_height():
					img.set_pixel(x, y, color)


func _linea_punteada(a: Vector2, b: Vector2, color: Color, grosor: int) -> void:
	var d := b - a
	var largo := d.length()
	var pasos := int(largo / 6.0) + 1
	for i: int in pasos:
		if i % 2 == 0:
			_linea(a + d * (float(i) / float(pasos)), a + d * (float(i + 1) / float(pasos)), color, grosor)


func _marco(r: Rect2, color: Color, grosor: int) -> void:
	for g: int in grosor:
		_linea(Vector2(r.position.x, r.position.y + g), Vector2(r.end.x, r.position.y + g), color, 1)
		_linea(Vector2(r.position.x, r.end.y - g), Vector2(r.end.x, r.end.y - g), color, 1)
		_linea(Vector2(r.position.x + g, r.position.y), Vector2(r.position.x + g, r.end.y), color, 1)
		_linea(Vector2(r.end.x - g, r.position.y), Vector2(r.end.x - g, r.end.y), color, 1)


func _marco_punteado(r: Rect2, color: Color, grosor: int) -> void:
	_linea_punteada(r.position, Vector2(r.end.x, r.position.y), color, grosor)
	_linea_punteada(Vector2(r.end.x, r.position.y), r.end, color, grosor)
	_linea_punteada(r.end, Vector2(r.position.x, r.end.y), color, grosor)
	_linea_punteada(Vector2(r.position.x, r.end.y), r.position, color, grosor)


func _disco(c: Vector2, r: float, color: Color) -> void:
	_disco_img(_img, c, r, color)


func _anillo(c: Vector2, r: float, color: Color) -> void:
	_anillo_img(_img, c, r, color)


func _disco_img(img: Image, c: Vector2, r: float, color: Color) -> void:
	for y: int in range(int(c.y - r), int(c.y + r) + 1):
		for x: int in range(int(c.x - r), int(c.x + r) + 1):
			if Vector2(float(x), float(y)).distance_to(c) <= r:
				if x >= 0 and y >= 0 and x < img.get_width() and y < img.get_height():
					img.set_pixel(x, y, color)


func _anillo_img(img: Image, c: Vector2, r: float, color: Color) -> void:
	var pasos := int(TAU * r * 2.0) + 8
	for i: int in pasos:
		var a := TAU * float(i) / float(pasos)
		var x := int(c.x + cos(a) * r)
		var y := int(c.y + sin(a) * r)
		if x >= 0 and y >= 0 and x < img.get_width() and y < img.get_height():
			img.set_pixel(x, y, color)


func _triangulo(a: Vector2, b: Vector2, c: Vector2, color: Color) -> void:
	_tri_img(_img, a, b, c, color)


func _tri_img(img: Image, a: Vector2, b: Vector2, c: Vector2, color: Color) -> void:
	var pts := PackedVector2Array([a, b, c])
	var min_y := int(minf(a.y, minf(b.y, c.y)))
	var max_y := int(maxf(a.y, maxf(b.y, c.y)))
	for y: int in range(min_y, max_y + 1):
		var xs: Array[float] = []
		for i: int in 3:
			var p1 := pts[i]
			var p2 := pts[(i + 1) % 3]
			if (p1.y <= float(y) and p2.y > float(y)) or (p2.y <= float(y) and p1.y > float(y)):
				xs.append(p1.x + (float(y) - p1.y) / (p2.y - p1.y) * (p2.x - p1.x))
		if xs.size() == 2:
			xs.sort()
			for x: int in range(int(ceil(xs[0])), int(floor(xs[1])) + 1):
				if x >= 0 and y >= 0 and x < img.get_width() and y < img.get_height():
					img.set_pixel(x, y, color)


func _rect_img(img: Image, r: Rect2, color: Color) -> void:
	for y: int in range(int(r.position.y), int(r.end.y)):
		for x: int in range(int(r.position.x), int(r.end.x)):
			if x >= 0 and y >= 0 and x < img.get_width() and y < img.get_height():
				img.set_pixel(x, y, color)
