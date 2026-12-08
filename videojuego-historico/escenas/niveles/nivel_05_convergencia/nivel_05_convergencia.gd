class_name NivelConvergencia
extends EventBase
## Nivel 5 — La Convergencia Temporal (plan maestro, sección 6.5).
##
## El mapa lo genera `herramientas/construir_mapas_niveles.gd` (no editar la
## escena a mano); el contenido se arma aquí en runtime sobre `PuntosClave`.
##
## Supervivencia: cada cierto tiempo aparece un fuego en uno de los cuatro
## cuadrantes. Cada fuego daña primero la barricada de su cuadrante y, si ya
## no aguanta, la salud de la plaza. Con el tiempo se propaga.
##   - Cubeta: apaga un fuego (3 cargas; se llena en la fuente).
##   - Pala: contiene un fuego (no se propaga y hace la mitad de daño).
##   - Martillo: repara una barricada.
##   - Estación de respaldo: presta la herramienta que falte (unicidad).
## Aliados: sólo los héroes salvados, cada uno con su bonificación.
## Victoria: resolver las 3 reliquias (debates de repaso) y llevarlas a la
## fuente-portal → gran cierre → `juego_terminado` → créditos.
## Derrota: la salud de la plaza llega a 0 → repaso y reintento (las
## reliquias ya ganadas se quedan en el maletín).

enum Cuadrante { DOLORES, CONGRESO, GRANADITAS, NACOZARI }

const BANDERA_VICTORIA := "juego_terminado"
const ESCENA_NIVEL := "res://escenas/niveles/nivel_05_convergencia/nivel_05_convergencia.tscn"
const CREDITOS := "res://escenas/interfaz/menus/creditos.tscn"
const MAPA_GENERAL := "res://escenas/mapa_general/mapa_general.tscn"
const APARICION_REGRESO := "AparicionDesdeNivel5"
const RUTA_DIALOGOS := "res://datos/dialogos/nivel5/"
const RUTA_DEBATES := "res://datos/debates/"
const RUTA_OBJETOS := "res://datos/objetos/nivel5/"

const SALUD_INICIAL := 100.0
## Daño por segundo de cada fuego activo (la mitad si está contenido).
const DANO_FUEGO_SEG := 1.0
const FACTOR_CONTENIDO := 0.5
const INTERVALO_FUEGO := 9.0
const PROPAGACION_SEG := 12.0
const MAX_FUEGOS := 10
const CARGAS_CUBETA := 3
const RESISTENCIA_INICIAL := 30.0
const REPARACION_MARTILLO := 50.0
## Bonificaciones de los aliados (tabla de la sección 6.5).
const FACTOR_PROPAGACION_HIDALGO := 0.75
const REPARACION_JUAREZ := 10.0
const INTERVALO_JUAREZ := 15.0
const RETRASO_JESUS_GARCIA := 2.0
const REINTENTO_SEG := 4.0
const MENSAJE_SEG := 3.0
const SEMILLA := 1810

## Punto de referencia de cada cuadrante (el lugar de su aliado).
const CENTROS: Array[String] = [
	"AliadoHidalgo", "AliadoJuarez", "AliadoPipila", "AliadoJesusGarcia"
]
## Lugares donde puede arder un fuego, relativos al centro de su cuadrante.
const FOCOS: Array[Vector2] = [
	Vector2(-176, 0), Vector2(120, 40), Vector2(0, 104), Vector2(-120, -96), Vector2(120, -96)
]
const DESPLAZAMIENTO_BARRICADA := Vector2(0, -56)
const DESPLAZAMIENTO_FUENTE := Vector2(-96, 0)
const DESPLAZAMIENTO_ALIADO := Vector2(40, 0)

