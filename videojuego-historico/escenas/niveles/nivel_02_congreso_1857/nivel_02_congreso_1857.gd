class_name NivelCongreso1857
extends EventBase
## Nivel 2 — Ciudad de México, 5 de febrero de 1857: jura de la Constitución
## en el salón de sesiones del Congreso (Palacio Nacional).
##
## El mapa lo genera `herramientas/construir_mapas_niveles.gd`; este script
## construye el contenido en runtime sobre los `PuntosClave` para no tener que
## editar la escena a mano (plan maestro, sección 6.2).
##
## Rutas:
##   1) Abrir la barricada con martillo o palanca (4 bloques).
##   2) Clasificar 8 documentos en las dos columnas y ganar el debate al oidor.
## Cierre: hablar con Gómez Farías cuando haya paso → jura → `win()`.

const CAPA_INTERACCION := 4
const BANDERA_VICTORIA := "is_juarez_constitution_done"
const MAPA_GENERAL := "res://escenas/mapa_general/mapa_general.tscn"
const APARICION_REGRESO := "AparicionDesdeNivel2"

const ESCENA_PICKUP := "res://escenas/objetos/objeto_recogible.tscn"
const ESCENA_BARRICADA := "res://escenas/objetos/barricada_nivel2.tscn"
const ESCENA_COLUMNA := "res://escenas/objetos/columna_documentos.tscn"
const ESCENA_MESA := "res://escenas/objetos/mesa_fabricacion.tscn"
const RUTA_DOCS := "res://datos/objetos/nivel2/"
const RUTA_DIALOGOS := "res://datos/dialogos/nivel2/"
const RUTA_DEBATE := "res://datos/debates/nivel2_oidor.tres"
const RUTA_RECETA_MARTILLO := "res://datos/recetas/martillo.tres"

const DOCS_CORRECTOS: Array[StringName] = [
	&"doc_derechos", &"doc_federal", &"doc_fueros", &"doc_imprenta", &"doc_soberania",
]
const DOCS_FALSOS: Array[StringName] = [
	&"doc_cedula_1760", &"doc_sello_real", &"doc_nobleza",
]
## Documento → posición donde aparece en el mapa.
const POSICIONES_DOCS: Dictionary = {
	&"doc_fueros": Vector2(300, 470),
	&"doc_imprenta": Vector2(356, 470),
	&"doc_derechos": Vector2(640, 560),
	&"doc_federal": Vector2(2080, 520),
	&"doc_soberania": Vector2(700, 260),
	&"doc_cedula_1760": Vector2(1350, 1030),
	&"doc_sello_real": Vector2(430, 1030),
	&"doc_nobleza": Vector2(2300, 930),
}
## Cuatro bloques que cierran el paso central del patio al salón.
const POSICIONES_BLOQUES: Array[Vector2] = [
	Vector2(1368, 656), Vector2(1392, 656), Vector2(1416, 656), Vector2(1440, 656),
]

@export var dialogo_gomez: Dialogue
@export var dialogo_gomez_listo: Dialogue
@export var dialogo_jura: Dialogue
@export var dialogo_oidor: Dialogue
@export var dialogo_sin_documentos: Dialogue
@export var dialogo_comonfort: Dialogue
@export var dialogo_objeto_incorrecto: Dialogue
@export var debate: DebateHistorico
@export var receta_martillo: RecetaFabricacion

var barricada_abierta := false
var debate_ganado := false
var documentos_clasificados := 0

var _bloques_retirados := 0
var _bloques: Array[BarricadaNivel2] = []
var _columnas: Array[ColumnaDocumentos] = []
var _gomez: InteractTarget
var _oidor: InteractTarget
var _debate_en_curso: DebateEnCurso
var _resultado_pendiente: int = -1
var _dialogo_ronda: Dialogue
var _dialogo_actual: Dialogue
var _jura_en_curso := false
var _oidor_conversado := false


func _ready() -> void:
	use_timer = false
	_cargar_recursos()
	super._ready()
	clamp_camera_to_map()
	_construir_contenido()
	DialogueManager.dialogue_started.connect(_on_dialogo_iniciado)
	DialogueManager.dialogue_finished.connect(_on_dialogo_terminado)
	DialogueManager.choice_selected.connect(_on_opcion_elegida)
	if _hud != null:
		_hud.show_message("Habla con Gómez Farías", 4.0)


## Posición de un lugar clave del mapa (p. ej. "MesaPresidencia").
func punto_clave(nombre: String) -> Vector2:
	var marcador := get_node_or_null("PuntosClave/" + nombre) as Node2D
	return marcador.global_position if marcador != null else Vector2.ZERO


## True si ya hay una ruta abierta (barricada retirada o debate ganado).
func ruta_abierta() -> bool:
	return barricada_abierta or debate_ganado


## Sólo pruebas: deja el debate como ganado sin recorrer la interfaz.
func simular_debate_ganado() -> void:
	debate_ganado = true


