class_name ZonaAnomalia
extends Node2D
## Marca a un intruso temporal con un aura que pulsa y, al resolver el nivel,
## «cierra la grieta»: destello, mensaje de retorno y el intruso desaparece
## hacia su época (plan maestro, secciones 1.3 y 7.5).
##
## Uso: hija del nivel, con `intruso` apuntando al NPC fuera de época.
## El nivel llama `cerrar_grieta()` cuando el jugador gana por cualquier ruta.

signal grieta_cerrada

const RADIO_AURA := 26.0
const PULSO_SEG := 0.9
const CIERRE_SEG := 0.8
const MENSAJE_SEG := 2.5
const COLOR_AURA := Color(0.55, 0.35, 0.95, 0.45)

@export var intruso: NodePath
## Otros intrusos que regresan junto con el principal (opositores, escolta).
@export var acompanantes: Array[NodePath] = []
@export var datos: IntrusoTemporal

var cerrada: bool = false

var _pulso: Tween = null
var _mensaje: Label = null


func _ready() -> void:
	var nodo := _nodo_intruso()
	if nodo != null:
		global_position = nodo.global_position
	z_index = -1
	_pulso = create_tween().set_loops()
	(
		_pulso
		. tween_property(self, "scale", Vector2(1.15, 1.15), PULSO_SEG)
		. set_trans(Tween.TRANS_SINE)
		. set_ease(Tween.EASE_IN_OUT)
	)
	(
		_pulso
		. tween_property(self, "scale", Vector2.ONE, PULSO_SEG)
		. set_trans(Tween.TRANS_SINE)
		. set_ease(Tween.EASE_IN_OUT)
	)


func _draw() -> void:
	draw_circle(Vector2.ZERO, RADIO_AURA, COLOR_AURA)
	draw_arc(Vector2.ZERO, RADIO_AURA, 0.0, TAU, 32, Color(0.8, 0.7, 1.0, 0.8), 2.0)


## Cierra la grieta: el intruso regresa a su época. Se puede llamar una vez.
func cerrar_grieta() -> void:
	if cerrada:
		return
	cerrada = true
	if _pulso != null:
		_pulso.kill()
	var nodo := _nodo_intruso()
	_mostrar_mensaje()
	var cierre := create_tween()
	cierre.tween_property(self, "scale", Vector2(2.2, 2.2), CIERRE_SEG)
	cierre.parallel().tween_property(self, "self_modulate:a", 0.0, CIERRE_SEG)
	if nodo != null:
		cierre.parallel().tween_property(nodo, "modulate:a", 0.0, CIERRE_SEG)
		cierre.tween_callback(nodo.queue_free)
	for ruta: NodePath in acompanantes:
		var otro := get_node_or_null(ruta) as CanvasItem
		if otro != null:
			var tw := create_tween()
			tw.tween_property(otro, "modulate:a", 0.0, CIERRE_SEG)
			tw.tween_callback(otro.queue_free)
	grieta_cerrada.emit()


func texto_retorno() -> String:
	if datos != null and datos.mensaje_retorno != "":
		return datos.mensaje_retorno
	return "El intruso regresa a su época"


func _nodo_intruso() -> Node2D:
	if intruso.is_empty():
		return null
	return get_node_or_null(intruso) as Node2D


func _mostrar_mensaje() -> void:
	_mensaje = Label.new()
	_mensaje.name = "MensajeRetorno"
	_mensaje.text = texto_retorno()
	_mensaje.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_mensaje.size = Vector2(240, 24)
	_mensaje.top_level = true
	_mensaje.z_index = 60
	add_child(_mensaje)
	_mensaje.global_position = global_position + Vector2(-120, -64)
	var tw := _mensaje.create_tween()
	tw.tween_interval(MENSAJE_SEG)
	tw.tween_property(_mensaje, "modulate:a", 0.0, 0.5)
	tw.tween_callback(_mensaje.queue_free)
