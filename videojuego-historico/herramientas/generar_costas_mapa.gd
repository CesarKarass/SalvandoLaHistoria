extends SceneTree
## Calcula los polígonos de tierra firme de `arte/mapa/mapa_mexico.png` y los
## guarda en `datos/mapa/contorno_tierra.tres`. Volver a correrlo si cambia el
## arte del mapa (`herramientas/construir_mapa_mexico.gd`).
##
##   godot --headless --path <proyecto> --script res://herramientas/generar_costas_mapa.gd

const ARTE := "res://arte/mapa/mapa_mexico.png"
const SALIDA := "res://datos/mapa/contorno_tierra.tres"
## Tonos del mar en construir_mapa_mexico.gd (MAR, MAR_OSCURO y las olas).
## Los ríos usan otro tono (#5b7f86): cuentan como tierra y no bloquean.
const TONOS_MAR: Array[Color] = [Color("#6f8377"), Color("#5d7266"), Color("#7b9083")]
## Marco del pergamino: no es tierra caminable.
const MARCO := 12
## Tolerancia al simplificar el contorno, en píxeles.
const EPSILON := 1.5
## Se descartan manchas más chicas que esto (rótulos sobre el mar).
const AREA_MINIMA := 400.0


func _init() -> void:
	var img := (load(ARTE) as Texture2D).get_image()
	var tierra := BitMap.new()
	tierra.create(img.get_size())
	for y: int in range(MARCO, img.get_height() - MARCO):
		for x: int in range(MARCO, img.get_width() - MARCO):
			tierra.set_bit(x, y, not _es_mar(img.get_pixel(x, y)))
	var contorno := ContornoTierra.new()
	for poligono: PackedVector2Array in tierra.opaque_to_polygons(
		Rect2i(Vector2i.ZERO, img.get_size()), EPSILON
	):
		if absf(_area(poligono)) >= AREA_MINIMA:
			contorno.poligonos.append(poligono)
	var error := ResourceSaver.save(contorno, SALIDA)
	if error != OK:
		push_error("No se pudo guardar " + SALIDA)
	else:
		print("guardado ", SALIDA, " con ", contorno.poligonos.size(), " polígonos")
	quit()


func _es_mar(c: Color) -> bool:
	for tono: Color in TONOS_MAR:
		if c.is_equal_approx(tono):
			return true
	return false


func _area(poligono: PackedVector2Array) -> float:
	var suma := 0.0
	for i: int in poligono.size():
		var a := poligono[i]
		var b := poligono[(i + 1) % poligono.size()]
		suma += a.x * b.y - b.x * a.y
	return suma / 2.0