func _cargar_recursos() -> void:
	if dialogo_gomez == null:
		dialogo_gomez = load(RUTA_DIALOGOS + "gomez_farias.tres") as Dialogue
	if dialogo_gomez_listo == null:
		dialogo_gomez_listo = load(RUTA_DIALOGOS + "gomez_listo.tres") as Dialogue
	if dialogo_jura == null:
		dialogo_jura = load(RUTA_DIALOGOS + "jura.tres") as Dialogue
	if dialogo_oidor == null:
		dialogo_oidor = load(RUTA_DIALOGOS + "oidor_intro.tres") as Dialogue
	if dialogo_sin_documentos == null:
		dialogo_sin_documentos = load(RUTA_DIALOGOS + "oidor_sin_documentos.tres") as Dialogue
	if dialogo_comonfort == null:
		dialogo_comonfort = load(RUTA_DIALOGOS + "comonfort.tres") as Dialogue
	if dialogo_objeto_incorrecto == null:
		dialogo_objeto_incorrecto = load(RUTA_DIALOGOS + "objeto_incorrecto.tres") as Dialogue
	if debate == null:
		debate = load(RUTA_DEBATE) as DebateHistorico
	if receta_martillo == null:
		receta_martillo = load(RUTA_RECETA_MARTILLO) as RecetaFabricacion


func _construir_contenido() -> void:
	_crear_mesa()
	_crear_columnas()
	_crear_bloques()
	_crear_documentos()
	_crear_materiales()
	_crear_personajes()


func _crear_mesa() -> void:
	var mesa := (load(ESCENA_MESA) as PackedScene).instantiate() as MesaFabricacion
	mesa.name = "MesaCarpintero"
	mesa.position = punto_clave("Taller") + Vector2(0, -8)
	mesa.receta = receta_martillo
	mesa.fabricado.connect(_on_fabricado)
	add_child(mesa)


func _crear_columnas() -> void:
	_columnas = [
		_crear_columna("ColumnaEpoca", "Fuera de época", false, Vector2(420, 470)),
		_crear_columna("ColumnaLey", "Ley de 1857", true, Vector2(560, 470)),
	]


func _crear_columna(
	nombre: String, titulo: String, espera_correctos: bool, pos: Vector2
) -> ColumnaDocumentos:
	var columna := (load(ESCENA_COLUMNA) as PackedScene).instantiate() as ColumnaDocumentos
	columna.name = nombre
	columna.titulo = titulo
	columna.espera_correctos = espera_correctos
	columna.position = pos
	columna.configurar(DOCS_CORRECTOS)
	columna.acertado.connect(_on_documento_clasificado)
	columna.fallado.connect(_on_documento_fallado)
	columna.sin_documento.connect(_on_columna_sin_documento)
	add_child(columna)
	return columna


func _crear_bloques() -> void:
	for i: int in POSICIONES_BLOQUES.size():
		var bloque := (load(ESCENA_BARRICADA) as PackedScene).instantiate() as BarricadaNivel2
		bloque.name = "Barricada%d" % i
		bloque.position = POSICIONES_BLOQUES[i]
		bloque.retirado.connect(_on_bloque_retirado)
		bloque.sin_herramienta.connect(_on_bloque_sin_herramienta)
		add_child(bloque)
		_bloques.append(bloque)


func _crear_documentos() -> void:
	for id: StringName in POSICIONES_DOCS:
		_crear_pickup(id, POSICIONES_DOCS[id], RUTA_DOCS + String(id) + ".tres")


func _crear_materiales() -> void:
	_crear_pickup(
		&"cabeza_de_hierro", Vector2(1450, 1100), "res://datos/objetos/cabeza_de_hierro.tres"
	)
	_crear_pickup(&"mango_de_madera", Vector2(820, 300), "res://datos/objetos/mango_de_madera.tres")
	_crear_pickup(&"palanca", Vector2(1200, 720), "res://datos/objetos/palanca.tres")


func _crear_pickup(id: StringName, pos: Vector2, ruta: String) -> void:
	if not ResourceLoader.exists(ruta):
		push_warning("Nivel 2: falta el recurso " + ruta)
		return
	var recogible := (load(ESCENA_PICKUP) as PackedScene).instantiate() as Pickup
	recogible.name = "Pickup_" + String(id)
	recogible.position = pos
	recogible.item = load(ruta) as Item
	add_child(recogible)


func _crear_personajes() -> void:
	_gomez = _crear_personaje(
		"GomezFarias", punto_clave("LugarGomezFarias"), "Gómez Farías", "personajes/gomez_farias"
	)
	_gomez.activated.connect(_on_gomez)
	_oidor = _crear_personaje(
		"Oidor", punto_clave("LugarOidor") + Vector2(40, 40), "El oidor", "personajes/oidor"
	)
	_oidor.activated.connect(_on_oidor)
	var comonfort := _crear_personaje(
		"Comonfort",
		punto_clave("LugarComonfort") + Vector2(0, 40),
		"Comonfort",
		"personajes/comonfort",
	)
	comonfort.activated.connect(_on_comonfort)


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


