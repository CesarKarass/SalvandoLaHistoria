class_name NivelAlhondiga1810
extends EventBase
## Nivel 3 — Guanajuato, 28 de septiembre de 1810: la Alhóndiga de Granaditas.
##
## El mapa lo genera `herramientas/construir_mapas_niveles.gd`; el contenido se
## construye aquí en runtime sobre sus `PuntosClave` (plan maestro, sección 6.3).
##
## Ruta única:
##   1) Reunir la losa de piedra (con palanca o con ayuda del barretero),
##      la brea de la tienda y la tea encendida en el fogón.
##   2) Hablar con el Pípila para entregarle los materiales y escoltarlo por
##      la cuesta: la trinchera con pala cubre el fuego del oeste y la cubeta
##      frena al saboteador del este.
## Derrotas: darle un objeto incorrecto, dejar que el Pípila caiga o agotar el
## tiempo. Cierre: la puerta arde y regresa al mapa con `is_pipila_saved`.

const CAPA_INTERACCION := 4
## Hidalgo reutiliza el sprite del Nivel 1.
const ARTE_HIDALGO := "res://arte/personajes/npc/hidalgo.png"
const BANDERA_VICTORIA := "is_pipila_saved"
const MAPA_GENERAL := "res://escenas/mapa_general/mapa_general.tscn"
const APARICION_REGRESO := "AparicionDesdeNivel3"

const ESCENA_PICKUP := "res://escenas/objetos/objeto_recogible.tscn"
const RUTA_OBJETOS := "res://datos/objetos/nivel3/"
const RUTA_DIALOGOS := "res://datos/dialogos/nivel3/"
const RUTA_OBJETOS_BASE := "res://datos/objetos/"

## Objetos que el Pípila necesita para subir cubierto.
const MATERIALES: Array[StringName] = [&"losa_piedra", &"brea", &"tea_encendida"]
## Si el jugador le ofrece uno de éstos, pierde (lección histórica).
const OBJETOS_INCORRECTOS: Array[StringName] = [&"cubeta_agua", &"pala", &"palanca"]
## Puntos de la cuesta que recorre el Pípila hasta la puerta.
const RUTA_PIPILA: Array[Vector2] = [
	Vector2(1608, 1064), Vector2(1700, 980), Vector2(1786, 900),
	Vector2(1870, 820), Vector2(1950, 764), Vector2(2024, 712),
]
const ESCALA_TIEMPO := 240.0

@export var dialogo_pipila_intro: Dialogue
@export var dialogo_pipila_sin_materiales: Dialogue
@export var dialogo_pipila_listo: Dialogue
@export var dialogo_hidalgo: Dialogue
@export var dialogo_barretero: Dialogue
@export var dialogo_aguador: Dialogue
@export var dialogo_tendero: Dialogue
@export var dialogo_saboteador: Dialogue
@export var dialogo_derrota_agua: Dialogue
@export var dialogo_derrota_losa: Dialogue
@export var dialogo_derrota_tiempo: Dialogue
@export var dialogo_victoria: Dialogue

var pipila: PipilaEscolta = null
var zona_oeste: ZonaFuego = null
var zona_este: ZonaFuego = null
var saboteador: Saboteador = null
var trinchera_cubierta := false
var materiales_entregados := false
var victoria := false

var _motivo_derrota := "derrota_tiempo"
var _pipila_conversado := false
var _regreso: Timer = null


func _ready() -> void:
	use_timer = true
	time_limit = ESCALA_TIEMPO
	_cargar_recursos()
	super._ready()
	clamp_camera_to_map()
	_construir_contenido()
	if _hud != null:
		_hud.show_message("Habla con Hidalgo y ayuda al Pípila a subir", 4.0)


## Posición de un lugar clave del mapa (p. ej. "PuertaAlhondiga").
func punto_clave(nombre: String) -> Vector2:
	var marcador := get_node_or_null("PuntosClave/" + nombre) as Node2D
	return marcador.global_position if marcador != null else Vector2.ZERO


