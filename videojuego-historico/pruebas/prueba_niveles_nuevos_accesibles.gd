extends Node2D
## Niveles 2, 3 y 5 (mapas generados por herramientas/construir_mapas_niveles.gd):
## desde la aparición inicial se llega a cada lugar de `PuntosClave` y a la
## salida al mapa general, igual que cada objeto con el que se interactúa.
## Misma técnica que prueba_nivel1_accesible: cuadrícula
## de 8 px con las colisiones fijas (capa 2) engordadas con el radio del jugador.
## También revisa el tamaño (similar o mayor al Nivel 1, 172x96 tiles).
##
## Ejecuta: godot --headless --path <proyecto> res://pruebas/prueba_niveles_nuevos_accesibles.tscn

const CELDA := 8.0
const RADIO_JUGADOR := 10.0
const RADIO_INTERACCION := 36.0
const CAPA_MUROS := 2
const TAMANO_NIVEL_1 := Vector2i(172, 96)

const NIVELES: Dictionary = {
	"nivel2": "res://escenas/niveles/nivel_03_congreso_1857/nivel_03_congreso_1857.tscn",
	"nivel3":
	"res://escenas/niveles/nivel_04_alhondiga_granaditas/nivel_04_alhondiga_granaditas.tscn",
	"nivel5": "res://escenas/niveles/nivel_05_convergencia/nivel_05_convergencia.tscn",
}
## Niveles que usan el temporizador del evento a propósito (Nivel 3: 240 s,
## sección 6.3 del plan). Los demás no deben tenerlo.
const CON_TEMPORIZADOR: Array[String] = ["nivel3"]


func _ready() -> void:
	_run()


func _run() -> void:
	var r: Array[String] = []
	for clave: String in NIVELES:
		var nivel := (load(NIVELES[clave]) as PackedScene).instantiate() as Node2D
		add_child(nivel)
		await get_tree().process_frame
		r.append_array(_revisar(clave, nivel))
		remove_child(nivel)
		nivel.queue_free()
		await get_tree().process_frame
	for linea: String in r:
		print("TEST: ", linea)
	print("TEST_DONE")
	get_tree().quit()


func _revisar(clave: String, nivel: Node2D) -> Array[String]:
	var r: Array[String] = []
	var suelo := nivel.get_node("CapaSuelo") as TileMapLayer
	var usado := suelo.get_used_rect()
	r.append(
		(
			"%s_tamano_minimo=%s"
			% [clave, str(usado.size.x >= TAMANO_NIVEL_1.x and usado.size.y >= TAMANO_NIVEL_1.y)]
		)
	)
	var es_evento := nivel is EventBase
	r.append("%s_es_evento=%s" % [clave, str(es_evento)])
	if es_evento:
		var temporizador := (nivel as EventBase).use_timer
		r.append(
			"%s_temporizador_esperado=%s" % [clave, str(temporizador == (clave in CON_TEMPORIZADOR))]
		)
	var limites := Rect2(Vector2(usado.position * 16), Vector2(usado.size * 16))
	var ancho := int(limites.size.x / CELDA)
	var alto := int(limites.size.y / CELDA)
	var bloqueada := PackedByteArray()
	bloqueada.resize(ancho * alto)
	for cuerpo in nivel.find_children("*", "StaticBody2D", true, false):
		var sb := cuerpo as StaticBody2D
		if (sb.collision_layer & CAPA_MUROS) == 0:
			continue
		for forma in sb.find_children("*", "CollisionShape2D", false, false):
			_marcar(forma as CollisionShape2D, bloqueada, ancho, alto)

	var spawn := (nivel.get_node("PuntosDeAparicion/AparicionInicial") as Node2D).global_position
	var jugador := nivel.find_child("Jugador", true, false) as Node2D
	r.append(
		(
			"%s_jugador_en_aparicion=%s"
			% [clave, str(jugador != null and jugador.global_position.distance_to(spawn) < 1.0)]
		)
	)
	var alcanzable := _recorrer(_celda_de(spawn), bloqueada, ancho, alto)
	r.append("%s_aparicion_libre=%s" % [clave, str(alcanzable.size() > 0)])

	var faltan: Array[String] = []
	var puntos := nivel.get_node("PuntosClave").get_children()
	for punto in puntos:
		if not _cerca_de_alcanzable((punto as Node2D).global_position, alcanzable):
			faltan.append(punto.name)
	# Objetos con los que se interactúa (recogibles, mesas de fabricación).
	for nodo in nivel.get_node("CapaObjetos").find_children("*", "Area2D", true, false):
		if (
			nodo.has_method("interact")
			and not _cerca_de_alcanzable((nodo as Node2D).global_position, alcanzable)
		):
			faltan.append(nodo.name)
	var salida := nivel.get_node_or_null("Salida") as Node2D
	if salida == null or not _cerca_de_alcanzable(salida.global_position, alcanzable):
		faltan.append("Salida")
	var salida_lejos := salida != null and salida.global_position.distance_to(spawn) > 48.0
	r.append("%s_salida_lejos_de_aparicion=%s" % [clave, str(salida_lejos)])
	r.append("%s_puntos_clave=%d" % [clave, puntos.size()])
	r.append("%s_todo_alcanzable=%s" % [clave, str(faltan.is_empty())])
	if not faltan.is_empty():
		r.append("%s_no_alcanzables=%s" % [clave, ", ".join(faltan)])
	return r