const ALIADOS: Array[Dictionary] = [
	{
		"nombre": "Hidalgo",
		"arte": "res://arte/personajes/npc/hidalgo.png",
		"etiqueta": "Miguel Hidalgo",
		"bandera": "is_hidalgo_saved",
		"cuadrante": Cuadrante.DOLORES,
		"dialogo": "aliado_hidalgo",
		"bonificacion": Aliado.Bonificacion.PROPAGACION_LENTA,
	},
	{
		"nombre": "Juarez",
		"arte": "personajes/juarez",
		"etiqueta": "Benito Juárez",
		"bandera": "is_juarez_constitution_done",
		"cuadrante": Cuadrante.CONGRESO,
		"dialogo": "aliado_juarez",
		"bonificacion": Aliado.Bonificacion.BARRICADAS_SOLAS,
	},
	{
		"nombre": "Pipila",
		"arte": "personajes/pipila",
		"etiqueta": "El Pípila",
		"bandera": "is_pipila_saved",
		"cuadrante": Cuadrante.GRANADITAS,
		"dialogo": "aliado_pipila",
		"bonificacion": Aliado.Bonificacion.ESCUDO_LOSA,
	},
	{
		"nombre": "JesusGarcia",
		"arte": "personajes/jesus_garcia",
		"etiqueta": "Jesús García",
		"bandera": "is_nacozari_saved",
		"cuadrante": Cuadrante.NACOZARI,
		"dialogo": "aliado_jesus_garcia",
		"bonificacion": Aliado.Bonificacion.FUEGOS_ESPACIADOS,
	},
]

const RELIQUIAS: Array[Dictionary] = [
	{
		"id": &"reliquia_independencia",
		"arte": "objetos/reliquia_campana",
		"punto": "Reliquia1",
		"debate": "nivel5_reliquia_independencia",
		"etiqueta": "Reliquia de la Independencia",
	},
	{
		"id": &"reliquia_reforma",
		"arte": "objetos/reliquia_libro",
		"punto": "Reliquia2",
		"debate": "nivel5_reliquia_reforma",
		"etiqueta": "Reliquia de la Reforma",
	},
	{
		"id": &"reliquia_anomalias",
		"arte": "objetos/reliquia_reloj_arena",
		"punto": "Reliquia3",
		"debate": "nivel5_reliquia_anomalias",
		"etiqueta": "Reliquia de las anomalías",
	},
]

var salud: float = SALUD_INICIAL
var cargas_cubeta: int = 0
var fuegos: Array[FuegoConvergencia] = []
var barricadas: Array[BarricadaConvergencia] = []
var aliados: Array[Aliado] = []
var reliquias_obtenidas: Array[StringName] = []
var estacion: EstacionRespaldo = null
var victoria: bool = false

var _contenido: Node2D = null
var _debates: Dictionary = {}
var _reliquia_activa: StringName = &""
var _ultima_opcion: int = -1
var _pendiente: bool = false
var _stage: String = ""
var _escudo_disponible: bool = false
var _t_fuego: float = 0.0
var _t_juarez: float = 0.0
var _rng := RandomNumberGenerator.new()
var _indicador: Label = null
var _reintento: Timer = null
var _dialogos: Dictionary = {}


func _ready() -> void:
	use_timer = false
	super._ready()
	clamp_camera_to_map()
	_rng.seed = SEMILLA
	_construir_contenido()
	DialogueManager.choice_selected.connect(_on_choice_selected)
	if Inventory.has_item(&"cubeta_agua"):
		cargas_cubeta = CARGAS_CUBETA
	_actualizar_indicador()
	_iniciar_dialogo("intro")


func _process(delta: float) -> void:
	super._process(delta)
	simular(delta)


## Posición de un lugar clave del mapa (p. ej. "Portal").
func punto_clave(nombre: String) -> Vector2:
	var marcador := get_node_or_null("PuntosClave/" + nombre) as Node2D
	return marcador.global_position if marcador != null else Vector2.ZERO


# ------------------------------------------------------------- bonificaciones


func tiene_aliado(bonificacion: Aliado.Bonificacion) -> bool:
	for aliado: Aliado in aliados:
		if aliado.bonificacion == bonificacion:
			return true
	return false


## Segundos entre la aparición de dos fuegos (Jesús García los espacia).
func intervalo_fuego() -> float:
	var intervalo := INTERVALO_FUEGO
	if tiene_aliado(Aliado.Bonificacion.FUEGOS_ESPACIADOS):
		intervalo += RETRASO_JESUS_GARCIA
	return intervalo


