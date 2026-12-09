class_name HUDNacozari
extends CanvasLayer
## HUD del Nivel 4: presión de caldera, tramo del recorrido (Patio / Zona
## Urbana / El Seis) y pantalla de resultado. Sin introducción: el nivel
## arranca directamente. Paleta del proyecto (#140D09 / #D4A024).

signal reintentar_solicitado
signal volver_solicitado
signal pausa_solicitada

const COL_FONDO := Color("#140D09")
const COL_BORDE := Color("#D4A024")
const COL_TEXTO := Color("#F3E7CF")
const COL_ALERTA := Color("#E0703C")
const COL_APAGADO := Color(0.55, 0.5, 0.42)

@onready var _barra: ProgressBar = $Presion/Contenido/Barra
@onready var _valor: Label = $Presion/Contenido/Valor
@onready var _ruta_barra: ProgressBar = $Ruta/Contenido/Barra
@onready var _tramo_patio: Label = $Ruta/Contenido/Tramos/Patio
@onready var _tramo_urbana: Label = $Ruta/Contenido/Tramos/ZonaUrbana
@onready var _tramo_seis: Label = $Ruta/Contenido/Tramos/ElSeis
@onready var _resultado: Control = $Resultado
@onready var _titulo_resultado: Label = $Resultado/Panel/Contenido/Titulo
@onready var _cuerpo_resultado: Label = $Resultado/Panel/Contenido/Cuerpo
@onready var _reintentar: Button = $Resultado/Panel/Contenido/Botones/Reintentar
@onready var _volver: Button = $Resultado/Panel/Contenido/Botones/Volver
@onready var _pausa: Button = $Pausa
@onready var _objetivo: Label = $Objetivo/Texto


func _ready() -> void:
	_estilizar()
	_reintentar.pressed.connect(func() -> void: reintentar_solicitado.emit())
	_volver.pressed.connect(func() -> void: volver_solicitado.emit())
	_pausa.pressed.connect(func() -> void: pausa_solicitada.emit())
	_resultado.visible = false
	_barra.max_value = 100.0
	_ruta_barra.max_value = 100.0
	set_ruta(0.0)


func _estilizar() -> void:
	var panel := StyleBoxFlat.new()
	panel.bg_color = COL_FONDO
	panel.border_color = COL_BORDE
	panel.set_border_width_all(2)
	panel.set_corner_radius_all(0)
	panel.anti_aliasing = false
	panel.content_margin_left = 8.0
	panel.content_margin_right = 8.0
	panel.content_margin_top = 5.0
	panel.content_margin_bottom = 5.0
	for nodo: Node in [$Presion, $Ruta, $Objetivo, $Resultado/Panel]:
		var contenedor := nodo as PanelContainer
		if contenedor != null:
			contenedor.add_theme_stylebox_override("panel", panel)

	var fondo := StyleBoxFlat.new()
	fondo.bg_color = Color("#2A1B12")
	fondo.set_corner_radius_all(0)
	var lleno := StyleBoxFlat.new()
	lleno.bg_color = COL_BORDE
	lleno.set_corner_radius_all(0)
	for barra: ProgressBar in [_barra, _ruta_barra]:
		barra.add_theme_stylebox_override("background", fondo)
		barra.add_theme_stylebox_override("fill", lleno)

	for etiqueta: Label in [
		$Presion/Contenido/Titulo, _valor, $Ruta/Contenido/Titulo,
		_tramo_patio, _tramo_urbana, _tramo_seis, _objetivo, _titulo_resultado, _cuerpo_resultado,
	]:
		etiqueta.add_theme_color_override("font_color", COL_TEXTO)
	$Presion/Contenido/Titulo.add_theme_color_override("font_color", COL_BORDE)
	$Ruta/Contenido/Titulo.add_theme_color_override("font_color", COL_BORDE)
	_valor.add_theme_color_override("font_color", COL_BORDE)
	_titulo_resultado.add_theme_color_override("font_color", COL_BORDE)
	_estilizar_botones()


func _estilizar_botones() -> void:
	var normal := StyleBoxFlat.new()
	normal.bg_color = Color("#2A1B12")
	normal.border_color = COL_BORDE
	normal.set_border_width_all(2)
	normal.set_corner_radius_all(0)
	var hover := normal.duplicate() as StyleBoxFlat
	hover.bg_color = Color("#3B2A1B")
	var pressed := normal.duplicate() as StyleBoxFlat
	pressed.bg_color = COL_BORDE
	for boton: Button in [_reintentar, _volver, _pausa]:
		boton.add_theme_stylebox_override("normal", normal)
		boton.add_theme_stylebox_override("hover", hover)
		boton.add_theme_stylebox_override("pressed", pressed)
		boton.add_theme_color_override("font_color", COL_TEXTO)
		boton.add_theme_color_override("font_hover_color", COL_BORDE)
		boton.add_theme_color_override("font_pressed_color", COL_FONDO)


## Explicación viva de cómo se gana el nivel (paso a paso).
func set_objetivo(texto: String) -> void:
	_objetivo.text = texto


func set_presion(valor: float) -> void:
	_barra.value = clampf(valor, 0.0, 100.0)
	_valor.text = "%d / 100" % roundi(valor)
	_barra.modulate = COL_ALERTA if valor >= 80.0 else Color.WHITE


## Tramo del recorrido del guion: Patio (0-34 %), Zona Urbana (34-74 %) y
## El Seis (74-100 %). El tramo activo se resalta en dorado.
func set_ruta(progreso: float) -> void:
	var p := clampf(progreso, 0.0, 100.0)
	_ruta_barra.value = p
	_tramo_patio.add_theme_color_override("font_color",
		COL_BORDE if p < 34.0 else COL_APAGADO)
	_tramo_urbana.add_theme_color_override("font_color",
		COL_BORDE if p >= 34.0 and p < 74.0 else COL_APAGADO)
	_tramo_seis.add_theme_color_override("font_color",
		COL_BORDE if p >= 74.0 else COL_APAGADO)


func mostrar_resultado(titulo: String, cuerpo: String, exito: bool) -> void:
	_titulo_resultado.text = titulo
	_cuerpo_resultado.text = cuerpo
	_titulo_resultado.add_theme_color_override("font_color", COL_BORDE if exito else COL_ALERTA)
	_resultado.visible = true
