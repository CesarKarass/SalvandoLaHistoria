extends Node
## AudioManager: música por escena, efectos superpuestos y ambientes en bucle.
## Los buses Music y SFX ya se exponen desde Settings para controlar el volumen.

const MUSIC_TRACKS := {
	"menu": preload("res://sonido/musica/musica_menu.mp3"),
	"mapa": preload("res://sonido/musica/mapa_mexico.ogg"),
	"nivel_01": preload("res://sonido/musica/nivel_01_dolores.ogg"),
	"nivel_02": preload("res://sonido/musica/nivel_02_congreso.ogg"),
	"nivel_03": preload("res://sonido/musica/nivel_03_alhondiga.ogg"),
	"nivel_04": preload("res://sonido/musica/nivel_04_nacozari.ogg"),
	"nivel_05": preload("res://sonido/musica/nivel_05_convergencia.ogg"),
}

const EFFECTS := {
	"ui_confirmar": preload("res://sonido/efectos/ui_confirmar.wav"),
	"ui_navegar": preload("res://sonido/efectos/ui_navegar.wav"),
	"ui_cancelar": preload("res://sonido/efectos/ui_cancelar.wav"),
	"seleccionar": preload("res://sonido/efectos/seleccionar.wav"),
	"interaccion": preload("res://sonido/efectos/interaccion.wav"),
	"dialogo_avance": preload("res://sonido/efectos/dialogo_avance.wav"),
	"transicion": preload("res://sonido/efectos/transicion.wav"),
	"puerta": preload("res://sonido/efectos/puerta.wav"),
	"campana_dolores": preload("res://sonido/efectos/campana_dolores.wav"),
	"objeto_recoger": preload("res://sonido/efectos/objeto_recoger.wav"),
	"objeto_usar": preload("res://sonido/efectos/objeto_usar.wav"),
	"maletin_abrir": preload("res://sonido/efectos/maletin_abrir.wav"),
	"maletin_cerrar": preload("res://sonido/efectos/maletin_cerrar.wav"),
	"golpe": preload("res://sonido/efectos/golpe.wav"),
	"espada_choque": preload("res://sonido/efectos/espada_choque.wav"),
	"agua": preload("res://sonido/efectos/agua.wav"),
	"fuego_encender": preload("res://sonido/efectos/fuego_encender.wav"),
	"fuego_apagar": preload("res://sonido/efectos/fuego_apagar.wav"),
	"salto": preload("res://sonido/efectos/salto.wav"),
	"paso_piedra": preload("res://sonido/efectos/paso_piedra.wav"),
	"paso_tierra": preload("res://sonido/efectos/paso_tierra.wav"),
	"disparo": preload("res://sonido/efectos/disparo.wav"),
	"impacto_obstaculo": preload("res://sonido/efectos/impacto_obstaculo.wav"),
	"valvula_vapor": preload("res://sonido/efectos/valvula_vapor.wav"),
	"relincho_caballo": preload("res://sonido/efectos/relincho_caballo.wav"),
	"silbato_tren": preload("res://sonido/efectos/silbato_tren.wav"),
	"moneda": preload("res://sonido/efectos/moneda.wav"),
	"portal_activar": preload("res://sonido/efectos/portal_activar.wav"),
	"victoria": preload("res://sonido/efectos/victoria.wav"),
	"derrota": preload("res://sonido/efectos/derrota.wav"),
}

const LOOP_EFFECTS := {
	"ambiente_fuego": preload("res://sonido/efectos/ambiente_fuego_loop.ogg"),
	"galope_caballo": preload("res://sonido/efectos/galope_caballo_loop.ogg"),
	"viento_desierto": preload("res://sonido/efectos/viento_desierto_loop.ogg"),
}

const SFX_POOL_SIZE := 10
const MUSIC_FADE_IN := 0.45

var _music_player: AudioStreamPlayer
var _sfx_players: Array[AudioStreamPlayer] = []
var _loop_players: Dictionary = {}
var _sfx_index: int = 0
var _active_music_key: String = ""
var _audio_available: bool = true


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_audio_available = DisplayServer.get_name() != "headless"
	_music_player = AudioStreamPlayer.new()
	_music_player.name = "MusicPlayer"
	_music_player.bus = "Music"
	_music_player.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(_music_player)

	for index in SFX_POOL_SIZE:
		var player := AudioStreamPlayer.new()
		player.name = "SFXPlayer%d" % index
		player.bus = "SFX"
		player.process_mode = Node.PROCESS_MODE_ALWAYS
		add_child(player)
		_sfx_players.append(player)

	get_tree().scene_changed.connect(_on_scene_changed)
	call_deferred("_sync_with_current_scene")