func _on_bloque_retirado() -> void:
	AudioManager.play_sfx("golpe", -3.0)
	_bloques_retirados += 1
	if _bloques_retirados < POSICIONES_BLOQUES.size():
		return
	barricada_abierta = true
	_gomez.position = punto_clave("MesaPresidencia") + Vector2(0, 36)
	if dialogo_gomez_listo != null:
		DialogueManager.start(dialogo_gomez_listo)
	if _hud != null:
		_hud.show_message("El paso quedó libre: Gómez Farías llega a la mesa", 3.5)


func _on_bloque_sin_herramienta() -> void:
	if dialogo_objeto_incorrecto != null:
		DialogueManager.start(dialogo_objeto_incorrecto)
	if _hud != null:
		_hud.show_message("Necesitas un martillo o una palanca", 2.5)


func _on_documento_clasificado(_item: Item) -> void:
	AudioManager.play_sfx("objeto_usar", -4.0)
	documentos_clasificados += 1
	if _hud != null:
		var total: int = DOCS_CORRECTOS.size() + DOCS_FALSOS.size()
		_hud.show_message("Documento clasificado (%d/%d)" % [documentos_clasificados, total], 2.0)


func _on_documento_fallado(_item: Item) -> void:
	AudioManager.play_sfx("ui_cancelar", -5.0)
	if _hud != null:
		_hud.show_message("Ese documento no va en esa columna", 2.5)


func _on_columna_sin_documento() -> void:
	if _hud != null:
		_hud.show_message("Selecciona un documento en el maletín", 2.5)


func _on_fabricado(item: Item) -> void:
	AudioManager.play_sfx("ui_confirmar", -3.0)
	if _hud != null:
		_hud.show_message("Conseguiste: " + item.display_name, 2.5)


func _on_gomez() -> void:
	if _jura_en_curso:
		return
	if ruta_abierta():
		_iniciar_jura()
	else:
		DialogueManager.start(dialogo_gomez)


func _on_oidor() -> void:
	if _debate_en_curso != null and _debate_en_curso.ganado:
		if _hud != null:
			_hud.show_message("El oidor ya se retiró", 2.0)
		return
	# Primera charla: el oidor se presenta (guion); luego pide los documentos.
	if not _oidor_conversado:
		_oidor_conversado = true
		if dialogo_oidor != null:
			DialogueManager.start(dialogo_oidor)
			return
	if documentos_clasificados < DOCS_CORRECTOS.size() + DOCS_FALSOS.size():
		DialogueManager.start(dialogo_sin_documentos)
		return
	_iniciar_debate()


func _on_comonfort() -> void:
	DialogueManager.start(dialogo_comonfort)


func _iniciar_jura() -> void:
	_jura_en_curso = true
	DialogueManager.start(dialogo_jura)


func _iniciar_debate() -> void:
	_debate_en_curso = DebateEnCurso.new(debate)
	_mostrar_ronda()


func _mostrar_ronda() -> void:
	if _debate_en_curso == null:
		return
	_dialogo_ronda = _debate_en_curso.dialogo_ronda()
	if _dialogo_ronda == null:
		return
	DialogueManager.start(_dialogo_ronda)


func _on_opcion_elegida(indice: int) -> void:
	if _debate_en_curso == null or _dialogo_actual != _dialogo_ronda:
		return
	_resultado_pendiente = _debate_en_curso.responder(indice)


func _on_dialogo_iniciado(dialogo: Dialogue) -> void:
	_dialogo_actual = dialogo


func _on_dialogo_terminado() -> void:
	var terminado := _dialogo_actual
	_dialogo_actual = null
	if terminado == null:
		return
	if terminado == dialogo_jura:
		win()
		return
	if terminado == _dialogo_ronda:
		_avanzar_debate()


func _avanzar_debate() -> void:
	if _debate_en_curso == null:
		return
	match _resultado_pendiente:
		DebateEnCurso.Resultado.GANADO:
			debate_ganado = true
			if _hud != null:
				_hud.show_message("El oidor se retira: el debate está ganado", 3.0)
		DebateEnCurso.Resultado.REINICIO:
			if _hud != null:
				_hud.show_message("El oidor recupera un documento: vuelve a empezar", 3.0)
			_mostrar_ronda()
		DebateEnCurso.Resultado.RETROCESO:
			if _hud != null:
				_hud.show_message("Retrocedes una ronda", 2.5)
			_mostrar_ronda()
		_:
			_mostrar_ronda()
	_resultado_pendiente = -1


func _on_win() -> void:
	GameManager.set_flag(BANDERA_VICTORIA, true)
	SceneTransition.change_scene(MAPA_GENERAL, APARICION_REGRESO)