## ¿El jugador ya tiene todo lo que el Pípila necesita?
func tiene_materiales() -> bool:
	for id: StringName in MATERIALES:
		if not Inventory.has_item(id):
			return false
	return true


## ¿Ya ganó el nivel? (lo usan las pruebas)
func completado() -> bool:
	return victoria


func _cargar_recursos() -> void:
	dialogo_pipila_intro = _cargar_dialogo("pipila_intro", dialogo_pipila_intro)
	dialogo_pipila_sin_materiales = _cargar_dialogo(
		"pipila_sin_materiales", dialogo_pipila_sin_materiales
	)
	dialogo_pipila_listo = _cargar_dialogo("pipila_listo", dialogo_pipila_listo)
	dialogo_hidalgo = _cargar_dialogo("hidalgo_contexto", dialogo_hidalgo)
	dialogo_barretero = _cargar_dialogo("barretero_ayuda", dialogo_barretero)
	dialogo_aguador = _cargar_dialogo("aguador", dialogo_aguador)
	dialogo_tendero = _cargar_dialogo("tendero", dialogo_tendero)
	dialogo_saboteador = _cargar_dialogo("saboteador", dialogo_saboteador)
	dialogo_derrota_agua = _cargar_dialogo("derrota_agua", dialogo_derrota_agua)
	dialogo_derrota_losa = _cargar_dialogo("derrota_losa", dialogo_derrota_losa)
	dialogo_derrota_tiempo = _cargar_dialogo("derrota_tiempo", dialogo_derrota_tiempo)
	dialogo_victoria = _cargar_dialogo("victoria", dialogo_victoria)


func _cargar_dialogo(nombre: String, actual: Dialogue) -> Dialogue:
	if actual != null:
		return actual
	var ruta := RUTA_DIALOGOS + nombre + ".tres"
	if not ResourceLoader.exists(ruta):
		push_warning("Nivel 3: falta el diálogo " + ruta)
		return null
	return load(ruta) as Dialogue


func _construir_contenido() -> void:
	_regreso = Timer.new()
	_regreso.name = "RegresoDerrota"
	_regreso.one_shot = true
	_regreso.wait_time = 3.0
	_regreso.timeout.connect(_volver_al_mapa)
	add_child(_regreso)
	_crear_personajes()
	_crear_objetos()
	_crear_escolta()


func _crear_personajes() -> void:
	var hidalgo := _crear_personaje("Hidalgo", Vector2(700, 1560), "Hidalgo", ARTE_HIDALGO)
	hidalgo.activated.connect(_on_hidalgo)
	var barretero := _crear_personaje(
		"Barretero", Vector2(600, 1000), "El barretero", "personajes/barretero"
	)
	barretero.activated.connect(_on_barretero)
	var tendero := _crear_personaje(
		"Tendero", punto_clave("LugarBrea") + Vector2(56, 0), "El tendero", "personajes/tendero"
	)
	tendero.activated.connect(_on_tendero)
	var puesto_aguador := punto_clave("LugarAguador") + Vector2(-56, 0)
	var aguador := _crear_personaje(
		"Aguador", puesto_aguador, "El aguador", "personajes/aguador"
	)
	aguador.activated.connect(_on_aguador)
	var cantera := _crear_personaje(
		"Cantera", punto_clave("LugarLosa2"), "Cantera", "objetos/cantera"
	)
	cantera.prompt_text = "Tomar losa"
	cantera.activated.connect(_on_cantera)
	var fogon := _crear_personaje("Fogon", punto_clave("Fogon"), "Fogón", "objetos/fogon")
	fogon.prompt_text = "Encender"
	fogon.activated.connect(_on_fogon)
	var trinchera := _crear_personaje(
		"Trinchera", punto_clave("Trinchera"), "Trinchera", "objetos/trinchera"
	)
	trinchera.prompt_text = "Cubrir"
	trinchera.activated.connect(_on_trinchera)
	saboteador = Saboteador.new()
	saboteador.name = "Saboteador"
	saboteador.position = Vector2(2000, 800)
	saboteador.frenado.connect(_on_saboteador_frenado)
	saboteador.sin_agua.connect(_on_saboteador_sin_agua)
	add_child(saboteador)


