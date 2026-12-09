class_name NacozariLevel
extends EventBase
## Nivel 4 — La locomotora en llamas (Nacozari, Sonora · 7 de noviembre de 1907).
##
## Nivel cenital: el tren avanza solo por una `Path2D`; el jugador acciona la
## palanca (`SwitchTrack`), rompe los barriles de la vía alterna y vigila la
## presión de la caldera (`BoilerTemp`). No hay temporizador: el reloj es la
## presión. Si el tren cruza «El Seis» con presión < 100, se gana.
##
## El arte viene de `arte/accest_n4` (pack Pixel Train de Kooky, CC-BY) y de
## `arte/` del proyecto; no se genera ningún sprite por código.

const SCENE_PATH: String = "res://escenas/niveles/nivel_04_nacozari/nivel_04_nacozari_n4.tscn"
const OVERWORLD_PATH: String = "res://escenas/mapa_general/mapa_general.tscn"
const SPAWN_REGRESO: String = "AparicionDesdeNivel4"

@export_group("Presión de caldera")
@export var presion_inicial: float = 15.0
@export var presion_por_segundo: float = 1.1
@export var alivio_por_valvula: float = 22.0

@export_group("Rutas del tren")
@export var puntos_principal: PackedVector2Array = PackedVector2Array([
	Vector2(400, 200), Vector2(700, 200),
])
@export var puntos_desvio: PackedVector2Array = PackedVector2Array([
	Vector2(400, 280), Vector2(700, 280),
])
@export var limites_mapa: Rect2 = Rect2(0, 0, 800, 600)

@onready var _tren: TrenNacozari = $Tren
@onready var _via_principal: Path2D = $ViaPrincipal
@onready var _via_desvio: Path2D = $ViaDesvio
@onready var _palanca: PalancaDesvio = $PalancaDesvio
@onready var _salida: Area2D = $SalidaElSeis
@onready var _hud_nacozari: HUDNacozari = $HUDNacozari
@onready var _menu_pausa: PauseMenu = $MenuPausa
@onready var _capa_suelo: TileMapLayer = $Mapa/CapaSuelo
@onready var _flecha: Sprite2D = $FlechaObjetivo

## `BoilerTemp` del plan: 0..100. A 100 la caldera explota.
var boiler_temp: float = 0.0
var iniciado: bool = false
var desvio_accionado: bool = false

var _jugador: Node2D
var _obstaculos: Array[ObstaculoVia] = []
var _valvulas: Array[ValvulaPresion] = []
var _objetivo_nodo: Node2D
var _tiempo_flecha: float = 0.0


func _ready() -> void:
	super._ready()
	_via_principal.curve = _crear_curva(puntos_principal)
	_via_desvio.curve = _crear_curva(puntos_desvio)
	_tren.ruta_inicial = _via_principal
	_tren.current_path = _via_principal
	_tren.reiniciar()
	boiler_temp = presion_inicial
	_jugador = get_tree().get_first_node_in_group("player") as Node2D
	if _jugador != null:
		_jugador.set("can_move", false)
	_configurar_camara()
	_recoger_interactuables()
	_conectar()
	_hud_nacozari.set_presion(boiler_temp)
	_hud_nacozari.set_ruta(0.0)
	_objetivo_nodo = _palanca
	_hud_nacozari.set_objetivo(
		"PASO 1 · Toca la campana de la palanca y pulsa E para desviar el tren.")
	iniciar_recorrido()


func _process(delta: float) -> void:
	super._process(delta)
	if not iniciado or not is_active or get_tree().paused:
		return
	boiler_temp = minf(100.0, boiler_temp + presion_por_segundo * delta)
	_hud_nacozari.set_presion(boiler_temp)
	_hud_nacozari.set_ruta(_tren.progreso * 100.0)
	_tiempo_flecha += delta
	_actualizar_flecha()
	if boiler_temp >= 100.0:
		_explotar_caldera()
		return
	_comprobar_obstaculos()
	if _tren.progreso >= 0.999:
		comprobar_salida()


func _crear_curva(puntos: PackedVector2Array) -> Curve2D:
	var curva := Curve2D.new()
	for punto: Vector2 in puntos:
		curva.add_point(punto)
	return curva


func _configurar_camara() -> void:
	if _jugador == null:
		return
	var cam := _jugador.get_node_or_null("Camera2D") as Camera2D
	if cam == null:
		return
	cam.zoom = Vector2(2, 2)
	cam.limit_left = int(limites_mapa.position.x)
	cam.limit_top = int(limites_mapa.position.y)
	cam.limit_right = int(limites_mapa.end.x)
	cam.limit_bottom = int(limites_mapa.end.y)
	cam.position_smoothing_enabled = false


func _recoger_interactuables() -> void:
	_obstaculos.clear()
	_valvulas.clear()
	for hijo: Node in $Obstaculos.get_children():
		if hijo is ObstaculoVia:
			var obstaculo := hijo as ObstaculoVia
			_obstaculos.append(obstaculo)
			obstaculo.destruido.connect(_on_obstaculo_destruido)
	for hijo: Node in $Valvulas.get_children():
		if hijo is ValvulaPresion:
			var valvula := hijo as ValvulaPresion
			_valvulas.append(valvula)
			valvula.abierta.connect(_on_valvula_abierta.bind(valvula))


