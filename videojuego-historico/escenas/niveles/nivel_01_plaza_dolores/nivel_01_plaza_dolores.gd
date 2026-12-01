class_name Event1
extends EventBase
## Evento 1: "Rescate en la Plaza de Dolores" (Nivel 1).
##
## El duelo (Capitán Morales ↔ Teniente Vargas con Miguel Hidalgo en medio)
## se puede resolver de dos formas:
##   Ruta A — persuadir a ambos duelistas con las opciones correctas
##            (banderas `duel_a_calmed` y `duel_b_calmed`);
##   Ruta B — B1: usar la Bolsa de monedas o la Cubeta de agua seleccionada
##            en el inventario sobre un duelistas; B2: tocar la campana de la
##            parroquia (tras hablar con el Sacristán).
## Al interrumpir el duelo se lanza `resolution_dialogue` y, al terminar,
## `win()` activa `is_hidalgo_saved` y vuelve al Overworld.

const DUEL_INTERVAL := 1.4          ## segundos entre estocadas
const DUEL_LUNGE_PX := 14.0         ## avance de cada espadachín hacia el centro
const KNOCKBACK_PX := 30.0          ## retroceso al tocar la zona peligrosa
const MAP_LIMITS := Rect2(0, 0, 2752, 1536)  ## 172x96 tiles (herramientas/construir_nivel1.gd)
const CAM_ZOOM := Vector2(2, 2)  ## entero: cada pixel del arte mide igual en pantalla
const RUTA_B_ITEM_IDS: Array[String] = ["bolsa_monedas", "cubeta_agua"]

@export var persuasion_a: Dialogue   ## diálogo con opciones (Capitán Morales)
@export var persuasion_b: Dialogue   ## diálogo con opciones (Teniente Vargas)
@export var surprise_dialogue: Dialogue   ## reacción al objeto/campana (Ruta B)
@export var resolution_dialogue: Dialogue ## desenlace final (4 líneas)

## Ruta A: espejo de las banderas `duel_a_calmed` / `duel_b_calmed`.
var duel_a_calmed: bool = false
var duel_b_calmed: bool = false
## ¿El duelo sigue en pie? Lo pone en false `interrupt_duel()`.
var duel_active: bool = true

var _duel_elapsed: float = 0.0
var _duel_tw: Tween = null
var _flash_tw: Tween = null
## "" = resolviendo; "sorpresa" y "resolucion" = etapas del cierre.
var _stage: String = ""
var _pending_advance: bool = false
var _with_surprise: bool = false

var _duelist_a: InteractTarget = null
var _duelist_b: InteractTarget = null
var _hazard: Area2D = null
var _destello: Sprite2D = null
var _campana: InteractTarget = null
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

func _process(delta: float) -> void:
	super._process(delta)
	if not duel_active:
		return
	_duel_elapsed += delta
	if _duel_elapsed >= DUEL_INTERVAL:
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
	_hablar_con_duelista(true)

func _on_duelist_b_activated() -> void:
	_hablar_con_duelista(false)

## Interactuar con un duelista: Ruta B1 si lleva cualquier objeto de la Ruta B
## en el inventario (aunque no esté seleccionado); si no, Ruta A (diálogo con
## opciones). El objeto se consume al usarlo.
func _hablar_con_duelista(es_morales: bool) -> void:
	if not duel_active:
		return
	var usado: StringName = &""
	for id: String in RUTA_B_ITEM_IDS:
		if Inventory.has_item(StringName(id)):
			usado = StringName(id)
			break
	if usado != &"":
		Inventory.remove_item(usado)
		interrupt_duel(true)   # B1 → diálogo de sorpresa + resolución
		return
	var dlg: Dialogue = persuasion_a if es_morales else persuasion_b
	if dlg != null:
		DialogueManager.start(dlg)

## Ruta B2: la campana de la parroquia (requiere haber hablado con el Sacristán).
func _on_campana_activated() -> void:
	if not duel_active:
		return
	if not GameManager.get_flag("conocio_sacristan"):
		if _hud != null:
			_hud.show_message(
				"El Sacristán cuida la cuerda. Habla con él antes de tocar la campana.", 3.0)
		return
	interrupt_duel(true)

## Punto de entrada compartido de las rutas (Paso 5) y del cierre (Paso 6).
## `con_sorpresa` añade la reacción `surprise_dialogue` antes de la resolución.
func interrupt_duel(con_sorpresa: bool = false) -> void:
	if not duel_active:
		return
	duel_active = false
	_with_surprise = con_sorpresa and surprise_dialogue != null
	# 1) Detener tweens y devolver a los duelistas a su posición base.
	if _duel_tw != null and _duel_tw.is_running():
		_duel_tw.kill()
	if _flash_tw != null and _flash_tw.is_running():
		_flash_tw.kill()
	if _destello != null:
		_destello.visible = false
	if _duelist_a != null:
		_duelist_a.position.x = _base_a_x
	if _duelist_b != null:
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
	# 4) Lanzar la secuencia de cierre.
	_stage = "sorpresa" if _with_surprise else "resolucion"
	_arrancar_dialogo_pendiente()

## Arranca el diálogo de la etapa actual (o deja constancia si hay otro abierto).
func _arrancar_dialogo_pendiente() -> void:
	if DialogueManager.state != DialogueManager.State.IDLE:
		_pending_advance = true
		return
	var dlg: Dialogue = surprise_dialogue if _stage == "sorpresa" else resolution_dialogue
	if dlg != null:
		DialogueManager.start(dlg)

## Ruta A: cuando ambos duelistas quedaron calmados, se interrumpe el duelo.
func _on_dialogue_finished() -> void:
	super._on_dialogue_finished()
	if _pending_advance:
		_pending_advance = false
		_arrancar_dialogo_pendiente()
		return
	if _stage == "sorpresa":
		_stage = "resolucion"
		_arrancar_dialogo_pendiente()
		return
	if _stage == "resolucion":
		_stage = ""
		win()
		return
	if not duel_active:
		return
	duel_a_calmed = GameManager.get_flag("duel_a_calmed")
	duel_b_calmed = GameManager.get_flag("duel_b_calmed")
	if duel_a_calmed and duel_b_calmed:
		interrupt_duel()

# ------------------------------------------------------------- cierre/victoria

func _on_win() -> void:
	GameManager.set_flag("is_hidalgo_saved", true)
	if _hud != null:
		_hud.show_result("¡Victoria! Hidalgo está a salvo.")
	_set_player_movable(false)
	await get_tree().create_timer(1.2).timeout
	SceneTransition.change_scene("res://escenas/mapa_general/mapa_general.tscn", "AparicionDesdeNivel1")

func _on_lose() -> void:
	# Sin temporizador (use_timer = false) no debería ocurrir; se mantiene
	# por si se reactiva la cuenta atrás en otra visita.
	GameManager.set_flag("is_hidalgo_saved", false)
	if _hud != null:
		_hud.show_result("Derrota... el tiempo se agotó.")
	_set_player_movable(false)
	await get_tree().create_timer(1.5).timeout
	SceneTransition.change_scene("res://escenas/mapa_general/mapa_general.tscn", "AparicionDesdeNivel1")