func _crear_objetos() -> void:
	_crear_pickup(&"brea", punto_clave("LugarBrea"))
	_crear_pickup(&"tea", punto_clave("Fogon") + Vector2(-40, 40))
	_crear_pickup(&"pala", punto_clave("LugarLosa1"))
	_crear_pickup(&"cubeta_agua", punto_clave("LugarAguador") + Vector2(0, 48))


func _crear_escolta() -> void:
	var curva := Curve2D.new()
	for punto: Vector2 in RUTA_PIPILA:
		curva.add_point(punto)
	pipila = PipilaEscolta.new()
	pipila.name = "Pipila"
	pipila.position = punto_clave("LugarPipila")
	pipila.llego.connect(_al_llegar_pipila)
	pipila.caido.connect(_al_caer_pipila)
	add_child(pipila)
	pipila.hablado.connect(_on_pipila)
	pipila.configurar(curva)
	# Zonas de fuego sobre la traza de la cuesta (oeste primero, este después).
	zona_oeste = _crear_zona(curva, 0.42)
	zona_este = _crear_zona(curva, 0.72)


func _crear_zona(curva: Curve2D, fraccion: float) -> ZonaFuego:
	var zona := ZonaFuego.new()
	zona.name = "ZonaFuego%d" % int(fraccion * 100.0)
	zona.position = curva.sample_baked(curva.get_baked_length() * fraccion)
	zona.z_index = -1
	add_child(zona)
	return zona


func _crear_personaje(
	nombre: String, pos: Vector2, etiqueta: String, arte: String = ""
) -> InteractTarget:
	var objetivo := InteractTarget.new()
	objetivo.name = nombre
	# Capa 3: la única que detecta el área de interacción del jugador.
	objetivo.collision_layer = CAPA_INTERACCION
	objetivo.collision_mask = 0
	objetivo.position = pos
	objetivo.prompt_text = "Hablar"
	var forma := CollisionShape2D.new()
	var circulo := CircleShape2D.new()
	circulo.radius = 18.0
	forma.shape = circulo
	objetivo.add_child(forma)
	var sprite := Sprite2D.new()
	sprite.name = "Sprite2D"
	sprite.texture = PlaceholderArt.square(24, Color(0.82, 0.68, 0.45))
	sprite.position = Vector2(0, -16)
	objetivo.add_child(sprite)
	var aviso := Label.new()
	aviso.name = "Aviso"
	aviso.text = "Hablar"
	aviso.position = Vector2(-40, -44)
	aviso.size = Vector2(80, 18)
	aviso.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	objetivo.add_child(aviso)
	var texto := Label.new()
	texto.name = "Nombre"
	texto.text = etiqueta
	texto.position = Vector2(-40, -62)
	texto.size = Vector2(80, 18)
	texto.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	texto.add_theme_font_size_override("font_size", 10)
	objetivo.add_child(texto)
	# InteractTarget pone `sprite_texture` en su _ready (si no, un cuadro rojo).
	objetivo.sprite_texture = sprite.texture
	var tex := ArteGenerado.textura(arte)
	if tex != null:
		objetivo.sprite_texture = tex
		ArteGenerado.subir_letreros(objetivo, ArteGenerado.colocar(sprite, tex))
	add_child(objetivo)
	return objetivo