## Efecto corto. Un pequeño desajuste de tono evita que las repeticiones suenen mecánicas.
func play_sfx(effect_key: String, volume_db: float = 0.0, pitch_variation: float = 0.025) -> void:
	if not _audio_available or not EFFECTS.has(effect_key) or _sfx_players.is_empty():
		return
	var player := _sfx_players[_sfx_index]
	_sfx_index = (_sfx_index + 1) % _sfx_players.size()
	player.stop()
	player.stream = EFFECTS[effect_key] as AudioStream
	player.volume_db = volume_db
	player.pitch_scale = randf_range(1.0 - pitch_variation, 1.0 + pitch_variation)
	player.play()


## Ambiente persistente en bucle. `loop_id` permite detenerlo desde otro nodo.
func play_loop(effect_key: String, loop_id: String, volume_db: float = -16.0) -> void:
	if not _audio_available or not LOOP_EFFECTS.has(effect_key):
		return
	var player := _loop_players.get(loop_id) as AudioStreamPlayer
	if player == null or not is_instance_valid(player):
		player = AudioStreamPlayer.new()
		player.name = "Loop_%s" % loop_id
		player.bus = "SFX"
		player.process_mode = Node.PROCESS_MODE_ALWAYS
		add_child(player)
		_loop_players[loop_id] = player
	var stream := LOOP_EFFECTS[effect_key] as AudioStream
	if stream is AudioStreamOggVorbis:
		(stream as AudioStreamOggVorbis).loop = true
	player.stop()
	player.stream = stream
	player.volume_db = volume_db
	player.play()


func stop_loop(loop_id: String) -> void:
	var player := _loop_players.get(loop_id) as AudioStreamPlayer
	if player != null and is_instance_valid(player):
		player.stop()


func stop_all_loops() -> void:
	for loop_id in _loop_players:
		stop_loop(str(loop_id))


func _sync_with_current_scene() -> void:
	var scene := get_tree().current_scene
	if scene != null:
		_apply_scene_audio(scene)


func _on_scene_changed() -> void:
	stop_all_loops()
	var scene := get_tree().current_scene
	if scene != null:
		_apply_scene_audio(scene)
	else:
		_change_music("")


func _apply_scene_audio(scene: Node) -> void:
	var scene_path := scene.scene_file_path
	_change_music(_music_key_for_scene(scene_path))

	# El nivel 3 y el 5 son escenarios en llamas; Nacozari usa viento y galope,
	# no el antiguo loop de trenes, porque el jugador ahora recorre el camino a caballo.
	if scene_path.contains("nivel_03_alhondiga_granaditas"):
		play_loop("ambiente_fuego", "ambiente_nivel", -19.0)
	elif scene_path.contains("nivel_04_nacozari"):
		play_loop("viento_desierto", "ambiente_nivel", -20.0)
	elif scene_path.contains("nivel_05_convergencia"):
		play_loop("ambiente_fuego", "ambiente_nivel", -21.0)


func _music_key_for_scene(scene_path: String) -> String:
	# El cierre continúa con la música de la Convergencia durante los créditos.
	if scene_path.contains("creditos"):
		return "nivel_05"
	if scene_path.contains("menu_principal"):
		return "menu"
	if scene_path.contains("mapa_general") or scene_path.contains("mapa_bajio"):
		return "mapa"
	if scene_path.contains("nivel_01_plaza_dolores"):
		return "nivel_01"
	if scene_path.contains("nivel_02_congreso_1857"):
		return "nivel_02"
	if scene_path.contains("nivel_03_alhondiga_granaditas"):
		return "nivel_03"
	if scene_path.contains("nivel_04_nacozari"):
		return "nivel_04"
	if scene_path.contains("nivel_05_convergencia"):
		return "nivel_05"
	return ""


func _change_music(track_key: String) -> void:
	if track_key == _active_music_key and _music_player.playing:
		return
	_active_music_key = track_key
	_music_player.stop()
	if track_key == "" or not MUSIC_TRACKS.has(track_key):
		_music_player.stream = null
		return
	var stream := MUSIC_TRACKS[track_key] as AudioStream
	if stream is AudioStreamOggVorbis:
		(stream as AudioStreamOggVorbis).loop = true
	_music_player.stream = stream
	_music_player.volume_db = -24.0
	_music_player.play()
	var fade := create_tween()
	fade.tween_property(_music_player, "volume_db", 0.0, MUSIC_FADE_IN)