## Segundos que tarda un fuego en propagarse (Hidalgo: −25 % de propagación).
func tiempo_propagacion(cuadrante: int) -> float:
	if cuadrante == Cuadrante.DOLORES and tiene_aliado(Aliado.Bonificacion.PROPAGACION_LENTA):
		return PROPAGACION_SEG / FACTOR_PROPAGACION_HIDALGO
	return PROPAGACION_SEG


# ----------------------------------------------------------------- simulación


## Avanza el bucle de supervivencia (lo llama _process; las pruebas también).
## Se detiene mientras hay un diálogo abierto, para que leer no cueste salud.
func simular(delta: float) -> void:
	if not is_active or victoria or DialogueManager.state != DialogueManager.State.IDLE:
		return
	_t_fuego += delta
	if _t_fuego >= intervalo_fuego():
		_t_fuego = 0.0
		aparecer_fuego(_rng.randi_range(0, CENTROS.size() - 1))
	for fuego: FuegoConvergencia in fuegos.duplicate():
		if not is_instance_valid(fuego):
			continue
		_quemar(fuego, delta)
	if tiene_aliado(Aliado.Bonificacion.BARRICADAS_SOLAS):
		_t_juarez += delta
		if _t_juarez >= INTERVALO_JUAREZ:
			_t_juarez = 0.0
			for barricada: BarricadaConvergencia in barricadas:
				barricada.reparar(REPARACION_JUAREZ)
	_actualizar_indicador()
	if salud <= 0.0:
		salud = 0.0
		_actualizar_indicador()
		lose()


func _quemar(fuego: FuegoConvergencia, delta: float) -> void:
	fuego.edad += delta
	if not fuego.contenido and fuego.edad >= tiempo_propagacion(fuego.cuadrante):
		fuego.edad = 0.0
		aparecer_fuego(fuego.cuadrante)
	if fuego.inofensivo:
		return
	var dano := DANO_FUEGO_SEG * delta * (FACTOR_CONTENIDO if fuego.contenido else 1.0)
	salud -= barricadas[fuego.cuadrante].desgastar(dano)


## Enciende un fuego en un foco libre del cuadrante; null si no cabe.
func aparecer_fuego(cuadrante: int) -> FuegoConvergencia:
	if fuegos.size() >= MAX_FUEGOS:
		return null
	var centro := punto_clave(CENTROS[cuadrante])
	for desplazamiento: Vector2 in _focos_en_orden():
		var posicion := centro + desplazamiento
		if _foco_ocupado(posicion):
			continue
		var fuego := FuegoConvergencia.new()
		ObjetivoMundo.preparar(
			fuego,
			"Fuego%d_%d" % [cuadrante, fuegos.size()],
			"Fuego",
			"Apagar",
			FuegoConvergencia.COLOR_ARDE,
			FuegoConvergencia.ARTE_ARDE,
		)
		fuego.position = posicion
		fuego.cuadrante = cuadrante
		fuego.activated.connect(_on_fuego.bind(fuego))
		_contenido.add_child(fuego)
		if _escudo_disponible:
			_escudo_disponible = false
			fuego.proteger()
		fuegos.append(fuego)
		return fuego
	return null


func _focos_en_orden() -> Array[Vector2]:
	var orden: Array[Vector2] = []
	var inicio := _rng.randi_range(0, FOCOS.size() - 1)
	for i: int in FOCOS.size():
		orden.append(FOCOS[(inicio + i) % FOCOS.size()])
	return orden


func _foco_ocupado(posicion: Vector2) -> bool:
	for fuego: FuegoConvergencia in fuegos:
		if fuego.position.distance_to(posicion) < 1.0:
			return true
	return false


# ------------------------------------------------------------------ acciones


