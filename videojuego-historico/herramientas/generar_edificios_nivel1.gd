extends SceneTree
## Genera el arte de dos edificios de época del Nivel 1 (plan maestro 6.1,
## «ajustes de época») a partir de arte que ya está en el proyecto, para no
## salir de su paleta:
##   - arte/edificios/casa_del_curato.png: casa_adobe.png ensanchada (muro sin
##     ventanas repetido), con una segunda ventana y una cruz sobre la puerta;
##   - arte/edificios/carcel.png: azotea y muros de piedra del tileset colonial
##     (los mismos del fuerte), puerta de casa_adobe.png con herrajes y dos
##     ventanas con rejas.
## Todo pixel nuevo usa un color tomado de esas imágenes.
##
## Uso (desde videojuego-historico/):
##   godot --headless --path . -s res://herramientas/generar_edificios_nivel1.gd

const CASA_ADOBE := "res://arte/edificios/casa_adobe.png"
const TILESET := "res://arte/tilesets/tileset_colonial.png"
const SALIDA_CURATO := "res://arte/edificios/casa_del_curato.png"
const SALIDA_CARCEL := "res://arte/edificios/carcel.png"
const TILE := 16

## Columnas de casa_adobe.png (128 px): muro con puerta, muro liso y ventana.
const ADOBE_IZQ := Rect2i(0, 0, 64, 128)
const ADOBE_LISO := Rect2i(60, 0, 16, 128)
const ADOBE_DER := Rect2i(64, 0, 64, 128)
## Puerta y ventana de casa_adobe.png (para copiarlas).
const PUERTA := Rect2i(27, 90, 30, 38)
const VENTANA := Rect2i(78, 92, 24, 22)

## Tiles de piedra del tileset colonial (los del fuerte).
const PIEDRA_TECHO := [Vector2i(14, 2), Vector2i(15, 2)]
const PIEDRA_MURO := [Vector2i(12, 2), Vector2i(13, 2)]


func _initialize() -> void:
	var adobe := Image.load_from_file(ProjectSettings.globalize_path(CASA_ADOBE))
	var tiles := Image.load_from_file(ProjectSettings.globalize_path(TILESET))
	adobe.convert(Image.FORMAT_RGBA8)
	tiles.convert(Image.FORMAT_RGBA8)
	var r1 := _curato(adobe).save_png(ProjectSettings.globalize_path(SALIDA_CURATO))
	var r2 := _carcel(adobe, tiles).save_png(ProjectSettings.globalize_path(SALIDA_CARCEL))
	print("generar_edificios_nivel1: curato=%s carcel=%s" % [error_string(r1), error_string(r2)])
	quit(0 if r1 == OK and r2 == OK else 1)


func _curato(adobe: Image) -> Image:
	var img := Image.create(160, 128, false, Image.FORMAT_RGBA8)
	img.blit_rect(adobe, ADOBE_IZQ, Vector2i(0, 0))
	img.blit_rect(adobe, ADOBE_LISO, Vector2i(64, 0))
	img.blit_rect(adobe, ADOBE_LISO, Vector2i(80, 0))
	img.blit_rect(adobe, ADOBE_DER, Vector2i(96, 0))
	# Segunda ventana, en el tramo liso.
	img.blit_rect(adobe, VENTANA, Vector2i(66, VENTANA.position.y))
	# Cruz de madera sobre la cumbrera (casa del cura).
	var madera := _oscuro(adobe, PUERTA)
	var cx := img.get_width() / 2
	var base := _primera_fila_opaca(img, cx)
	for y: int in range(base - 11, base + 1):
		for x: int in range(cx - 1, cx + 1):
			img.set_pixel(x, y, madera)
	for x: int in range(cx - 4, cx + 4):
		for y: int in range(base - 8, base - 6):
			img.set_pixel(x, y, madera)
	return img


func _carcel(adobe: Image, tiles: Image) -> Image:
	var ancho := 8
	var img := Image.create(ancho * TILE, 6 * TILE, false, Image.FORMAT_RGBA8)
	for x: int in ancho:
		for y: int in 2:
			_tile(img, tiles, PIEDRA_TECHO[(x + y) % 2], Vector2i(x, y))
		for y: int in range(2, 6):
			_tile(img, tiles, PIEDRA_MURO[(x + y) % 2], Vector2i(x, y))
	# Contorno y sombra del alero: la azotea se separa del muro.
	var sombra := _oscuro(tiles, Rect2i(PIEDRA_MURO[0] * TILE, Vector2i(TILE, TILE)))
	for x: int in img.get_width():
		img.set_pixel(x, 0, sombra)
		for y: int in range(2 * TILE, 2 * TILE + 3):
			img.set_pixel(x, y, sombra)
	for y: int in img.get_height():
		img.set_pixel(0, y, sombra)
		img.set_pixel(img.get_width() - 1, y, sombra)
	# Puerta de madera con herrajes.
	var puerta_x := (img.get_width() - PUERTA.size.x) / 2
	var puerta_y := img.get_height() - PUERTA.size.y
	img.blit_rect(adobe, PUERTA, Vector2i(puerta_x, puerta_y))
	var hierro := _oscuro(tiles, Rect2i(PIEDRA_MURO[0] * TILE, Vector2i(TILE, TILE)))
	for banda_y: int in [puerta_y + 10, puerta_y + 24]:
		for x: int in range(puerta_x + 3, puerta_x + PUERTA.size.x - 3):
			img.set_pixel(x, banda_y, hierro)
	# Dos ventanas pequeñas con rejas.
	var claro := _claro(tiles, Rect2i(PIEDRA_TECHO[0] * TILE, Vector2i(TILE, TILE)))
	for ventana_x: int in [16, img.get_width() - 32]:
		var y0 := 2 * TILE + 12
		for y: int in range(y0, y0 + 14):
			for x: int in range(ventana_x, ventana_x + 16):
				var borde := x == ventana_x or x == ventana_x + 15 or y == y0 or y == y0 + 13
				var barra := (x - ventana_x) % 4 == 2
				img.set_pixel(x, y, claro if borde or barra else hierro)
	return img


func _primera_fila_opaca(img: Image, x: int) -> int:
	for y: int in img.get_height():
		if img.get_pixel(x, y).a > 0.0:
			return y
	return 0


func _tile(img: Image, tiles: Image, celda: Vector2i, destino: Vector2i) -> void:
	img.blit_rect(tiles, Rect2i(celda * TILE, Vector2i(TILE, TILE)), destino * TILE)


## Color opaco más oscuro (o más claro) de una región: así no se inventan colores.
func _oscuro(img: Image, r: Rect2i) -> Color:
	return _extremo(img, r, true)


func _claro(img: Image, r: Rect2i) -> Color:
	return _extremo(img, r, false)


func _extremo(img: Image, r: Rect2i, oscuro: bool) -> Color:
	var mejor := Color(0, 0, 0, 0)
	var valor := 2.0 if oscuro else -1.0
	for y: int in range(r.position.y, r.end.y):
		for x: int in range(r.position.x, r.end.x):
			var c := img.get_pixel(x, y)
			if c.a < 1.0:
				continue
			var v := c.get_luminance()
			if (oscuro and v < valor) or (not oscuro and v > valor):
				valor = v
				mejor = c
	return mejor
