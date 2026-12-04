class_name ArteGenerado
extends RefCounted
## Arte provisional dibujado por `herramientas/generar_arte_provisional.gd`
## (personajes, objetos e iconos de los niveles 2, 3 y 5). Si falta un PNG,
## quien lo pide vuelve al cuadro de color de `PlaceholderArt`.

const CARPETA := "res://arte/generado/"
## Personajes en lienzo de 64: el cuerpo ocupa las filas 22..63.
const ALTO_PERSONAJE := 64
const POSICION_PERSONAJE := Vector2(0, -24)
const CABEZA_PERSONAJE := -36.0


## `nombre` es relativo a `arte/generado/` («personajes/oidor») o una ruta
## completa `res://…png` (para reutilizar arte que ya existe, como Hidalgo).
static func textura(nombre: String) -> Texture2D:
	if nombre.is_empty():
		return null
	var ruta := nombre if nombre.begins_with("res://") else CARPETA + nombre + ".png"
	if not ResourceLoader.exists(ruta):
		return null
	return load(ruta) as Texture2D


static func icono(id: StringName) -> Texture2D:
	return textura("iconos/" + String(id))


## Pone la textura en el sprite con la base del dibujo junto al origen del
## nodo (los pies del personaje, la base del objeto). Devuelve la altura de la
## parte de arriba del dibujo, para subir los letreros.
static func colocar(sprite: Sprite2D, tex: Texture2D) -> float:
	sprite.texture = tex
	if tex.get_height() >= ALTO_PERSONAJE:
		sprite.position = POSICION_PERSONAJE
		return CABEZA_PERSONAJE
	sprite.position = Vector2(0, -tex.get_height() / 2.0 + 6.0)
	return sprite.position.y - tex.get_height() / 2.0


## Sube los letreros «Nombre» y «Aviso» del nodo por encima del dibujo.
static func subir_letreros(nodo: Node, arriba: float) -> void:
	var nombre := nodo.get_node_or_null("Nombre") as Control
	var aviso := nodo.get_node_or_null("Aviso") as Control
	if nombre != null:
		nombre.position.y = arriba - 20.0
	if aviso != null:
		# El aviso usa letra más grande que el nombre: va un renglón más arriba.
		aviso.position.y = arriba - (48.0 if nombre != null else 26.0)
