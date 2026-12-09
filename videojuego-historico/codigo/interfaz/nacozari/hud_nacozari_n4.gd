class_name HUDNacozari
extends CanvasLayer
## HUD del Nivel 4 (persecución a caballo): barra de avance arriba al centro
## con los tramos y las marcas del jinete y del tren, presión de caldera fina
## debajo, objetivo que se muestra 3 s al empezar y pantalla de resultado.

signal reintentar_solicitado
signal volver_solicitado
signal pausa_solicitada

const COL_FONDO := Color("#140D09")
const COL_BORDE := Color("#D4A024")
const COL_TEXTO := Color("#F3E7CF")
const COL_ALERTA := Color("#E0703C")
const COL_APAGADO := Color(0.55, 0.5, 0.42)
const ANCHO_PISTA: float = 720.0
const SEGUNDOS_OBJETIVO: float = 3.0
const PRESION_BAJA: float = 40.0
const PRESION_ALTA: float = 88.0

var _objetivo_tween: Tween = null

@onready var _barra: Panel = $Barra
@onready var _pista: Control = $Barra/Pista
@onready var _fondo: ColorRect = $Barra/Pista/Fondo
@onready var _relleno: ColorRect = $Barra/Pista/Relleno
@onready var _marca_tren: ColorRect = $Barra/Pista/MarcaTren
@onready var _marca_jinete: ColorRect = $Barra/Pista/MarcaJinete
@onready var _tramo_patio: Label = $Barra/Pista/Patio
@onready var _tramo_urbana: Label = $Barra/Pista/ZonaUrbana
@onready var _tramo_seis: Label = $Barra/Pista/ElSeis
@onready var _tramo_desvio: Label = $Barra/Pista/Desviacion
@onready var _presion_texto: Label = $Barra/PresionTexto
@onready var _presion_barra: ProgressBar = $Barra/BarraPresion
@onready var _pausa: Button = $Pausa
@onready var _objetivo: Panel = $Objetivo
@onready var _objetivo_texto: Label = $Objetivo/Texto
@onready var _resultado: Control = $Resultado
@onready var _titulo_resultado: Label = $Resultado/Panel/Contenido/Titulo
@onready var _cuerpo_resultado: Label = $Resultado/Panel/Contenido/Cuerpo
@onready var _reintentar: Button = $Resultado/Panel/Contenido/Botones/Reintentar
@onready var _volver: Button = $Resultado/Panel/Contenido/Botones/Volver


func _ready() -> void:
	_estilizar()
	_reintentar.pressed.connect(func() -> void: reintentar_solicitado.emit())
	_volver.pressed.connect(func() -> void: volver_solicitado.emit())
	_pausa.pressed.connect(func() -> void: pausa_solicitada.emit())
	_resultado.visible = false
	_tramo_desvio.visible = false
	_fondo.color = COL_FONDO
	_relleno.color = COL_BORDE
	_fondo.size = Vector2(ANCHO_PISTA, 14.0)
	_relleno.size = Vector2(0.1, 14.0)
	_presion_barra.max_value = 100.0
	_presion_barra.value = 0.0
	set_ruta(0.0, 0.0)
	set_presion(0.0)


func _estilizar() -> void:
	var panel := StyleBoxFlat.new()
	panel.bg_color = Color(COL_FONDO, 0.92)
	panel.border_color = COL_BORDE
	panel.set_border_width_all(2)
	panel.set_corner_radius_all(0)
	panel.anti_aliasing = false
	for nodo: Panel in [_barra, $Resultado/Panel, _objetivo]:
		nodo.add_theme_stylebox_override("panel", panel)

	var fondo := StyleBoxFlat.new()
	fondo.bg_color = Color("#2A1B12")
	fondo.set_corner_radius_all(0)
	var lleno := StyleBoxFlat.new()
	lleno.bg_color = COL_BORDE
	lleno.set_corner_radius_all(0)
	_presion_barra.add_theme_stylebox_override("background", fondo)
	_presion_barra.add_theme_stylebox_override("fill", lleno)

	for etiqueta: Label in [
		_objetivo_texto,
		$Barra/Fecha,
		_presion_texto,
		_tramo_patio,
		_tramo_urbana,
		_tramo_seis,
		_tramo_desvio,
		_titulo_resultado,
		_cuerpo_resultado
	]:
		etiqueta.add_theme_color_override("font_color", COL_TEXTO)
	$Objetivo/Titulo.add_theme_color_override("font_color", COL_BORDE)
	$Barra/Fecha.add_theme_color_override("font_color", COL_BORDE)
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


## Muestra el objetivo al empezar y lo desvanece a los 3 s.
func set_objetivo(texto: String) -> void:
	_objetivo_texto.text = texto
	_objetivo.modulate = Color.WHITE
	_objetivo.visible = true
	if _objetivo_tween != null and _objetivo_tween.is_valid():
		_objetivo_tween.kill()
	_objetivo_tween = create_tween()
	_objetivo_tween.tween_interval(SEGUNDOS_OBJETIVO)
	_objetivo_tween.tween_property(_objetivo, "modulate:a", 0.0, 0.6)
	_objetivo_tween.tween_callback(func() -> void: _objetivo.visible = false)


func set_presion(valor: float) -> void:
	var v: float = clampf(valor, 0.0, 100.0)
	_presion_barra.value = v
	_presion_texto.text = "PRESIÓN %03d/100" % roundi(v)
	var baja: bool = v <= PRESION_BAJA
	var alta: bool = v >= PRESION_ALTA
	_presion_barra.modulate = COL_ALERTA if (baja or alta) else Color.WHITE
	_presion_texto.add_theme_color_override(
		"font_color", COL_ALERTA if (baja or alta) else COL_TEXTO
	)


## Avance del jinete y del tren, en porcentaje 0..100.
func set_ruta(jinete: float, tren: float) -> void:
	var pj: float = clampf(jinete, 0.0, 100.0)
	var pt: float = clampf(tren, 0.0, 100.0)
	_relleno.size.x = ANCHO_PISTA * pj / 100.0
	_marca_jinete.position.x = clampf(ANCHO_PISTA * pj / 100.0 - 3.0, 0.0, ANCHO_PISTA - 6.0)
	_marca_tren.position.x = clampf(ANCHO_PISTA * pt / 100.0 - 6.0, 0.0, ANCHO_PISTA - 12.0)
	_tramo_patio.add_theme_color_override("font_color", COL_BORDE if pj < 34.0 else COL_APAGADO)
	_tramo_urbana.add_theme_color_override(
		"font_color", COL_BORDE if pj >= 34.0 and pj < 74.0 else COL_APAGADO
	)
	_tramo_seis.add_theme_color_override(
		"font_color", COL_BORDE if pj >= 74.0 and pj < 92.0 else COL_APAGADO
	)
	_tramo_desvio.add_theme_color_override("font_color", COL_BORDE if pj >= 92.0 else COL_APAGADO)


func mostrar_resultado(titulo: String, cuerpo: String, exito: bool) -> void:
	_titulo_resultado.text = titulo
	_cuerpo_resultado.text = cuerpo
	_titulo_resultado.add_theme_color_override("font_color", COL_BORDE if exito else COL_ALERTA)
	_resultado.visible = true
