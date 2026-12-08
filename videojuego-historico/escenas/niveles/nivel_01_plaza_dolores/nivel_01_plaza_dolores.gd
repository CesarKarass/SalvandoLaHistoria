class_name Event1
extends EventBase
## Evento 1: "Rescate en la Plaza de Dolores" (Nivel 1, plan maestro 6.1).
##
## Pancho Villa (1910) y un opositor revolucionario se colaron por una grieta
## del tiempo y retienen a Miguel Hidalgo en la plaza. Tres rutas:
##   Ruta 1 — usar la bolsa de monedas sobre Villa o el opositor;
##   Ruta 2 — juntar 3 pistas (Allende, Aldama, Sacristán) y ganar el debate
##            de 4 rondas (`DebateHistorico`; fallar una ronda clave retrocede,
##            dos fallos seguidos lo reinician);
##   Ruta 3 — cumplir el encargo del Vecino Asustado (gallo + recado a Doña
##            Clara), que da la cubeta de agua, y usarla en la disputa.
## Al resolverse, la `ZonaAnomalia` cierra la grieta (Villa regresa a 1910),
## se lanza `resolution_dialogue` y `win()` activa `is_hidalgo_saved`.

const DUEL_INTERVAL := 1.4          ## segundos entre estocadas
const DUEL_LUNGE_PX := 14.0         ## avance de cada espadachín hacia el centro
const KNOCKBACK_PX := 30.0          ## retroceso al tocar la zona peligrosa
const MAP_LIMITS := Rect2(0, 0, 2752, 1536)  ## 172x96 tiles (herramientas/construir_nivel1.gd)
const CAM_ZOOM := Vector2(2, 2)  ## entero: cada pixel del arte mide igual en pantalla
## Cada fallo grave del debate acelera la disputa (más tensión).
const TENSION_PASO := 0.5
const MENSAJE_SEG := 3.0
const ID_BOLSA := &"bolsa_monedas"
const ID_CUBETA := &"cubeta_agua"
## Banderas de las pistas de la Ruta 2.
const PISTAS: Array[String] = ["pista_fecha", "pista_conspiracion", "pista_domingo"]
const MAPA_GENERAL := "res://escenas/mapa_general/mapa_general.tscn"
const AVISO_REINICIO := (
	"Dos fallos seguidos: Villa ya no te escucha. Habla con él para empezar de nuevo."
)
const AVISO_CAMPANA_ANTES := (
	"El Sacristán cuida la cuerda: «La campana llamará al pueblo"
	+ " cuando el padre esté libre»."
)
const AVISO_CAMPANA_DESPUES := (
	"¡Dong, dong! Según la tradición, la campana llamó al pueblo esta madrugada."
)

@export var debate: DebateHistorico        ## Ruta 2: rondas del debate con Villa
@export var dialogo_sin_pistas: Dialogue   ## Villa antes de juntar las 3 pistas
@export var dialogo_bolsa: Dialogue        ## Ruta 1: reacción a la bolsa de monedas
@export var dialogo_cubeta: Dialogue       ## Ruta 3: reacción a la cubeta de agua
@export var resolution_dialogue: Dialogue  ## desenlace tras cerrar la grieta

## ¿La disputa sigue en pie? La pone en false `interrupt_duel()`.
var duel_active: bool = true
## Debate en curso (Ruta 2); se crea al empezar la primera ronda.
var debate_en_curso: DebateEnCurso = null
## Sube con cada fallo grave del debate; acelera la disputa.
var tension: int = 0

var _duel_elapsed: float = 0.0
var _duel_tw: Tween = null
var _flash_tw: Tween = null
## "" = resolviendo; "debate", "sorpresa" y "resolucion" = etapas.
var _stage: String = ""
var _pending_advance: bool = false
var _sorpresa: Dialogue = null
var _ultima_opcion: int = -1

var _duelist_a: InteractTarget = null
var _duelist_b: InteractTarget = null
var _hazard: Area2D = null
var _destello: Sprite2D = null
var _campana: InteractTarget = null
var _zona: ZonaAnomalia = null
var _base_a_x: float = 0.0
var _base_b_x: float = 0.0

func _ready() -> void:
	super._ready()
	_configurar_camara()
	_duelist_a = get_node_or_null("CapaEdificios/Duelo/DuelistaA") as InteractTarget
	_duelist_b = get_node_or_null("CapaEdificios/Duelo/DuelistaB") as InteractTarget
	_hazard = get_node_or_null("ZonaPeligroDuelo") as Area2D
	_destello = get_node_or_null("Destello") as Sprite2D
	_campana = get_node_or_null("CapaEdificios/Campana") as InteractTarget
	_zona = get_node_or_null("CapaEdificios/Duelo/AuraDeVilla") as ZonaAnomalia
	if _duelist_a != null:
		_base_a_x = _duelist_a.position.x
		_duelist_a.activated.connect(_on_duelist_a_activated)
	if _duelist_b != null:
		_base_b_x = _duelist_b.position.x
		_duelist_b.activated.connect(_on_duelist_b_activated)
	if _hazard != null:
		_hazard.body_entered.connect(_on_hazard_entered)
	if _campana != null:
		_campana.activated.connect(_on_campana_activated)
	DialogueManager.choice_selected.connect(_on_choice_selected)