func _crear_pickup(id: StringName, pos: Vector2) -> void:
	var ruta := RUTA_OBJETOS + String(id) + ".tres"
	if not ResourceLoader.exists(ruta):
		ruta = RUTA_OBJETOS_BASE + String(id) + ".tres"
	if not ResourceLoader.exists(ruta):
		push_warning("Nivel 3: falta el objeto " + String(id))
		return
	var recogible := (load(ESCENA_PICKUP) as PackedScene).instantiate() as Pickup
	recogible.name = "Pickup_" + String(id)
	recogible.position = pos
	recogible.item = load(ruta) as Item
	add_child(recogible)


func _on_hidalgo() -> void:
	if dialogo_hidalgo != null:
		DialogueManager.start(dialogo_hidalgo)


func _on_barretero() -> void:
	if Inventory.has_item(&"losa_piedra"):
		_hud.show_message("Ya tienes una losa: el Pípila puede usarla", 3.0)
		return
	if dialogo_barretero != null:
		DialogueManager.start(dialogo_barretero)
	var item := _cargar_item(&"losa_piedra")
	if item != null and Inventory.add_item(item):
		_hud.show_message("El barretero te da la losa de piedra", 3.0)


func _on_tendero() -> void:
	if dialogo_tendero != null:
		DialogueManager.start(dialogo_tendero)


func _on_aguador() -> void:
	if dialogo_aguador != null:
		DialogueManager.start(dialogo_aguador)


func _on_cantera() -> void:
	if Inventory.has_item(&"losa_piedra"):
		_hud.show_message("Ya llevas la losa", 3.0)
		return
	if Inventory.has_item(&"palanca"):
		var item := _cargar_item(&"losa_piedra")
		if item != null and Inventory.add_item(item):
			_hud.show_message("Sacas la losa de la cantera", 3.0)
		return
	_hud.show_message("Necesitas una palanca; o pídele ayuda al barretero", 3.5)


func _on_fogon() -> void:
	var seleccionado := Inventory.get_selected()
	if seleccionado != null and seleccionado.id == &"tea":
		Inventory.remove_item(&"tea", 1)
		var encendida := _cargar_item(&"tea_encendida")
		if encendida != null and Inventory.add_item(encendida):
			AudioManager.play_sfx("fuego_encender", -2.0)
			_hud.show_message("Enciendes la tea en el fogón", 3.0)
		return
	if Inventory.has_item(&"tea_encendida"):
		_hud.show_message("Ya traes la tea encendida", 3.0)
		return
	_hud.show_message("Selecciona la tea en el maletín y vuelve al fogón", 3.5)


func _on_trinchera() -> void:
	if zona_oeste == null or zona_oeste.cubierta:
		_hud.show_message("La trinchera ya cubre el paso", 3.0)
		return
	if not Inventory.has_item(&"pala"):
		_hud.show_message("Sin pala no puedes abrir la trinchera", 3.5)
		return
	zona_oeste.cubrir()
	AudioManager.play_sfx("objeto_usar", -4.0)
	trinchera_cubierta = true
	if zona_este != null and zona_este.cubierta:
		AudioManager.stop_loop("ambiente_nivel")
	_hud.show_message("Abres la trinchera: el fuego del oeste queda cubierto", 3.5)


func _on_saboteador_frenado() -> void:
	AudioManager.play_sfx("agua", -2.0)
	if zona_este != null:
		zona_este.cubrir()
	if zona_oeste != null and zona_oeste.cubierta and zona_este != null and zona_este.cubierta:
		AudioManager.stop_loop("ambiente_nivel")
	if dialogo_saboteador != null:
		DialogueManager.start(dialogo_saboteador)
	_hud.show_message("Frenas al saboteador: el fuego del este queda cubierto", 3.5)


func _on_saboteador_sin_agua() -> void:
	_hud.show_message("Necesitas agua para apagar sus chispas", 3.5)


