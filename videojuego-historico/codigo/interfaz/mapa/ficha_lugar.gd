class_name FichaLugar
extends Control
## Ficha de un destino del mapa general: pergamino con lugar, época, ilustración
## y frase de contexto. Se abre al pisar un sello y deja viajar sólo si el
## destino está desbloqueado.

signal viajar_pedido(ficha: FichaMapa)
signal ocultada

var ficha_actual: FichaMapa

@onready var _titulo: Label = %Titulo
@onready var _estado: Label = %Estado
@onready var _fecha: Label = %Fecha
@onready var _imagen: TextureRect = %Imagen
@onready var _contexto: RichTextLabel = %Contexto
@onready var _mensaje: Label = %Mensaje
@onready var _boton_viajar: Button = %BotonViajar
@onready var _boton_cerrar: Button = %BotonCerrar


func _ready() -> void:
	visible = false
	_boton_cerrar.pressed.connect(ocultar)
	_boton_viajar.pressed.connect(_on_viajar)


func mostrar(ficha: FichaMapa, desbloqueada: bool, motivo: String) -> void:
	ficha_actual = ficha
	_titulo.text = ficha.nombre
	_estado.text = "ABIERTO" if desbloqueada else "BLOQUEADO"
	_estado.modulate = Color("#2f5d3a") if desbloqueada else Color("#8c3226")
	_fecha.text = ficha.fecha
	_contexto.text = ficha.contexto
	_imagen.texture = ficha.imagen
	_mensaje.text = "" if desbloqueada else motivo
	_mensaje.visible = not desbloqueada
	_boton_viajar.disabled = not desbloqueada
	_boton_viajar.text = ficha.accion
	visible = true
	if desbloqueada:
		_boton_viajar.grab_focus()
	else:
		_boton_cerrar.grab_focus()


func ocultar() -> void:
	if not visible:
		return
	visible = false
	ocultada.emit()


func _on_viajar() -> void:
	if ficha_actual == null or _boton_viajar.disabled:
		return
	var ficha := ficha_actual
	visible = false
	viajar_pedido.emit(ficha)


func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	if event.is_action_pressed("cancel"):
		get_viewport().set_input_as_handled()
		ocultar()
	elif event.is_action_pressed("confirm") and not _boton_viajar.disabled:
		get_viewport().set_input_as_handled()
		_on_viajar()