func _conectar() -> void:
	_hud_nacozari.reintentar_solicitado.connect(_reintentar)
	_hud_nacozari.volver_solicitado.connect(_volver_al_mapa)
	_hud_nacozari.pausa_solicitada.connect(_on_pausa)
	_palanca.accionada.connect(_on_palanca_accionada)
	_salida.area_entered.connect(_on_salida_area_entered)
	_tren.cruzo_la_salida.connect(comprobar_salida)


## Arranca el recorrido: el tren se mueve y la caldera empieza a subir.
func iniciar_recorrido() -> void:
	if iniciado or not is_active:
		return
	iniciado = true
	if _jugador != null:
		_jugador.set("can_move", true)
	_tren.arrancar()
	AudioManager.play_sfx("silbato_tren", -8.0)


func _on_pausa() -> void:
	_menu_pausa.toggle()


## SwitchTrack: cambia `Train.CurrentPath` a la vía de desvío.
func _on_palanca_accionada() -> void:
	if not iniciado or desvio_accionado:
		return
	desvio_accionado = true
	_tren.desviar(_via_desvio)
	AudioManager.play_sfx("ui_confirmar", -3.0)
	_objetivo_nodo = _siguiente_obstaculo()
	_hud_nacozari.set_objetivo(
		"PASO 2 · Rompe los barriles de la vía alterna con E (quedan %d)."
		% _obstaculos_desvio())


func _on_valvula_abierta(valvula: ValvulaPresion) -> void:
	if not is_active:
		return
	boiler_temp = maxf(0.0, boiler_temp - alivio_por_valvula)
	_hud_nacozari.set_presion(boiler_temp)


func _on_salida_area_entered(area: Area2D) -> void:
	if area != null and area.is_in_group("tren_nacozari"):
		comprobar_salida()


func _comprobar_obstaculos() -> void:
	var ruta_tren: String = "desvio" if _tren.current_path == _via_desvio else "principal"
	var x_tren: float = _tren.global_position.x
	for obstaculo: ObstaculoVia in _obstaculos:
		if obstaculo == null or not is_instance_valid(obstaculo):
			continue
		if obstaculo.bloquea(ruta_tren, x_tren):
			_on_choque(obstaculo)
			return


func _on_choque(obstaculo: ObstaculoVia) -> void:
	if not is_active:
		return
	_tren.detener()
	lose()


## Exit_Trigger: el tren cruzó «El Seis» con la caldera por debajo de 100.
func comprobar_salida() -> void:
	if not is_active:
		return
	if boiler_temp < 100.0:
		win()
	else:
		lose()


func _explotar_caldera() -> void:
	_tren.explotar()
	lose()


func _on_win() -> void:
	_tren.detener()
	if _flecha != null:
		_flecha.visible = false
	GameManager.set_flag("is_nacozari_saved", true)
	_hud_nacozari.mostrar_resultado(
		"¡NACOZARI ESTÁ A SALVO!",
		"El tren cruzó el límite del pueblo.\nJosé Romero pudo saltar antes de la explosión.",
		true)


func _on_lose() -> void:
	_tren.detener()
	if _flecha != null:
		_flecha.visible = false
	var en_zona_urbana: bool = _tren.progreso >= 0.34 and _tren.progreso < 0.74
	if en_zona_urbana:
		_hud_nacozari.mostrar_resultado(
			"¡LA CALDERA REVENTÓ!",
			"La presión llegó al límite dentro de la zona urbana.\nVuelve a intentarlo.",
			false)
	else:
		_hud_nacozari.mostrar_resultado(
			"¡NO SE ALCANZÓ EL SEIS!",
			"El tren salió del caserío, pero la presión no se estabilizó antes de El Seis.",
			false)


func _reintentar() -> void:
	SceneTransition.change_scene(SCENE_PATH)


func _volver_al_mapa() -> void:
	SceneTransition.change_scene(OVERWORLD_PATH, SPAWN_REGRESO)


func _obstaculos_desvio() -> int:
	var restantes: int = 0
	for obstaculo: ObstaculoVia in _obstaculos:
		if is_instance_valid(obstaculo) and obstaculo.ruta == "desvio" and not obstaculo.esta_destruido():
			restantes += 1
	return restantes


func _siguiente_obstaculo() -> Node2D:
	for obstaculo: ObstaculoVia in _obstaculos:
		if is_instance_valid(obstaculo) and obstaculo.ruta == "desvio" and not obstaculo.esta_destruido():
			return obstaculo
	return _salida


## Flecha guía que señala el siguiente objetivo (palanca → barriles → salida).
func _actualizar_flecha() -> void:
	if _flecha == null:
		return
	if _objetivo_nodo == null or not is_instance_valid(_objetivo_nodo) or not is_active:
		_flecha.visible = false
		return
	_flecha.visible = true
	_flecha.global_position = (
		_objetivo_nodo.global_position + Vector2(0, -46.0 + sin(_tiempo_flecha * 4.0) * 4.0)
	)


func _on_obstaculo_destruido() -> void:
	var restantes: int = _obstaculos_desvio()
	_objetivo_nodo = _siguiente_obstaculo()
	if restantes == 0:
		_hud_nacozari.set_objetivo(
			"PASO 3 · Vía libre. El tren va a El Seis; si la caldera sube, abre un farol con E.")
	else:
		_hud_nacozari.set_objetivo(
			"PASO 2 · Rompe los barriles de la vía alterna con E (quedan %d)." % restantes)