func _on_fuego(fuego: FuegoConvergencia) -> void:
	var seleccionado := Inventory.get_selected()
	var elegido: StringName = seleccionado.id if seleccionado != null else &""
	if elegido == &"pala" or (elegido != &"cubeta_agua" and not _puede_apagar()):
		if not Inventory.has_item(&"pala"):
			_avisar("Necesitas la cubeta o la pala: la estación de respaldo te presta lo que falte")
			return
		if fuego.contenido:
			_avisar("Ya está contenido: apágalo con la cubeta")
			return
		fuego.contener()
		AudioManager.play_sfx("objeto_usar", -4.0)
		_avisar("Echas tierra: el fuego ya no se propaga")
		return
	if not Inventory.has_item(&"cubeta_agua"):
		_avisar("Necesitas la cubeta: la estación de respaldo te la presta")
		return
	if cargas_cubeta <= 0:
		_avisar("La cubeta está vacía: llénala en la fuente")
		return
	cargas_cubeta -= 1
	apagar(fuego)
	_avisar("Apagas el fuego (agua: %d)" % cargas_cubeta)


func _puede_apagar() -> bool:
	return Inventory.has_item(&"cubeta_agua") and cargas_cubeta > 0


func apagar(fuego: FuegoConvergencia) -> void:
	AudioManager.play_sfx("agua", -2.0)
	AudioManager.play_sfx("fuego_apagar", -4.0)
	fuegos.erase(fuego)
	fuego.queue_free()
	if fuegos.is_empty():
		AudioManager.stop_loop("ambiente_nivel")
	_actualizar_indicador()


func _on_fuente() -> void:
	if not Inventory.has_item(&"cubeta_agua"):
		_avisar("Sin cubeta no puedes cargar agua")
		return
	cargas_cubeta = CARGAS_CUBETA
	AudioManager.play_sfx("agua", -5.0)
	_avisar("Llenas la cubeta")
	_actualizar_indicador()


func _on_barricada(barricada: BarricadaConvergencia) -> void:
	if not Inventory.has_item(&"martillo"):
		_avisar("Necesitas el martillo para reparar la barricada")
		return
	barricada.reparar(REPARACION_MARTILLO)
	AudioManager.play_sfx("golpe", -4.0)
	_avisar("Reparas la barricada")


func _on_estacion_entregada(item: Item) -> void:
	if item.id == &"cubeta_agua":
		cargas_cubeta = CARGAS_CUBETA
	_avisar("La estación te presta: %s" % item.display_name)
	_actualizar_indicador()


func _on_estacion_sin_faltantes() -> void:
	_avisar("Ya tienes todas las herramientas del nivel")


# ------------------------------------------------------------------ reliquias


func _on_reliquia(id: StringName) -> void:
	if id in reliquias_obtenidas:
		return
	_reliquia_activa = id
	_stage = "reliquia"
	_iniciar_ronda()


func _iniciar_ronda() -> void:
	if DialogueManager.state != DialogueManager.State.IDLE:
		_pendiente = true
		return
	_ultima_opcion = -1
	DialogueManager.start((_debates[_reliquia_activa] as DebateEnCurso).dialogo_ronda())


func _on_choice_selected(index: int) -> void:
	if _stage == "reliquia":
		_ultima_opcion = index


## Aplica la respuesta elegida al terminar la reacción de la reliquia.
func _resolver_ronda() -> void:
	if _ultima_opcion < 0:
		_stage = ""
		return
	match (_debates[_reliquia_activa] as DebateEnCurso).responder(_ultima_opcion):
		DebateEnCurso.Resultado.GANADO:
			_stage = ""
			obtener_reliquia(_reliquia_activa)
		DebateEnCurso.Resultado.RETROCESO:
			_avisar("Respuesta equivocada en una ronda clave: retrocedes una")
			_iniciar_ronda()
		DebateEnCurso.Resultado.REINICIO:
			_avisar("Dos errores seguidos: la reliquia vuelve a empezar")
			_stage = ""
		_:
			_iniciar_ronda()