func _process(delta: float) -> void:
	super._process(delta)
	if not duel_active:
		return
	_duel_elapsed += delta
	if _duel_elapsed >= DUEL_INTERVAL / (1.0 + TENSION_PASO * tension):
		_duel_elapsed = 0.0
		_golpe_duelo()

# ------------------------------------------------------------------- cámara

## Cámara recortada al mapa (sin bordes negros) y con zoom entero.
func _configurar_camara() -> void:
	var player := get_tree().get_first_node_in_group("player") as Node2D
	if player == null:
		return
	var cam := player.get_node_or_null("Camera2D") as Camera2D
	if cam == null:
		return
	cam.limit_left = int(MAP_LIMITS.position.x)
	cam.limit_top = int(MAP_LIMITS.position.y)
	cam.limit_right = int(MAP_LIMITS.end.x)
	cam.limit_bottom = int(MAP_LIMITS.end.y)
	cam.zoom = CAM_ZOOM

# ------------------------------------------------------------------- duelo

## Estocada: cada duelista avanza 14 px y retrocede, con destello amarillo.
func _golpe_duelo() -> void:
	if _duelist_a == null or _duelist_b == null:
		return
	if _duel_tw != null and _duel_tw.is_running():
		return
	var ax := _base_a_x
	var bx := _base_b_x
	_duel_tw = create_tween()
	_duel_tw.tween_property(_duelist_a, "position:x", ax + DUEL_LUNGE_PX, 0.18) \
		.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	_duel_tw.parallel().tween_property(_duelist_b, "position:x", bx - DUEL_LUNGE_PX, 0.18) \
		.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	_duel_tw.tween_callback(_flash_swords)
	_duel_tw.tween_property(_duelist_a, "position:x", ax, 0.24) \
		.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN_OUT)
	_duel_tw.parallel().tween_property(_duelist_b, "position:x", bx, 0.24) \
		.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN_OUT)

## Destello amarillo en el punto medio (choque de espadas).
func _flash_swords() -> void:
	AudioManager.play_sfx("espada_choque", -3.0, 0.04)
	if _destello == null:
		return
	if _flash_tw != null and _flash_tw.is_running():
		_flash_tw.kill()
	_destello.modulate = Color(1.0, 0.92, 0.25, 0.85)
	_destello.visible = true
	_flash_tw = create_tween()
	_flash_tw.tween_property(_destello, "modulate:a", 0.0, 0.2)
	_flash_tw.tween_callback(_destello.hide)

## Zona peligrosa: retroceso + aviso mientras el duelo sigue activo.
func _on_hazard_entered(body: Node2D) -> void:
	if not duel_active:
		return
	var player := body as Player
	if player == null or not player.can_move:
		return
	var centro: Vector2 = _hazard.global_position if _hazard != null else Vector2(458, 256)
	var dir := player.global_position - centro
	if dir == Vector2.ZERO:
		dir = Vector2.DOWN
	dir = dir.normalized()
	player.can_move = false
	var tw := create_tween()
	tw.tween_property(player, "global_position",
			player.global_position + dir * KNOCKBACK_PX, 0.15)
	tw.tween_callback(_liberar_jugador.bind(player))
	if _hud != null:
		_hud.show_message("¡No puedes cruzar mientras siguen atacándose!", 2.5)

func _liberar_jugador(player: Player) -> void:
	if is_instance_valid(player):
		player.can_move = true

# ------------------------------------------------------------------ rutas

func _on_duelist_a_activated() -> void:
	_hablar_con_intrusos()

func _on_duelist_b_activated() -> void:
	_hablar_con_intrusos()

## Interactuar con Villa o el opositor: Ruta 1 (bolsa, se gasta) o Ruta 3
## (cubeta, persistente: no se gasta) si están en el maletín; si no, Ruta 2.
func _hablar_con_intrusos() -> void:
	if not duel_active or _stage != "":
		return
	if Inventory.has_item(ID_BOLSA):
		Inventory.remove_item(ID_BOLSA)
		interrupt_duel(dialogo_bolsa)
		return
	if Inventory.has_item(ID_CUBETA):
		interrupt_duel(dialogo_cubeta)
		return
	if not tiene_pistas():
		if dialogo_sin_pistas != null:
			DialogueManager.start(dialogo_sin_pistas)
		return
	if debate == null:
		return
	if debate_en_curso == null:
		debate_en_curso = DebateEnCurso.new(debate)
	_stage = "debate"
	_iniciar_ronda()

## Ruta 2: ¿ya habló con Allende, Aldama y el Sacristán?
func tiene_pistas() -> bool:
	for bandera: String in PISTAS:
		if not GameManager.get_flag(bandera):
			return false
	return true

func _iniciar_ronda() -> void:
	if DialogueManager.state != DialogueManager.State.IDLE:
		_pending_advance = true
		return
	_ultima_opcion = -1
	DialogueManager.start(debate_en_curso.dialogo_ronda())