func _celda_de(p: Vector2) -> Vector2i:
	return Vector2i(int(p.x / CELDA), int(p.y / CELDA))


func _marcar(forma: CollisionShape2D, bloqueada: PackedByteArray, ancho: int, alto: int) -> void:
	if forma.disabled or forma.shape == null:
		return
	var mitad := Vector2.ZERO
	if forma.shape is RectangleShape2D:
		mitad = (forma.shape as RectangleShape2D).size * forma.global_scale.abs() / 2.0
	elif forma.shape is CircleShape2D:
		var radio := (forma.shape as CircleShape2D).radius * absf(forma.global_scale.x)
		mitad = Vector2(radio, radio)
	else:
		return
	mitad += Vector2(RADIO_JUGADOR, RADIO_JUGADOR)
	var desde := _celda_de(forma.global_position - mitad)
	var hasta := _celda_de(forma.global_position + mitad)
	for y in range(maxi(desde.y, 0), mini(hasta.y, alto - 1) + 1):
		for x in range(maxi(desde.x, 0), mini(hasta.x, ancho - 1) + 1):
			bloqueada[y * ancho + x] = 1


func _recorrer(inicio: Vector2i, bloqueada: PackedByteArray, ancho: int, alto: int) -> Dictionary:
	var visto: Dictionary = {}
	if inicio.x < 0 or inicio.y < 0 or inicio.x >= ancho or inicio.y >= alto:
		return visto
	if bloqueada[inicio.y * ancho + inicio.x] == 1:
		return visto
	var cola: Array[Vector2i] = [inicio]
	visto[inicio] = true
	var i := 0
	while i < cola.size():
		var c := cola[i]
		i += 1
		for d: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
			var n := c + d
			if n.x < 0 or n.y < 0 or n.x >= ancho or n.y >= alto or visto.has(n):
				continue
			if bloqueada[n.y * ancho + n.x] == 1:
				continue
			visto[n] = true
			cola.append(n)
	return visto


func _cerca_de_alcanzable(p: Vector2, alcanzable: Dictionary) -> bool:
	var radio := int(ceilf(RADIO_INTERACCION / CELDA))
	var c := _celda_de(p)
	for dy in range(-radio, radio + 1):
		for dx in range(-radio, radio + 1):
			var n := c + Vector2i(dx, dy)
			if alcanzable.has(n) and Vector2(n * int(CELDA)).distance_to(p) <= RADIO_INTERACCION:
				return true
	return false