## Da la reliquia al jugador (al ganar su repaso; también lo usan las pruebas).
func obtener_reliquia(id: StringName) -> void:
	if id in reliquias_obtenidas:
		return
	AudioManager.play_sfx("moneda", -3.0)
	var ruta := RUTA_OBJETOS + String(id) + ".tres"
	if not Inventory.has_item(id) and ResourceLoader.exists(ruta):
		Inventory.add_item(load(ruta) as Item)
	reliquias_obtenidas.append(id)
	var nodo := _contenido.get_node_or_null(_nombre_reliquia(id))
	if nodo != null:
		nodo.queue_free()
	_avisar("Obtienes una reliquia (%d de %d)" % [reliquias_obtenidas.size(), RELIQUIAS.size()])
	_actualizar_indicador()


func _on_portal() -> void:
	if victoria:
		return
	if reliquias_obtenidas.size() < RELIQUIAS.size():
		_iniciar_dialogo("portal_incompleto")
		return
	AudioManager.play_sfx("portal_activar", -2.0)
	victoria = true
	for datos: Dictionary in RELIQUIAS:
		Inventory.remove_item(datos["id"])
	for fuego: FuegoConvergencia in fuegos:
		fuego.queue_free()
	fuegos.clear()
	AudioManager.stop_loop("ambiente_nivel")
	var aura := find_child("AuraDelPortal", true, false) as ZonaAnomalia
	if aura != null:
		aura.cerrar_grieta()
	_stage = "cierre"
	if not _iniciar_dialogo("gran_cierre"):
		_stage = ""
		win()


func _on_dialogue_finished() -> void:
	super._on_dialogue_finished()
	if _pendiente:
		_pendiente = false
		if _stage == "reliquia":
			_iniciar_ronda()
		return
	match _stage:
		"reliquia":
			_resolver_ronda()
		"cierre":
			_stage = ""
			win()


# ---------------------------------------------------------- victoria y derrota


func _on_win() -> void:
	GameManager.set_flag(BANDERA_VICTORIA, true)
	SceneTransition.change_scene(CREDITOS, "")


func _on_lose() -> void:
	_avisar("Los fuegos consumieron la plaza")
	_iniciar_dialogo("derrota")
	_reintento.start()


func _reintentar() -> void:
	SceneTransition.change_scene(ESCENA_NIVEL, "")


# -------------------------------------------------------------- construcción


func _construir_contenido() -> void:
	_contenido = Node2D.new()
	_contenido.name = "ContenidoConvergencia"
	var capa := get_node_or_null("CapaObjetos")
	(capa if capa != null else self).add_child(_contenido)
	_reintento = Timer.new()
	_reintento.name = "Reintento"
	_reintento.one_shot = true
	_reintento.wait_time = REINTENTO_SEG
	_reintento.timeout.connect(_reintentar)
	add_child(_reintento)
	_crear_barricadas()
	_crear_aliados()
	_crear_reliquias()
	_crear_puntos_fijos()
	_crear_indicador()


func _crear_barricadas() -> void:
	for cuadrante: int in CENTROS.size():
		var barricada := BarricadaConvergencia.new()
		ObjetivoMundo.preparar(
			barricada,
			"Barricada%d" % cuadrante,
			"Barricada",
			"Reparar",
			Color("#6b4a2f"),
			"objetos/barricada_tablas",
		)
		barricada.position = punto_clave(CENTROS[cuadrante]) + DESPLAZAMIENTO_BARRICADA
		barricada.cuadrante = cuadrante
		barricada.activated.connect(_on_barricada.bind(barricada))
		_contenido.add_child(barricada)
		barricada.reparar(RESISTENCIA_INICIAL)
		barricadas.append(barricada)


func _crear_aliados() -> void:
	for datos: Dictionary in ALIADOS:
		if not Aliado.disponible(datos["bandera"]):
			continue
		var aliado := Aliado.new()
		ObjetivoMundo.preparar(
			aliado,
			"Aliado" + String(datos["nombre"]),
			datos["etiqueta"],
			"Hablar",
			Color("#d8b26a"),
			String(datos.get("arte", "")),
		)
		aliado.position = punto_clave(CENTROS[datos["cuadrante"]]) + DESPLAZAMIENTO_ALIADO
		aliado.bandera = datos["bandera"]
		aliado.bonificacion = datos["bonificacion"]
		aliado.dialogo = _dialogo(datos["dialogo"])
		_contenido.add_child(aliado)
		aliados.append(aliado)
	_escudo_disponible = tiene_aliado(Aliado.Bonificacion.ESCUDO_LOSA)