func _on_choice_selected(index: int) -> void:
	if _stage == "debate":
		_ultima_opcion = index

## Aplica la respuesta elegida al terminar la reacción de Villa.
func _resolver_ronda() -> void:
	if _ultima_opcion < 0:
		_stage = ""   # cerró el diálogo sin elegir: puede volver a hablar
		return
	match debate_en_curso.responder(_ultima_opcion):
		DebateEnCurso.Resultado.GANADO:
			_stage = ""
			interrupt_duel()
		DebateEnCurso.Resultado.RETROCESO:
			_subir_tension("¡Villa se enoja! Retrocedes una ronda.")
			_iniciar_ronda()
		DebateEnCurso.Resultado.REINICIO:
			_subir_tension(AVISO_REINICIO)
			_stage = ""
		_:
			_iniciar_ronda()

func _subir_tension(aviso: String) -> void:
	tension += 1
	if _hud != null:
		_hud.show_message(aviso, MENSAJE_SEG)

## La campana ya no resuelve: es ambientación (la tradición dice que llamó
## al pueblo, sin documento que lo pruebe; docs/fuentes_historicas.md).
func _on_campana_activated() -> void:
	AudioManager.play_sfx("campana_dolores", -2.0)
	if _hud == null:
		return
	if duel_active:
		_hud.show_message(AVISO_CAMPANA_ANTES, MENSAJE_SEG)
	else:
		_hud.show_message(AVISO_CAMPANA_DESPUES, MENSAJE_SEG)

## Punto de entrada compartido de las 3 rutas. `sorpresa` es la reacción de
## Villa al objeto (Rutas 1 y 3); sin ella se pasa directo al cierre.
func interrupt_duel(sorpresa: Dialogue = null) -> void:
	if not duel_active:
		return
	duel_active = false
	_sorpresa = sorpresa
	# 1) Detener tweens y devolver a los intrusos a su posición base.
	if _duel_tw != null and _duel_tw.is_running():
		_duel_tw.kill()
	if _flash_tw != null and _flash_tw.is_running():
		_flash_tw.kill()
	if _destello != null:
		_destello.visible = false
	if is_instance_valid(_duelist_a):
		_duelist_a.position.x = _base_a_x
	if is_instance_valid(_duelist_b):
		_duelist_b.position.x = _base_b_x
	# 2) Desactivar la zona peligrosa.
	if _hazard != null:
		_hazard.set_deferred("monitoring", false)
		_hazard.set_deferred("monitorable", false)
	# 3) Todos los ciudadanos pasan a su diálogo post_rescate.
	var ciudadanos := get_node_or_null("CapaEdificios/Ciudadanos")
	if ciudadanos != null:
		for child: Node in ciudadanos.get_children():
			var npc := child as NPC
			if npc != null and npc.dialogue_post != null:
				npc.dialogue = npc.dialogue_post
	# 4) Reacción de Villa (si la hay) y cierre de la grieta.
	if _sorpresa != null:
		_stage = "sorpresa"
	else:
		_cerrar_grieta()
		_stage = "resolucion"
	_arrancar_dialogo_pendiente()

func _cerrar_grieta() -> void:
	if _zona != null:
		_zona.cerrar_grieta()

## Arranca el diálogo de la etapa actual (o deja constancia si hay otro abierto).
func _arrancar_dialogo_pendiente() -> void:
	if DialogueManager.state != DialogueManager.State.IDLE:
		_pending_advance = true
		return
	var dlg: Dialogue = _sorpresa if _stage == "sorpresa" else resolution_dialogue
	if dlg != null:
		DialogueManager.start(dlg)

func _on_dialogue_finished() -> void:
	super._on_dialogue_finished()
	if _pending_advance:
		_pending_advance = false
		if _stage == "debate":
			_iniciar_ronda()
		else:
			_arrancar_dialogo_pendiente()
		return
	match _stage:
		"debate":
			_resolver_ronda()
		"sorpresa":
			_cerrar_grieta()
			_stage = "resolucion"
			_arrancar_dialogo_pendiente()
		"resolucion":
			_stage = ""
			win()

# ------------------------------------------------------------- cierre/victoria

func _on_win() -> void:
	GameManager.set_flag("is_hidalgo_saved", true)
	if _hud != null:
		_hud.show_result("¡Victoria! Hidalgo está a salvo.")
	_set_player_movable(false)
	await get_tree().create_timer(1.2).timeout
	SceneTransition.change_scene(MAPA_GENERAL, "AparicionDesdeNivel1")

func _on_lose() -> void:
	# Sin temporizador (use_timer = false) no debería ocurrir; se mantiene
	# por si se reactiva la cuenta atrás en otra visita.
	GameManager.set_flag("is_hidalgo_saved", false)
	if _hud != null:
		_hud.show_result("Derrota... el tiempo se agotó.")
	_set_player_movable(false)
	await get_tree().create_timer(1.5).timeout
	SceneTransition.change_scene(MAPA_GENERAL, "AparicionDesdeNivel1")