func _on_pipila() -> void:
	if victoria:
		return
	if materiales_entregados:
		_hud.show_message("El Pípila ya sube la cuesta: cúbrelo", 3.0)
		return
	var seleccionado := Inventory.get_selected()
	if seleccionado != null and seleccionado.id in OBJETOS_INCORRECTOS:
		_motivo_derrota = "derrota_agua"
		lose()
		return
	if not tiene_materiales():
		_presentar_pipila()
		return
	_entregar_materiales()
	if dialogo_pipila_listo != null:
		DialogueManager.start(dialogo_pipila_listo)
		await DialogueManager.dialogue_finished
	pipila.avanzar()
	_hud.show_message("El Pípila sube: cubre la cuesta", 3.5)


## Primera charla: el Pípila se presenta y pide los tres materiales; si ya
## hablaste y aún faltan, recuerda cuáles son.
func _presentar_pipila() -> void:
	if not _pipila_conversado:
		_pipila_conversado = true
		if dialogo_pipila_intro != null:
			DialogueManager.start(dialogo_pipila_intro)
			return
	if dialogo_pipila_sin_materiales != null:
		DialogueManager.start(dialogo_pipila_sin_materiales)


## Consume los materiales y deja al Pípila listo (también lo usan las pruebas).
func simular_entrega() -> void:
	for id: StringName in MATERIALES:
		Inventory.remove_item(id, 1)
	materiales_entregados = true
	if pipila != null:
		pipila.avanzar()


func _entregar_materiales() -> void:
	for id: StringName in MATERIALES:
		Inventory.remove_item(id, 1)
	materiales_entregados = true


func _al_llegar_pipila() -> void:
	if victoria:
		return
	victoria = true
	pause_timer()
	if saboteador != null:
		saboteador.queue_free()
	if dialogo_victoria != null:
		DialogueManager.start(dialogo_victoria)
	win()


func _al_caer_pipila() -> void:
	if victoria:
		return
	_motivo_derrota = "derrota_losa"
	lose()


func _on_win() -> void:
	AudioManager.stop_loop("ambiente_nivel")
	GameManager.set_flag(BANDERA_VICTORIA, true)
	# El narrador cierra el nivel (guion) antes de volver al mapa.
	if DialogueManager.state != DialogueManager.State.IDLE:
		await DialogueManager.dialogue_finished
	SceneTransition.change_scene(MAPA_GENERAL, APARICION_REGRESO)


func _on_lose() -> void:
	var texto := "El asalto falló"
	match _motivo_derrota:
		"derrota_agua":
			texto = "El agua no protege de las balas"
		"derrota_losa":
			texto = "El Pípila cayó sin la losa en la espalda"
		"derrota_tiempo":
			texto = "Se acabó el tiempo del asalto"
	# Narración de la derrota (guion) y luego el aviso de sistema.
	var narracion := _dialogo_de_derrota(_motivo_derrota)
	if narracion != null:
		DialogueManager.start(narracion)
	if _hud != null:
		_hud.show_message(texto, 4.0)
	if narracion != null and DialogueManager.state != DialogueManager.State.IDLE:
		await DialogueManager.dialogue_finished
	if _regreso != null:
		_regreso.start()


## Diálogo de cierre correspondiente al motivo de la derrota.
func _dialogo_de_derrota(motivo: String) -> Dialogue:
	match motivo:
		"derrota_agua":
			return dialogo_derrota_agua
		"derrota_losa":
			return dialogo_derrota_losa
		"derrota_tiempo":
			return dialogo_derrota_tiempo
	return null


func _volver_al_mapa() -> void:
	SceneTransition.change_scene(MAPA_GENERAL, APARICION_REGRESO)


func _cargar_item(id: StringName) -> Item:
	var ruta := RUTA_OBJETOS + String(id) + ".tres"
	if not ResourceLoader.exists(ruta):
		ruta = RUTA_OBJETOS_BASE + String(id) + ".tres"
	if not ResourceLoader.exists(ruta):
		return null
	return load(ruta) as Item