func _crear_reliquias() -> void:
	for datos: Dictionary in RELIQUIAS:
		var id: StringName = datos["id"]
		var ruta := RUTA_DEBATES + String(datos["debate"]) + ".tres"
		if ResourceLoader.exists(ruta):
			_debates[id] = DebateEnCurso.new(load(ruta) as DebateHistorico)
		# Un reintento conserva las reliquias que ya están en el maletín.
		if Inventory.has_item(id):
			reliquias_obtenidas.append(id)
			continue
		var reliquia := InteractTarget.new()
		ObjetivoMundo.preparar(
			reliquia,
			_nombre_reliquia(id),
			datos["etiqueta"],
			"Examinar",
			Color("#9fd6e8"),
			String(datos.get("arte", "")),
		)
		reliquia.position = punto_clave(datos["punto"])
		reliquia.activated.connect(_on_reliquia.bind(id))
		_contenido.add_child(reliquia)


func _crear_puntos_fijos() -> void:
	var portal := InteractTarget.new()
	ObjetivoMundo.preparar(
		portal, "Portal", "Fuente-portal", "Reliquias", Color("#7fb0ff"), "objetos/portal"
	)
	portal.position = punto_clave("Portal")
	portal.activated.connect(_on_portal)
	_contenido.add_child(portal)
	var fuente := InteractTarget.new()
	ObjetivoMundo.preparar(
		fuente, "FuenteAgua", "Fuente", "Llenar cubeta", Color("#4f86c6"), "objetos/fuente"
	)
	fuente.position = punto_clave("Portal") + DESPLAZAMIENTO_FUENTE
	fuente.activated.connect(_on_fuente)
	_contenido.add_child(fuente)
	estacion = EstacionRespaldo.new()
	ObjetivoMundo.preparar(
		estacion,
		"EstacionRespaldo",
		"Estación de respaldo",
		"Pedir",
		Color("#8c8c8c"),
		"objetos/estacion_respaldo",
	)
	estacion.position = punto_clave("EstacionRespaldo")
	estacion.entregada.connect(_on_estacion_entregada)
	estacion.sin_faltantes.connect(_on_estacion_sin_faltantes)
	_contenido.add_child(estacion)


func _crear_indicador() -> void:
	var capa := CanvasLayer.new()
	capa.name = "IndicadorPlaza"
	add_child(capa)
	_indicador = Label.new()
	_indicador.name = "Texto"
	_indicador.position = Vector2(12, 36)
	capa.add_child(_indicador)


func _actualizar_indicador() -> void:
	if _indicador == null:
		return
	_indicador.text = (
		"Plaza: %d  ·  Reliquias: %d/%d  ·  Agua: %d"
		% [ceili(salud), reliquias_obtenidas.size(), RELIQUIAS.size(), cargas_cubeta]
	)


# ----------------------------------------------------------------- utilidades


func _nombre_reliquia(id: StringName) -> String:
	return String(id).to_pascal_case()


func _dialogo(nombre: String) -> Dialogue:
	if _dialogos.has(nombre):
		return _dialogos[nombre]
	var ruta := RUTA_DIALOGOS + nombre + ".tres"
	if not ResourceLoader.exists(ruta):
		push_warning("Nivel 5: falta el diálogo " + ruta)
		return null
	_dialogos[nombre] = load(ruta) as Dialogue
	return _dialogos[nombre]


## Abre un diálogo del nivel; false si no existe.
func _iniciar_dialogo(nombre: String) -> bool:
	var dialogo := _dialogo(nombre)
	if dialogo == null:
		return false
	DialogueManager.start(dialogo)
	return true


func _avisar(texto: String) -> void:
	if _hud != null:
		_hud.show_message(texto, MENSAJE_SEG)
