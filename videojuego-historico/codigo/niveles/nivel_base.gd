class_name LevelBase
extends Node2D
## Base para escenas de nivel: coloca al jugador en el spawn indicado y limita
## la cámara al tamaño del mapa.
## Convención: los Marker2D de spawn viven bajo "PuntosDeAparicion"; el spawn por defecto
## es "PuntosDeAparicion/AparicionInicial" y GameManager.pending_spawn selecciona otro por nombre.
## El suelo es un TileMapLayer "CapaSuelo" en la raíz del nivel o dentro de la
## escena instanciada como "Mapa" ("Mapa/CapaSuelo"; también "Mapa/Room").

## Zoom de cámara por defecto. Siempre entero (2): con zooms como 1.85 unos
## pixeles del arte salen más grandes que otros y el sprite "tiembla".
@export var camera_zoom: Vector2 = Vector2(2, 2)
## Suavizado de cámara (0 lo desactiva).
@export var camera_smoothing: bool = true

func place_player_at_spawn() -> void:
	var player := get_tree().get_first_node_in_group("player")
	if player == null:
		return
	var spawn_name: String = GameManager.pending_spawn
	var marker: Marker2D = null
	if spawn_name != "":
		marker = get_node_or_null("PuntosDeAparicion/" + spawn_name) as Marker2D
	if marker == null:
		marker = get_node_or_null("PuntosDeAparicion/AparicionInicial") as Marker2D
	if marker != null:
		player.global_position = marker.global_position
	GameManager.pending_spawn = ""

## Limita la cámara a los tiles usados del mapa, para no ver el vacío.
## Se calcula desde el TileMapLayer, así que si agrandas el mapa en el editor
## los límites se ajustan solos.
func clamp_camera_to_map() -> void:
	var player := get_tree().get_first_node_in_group("player")
	if player == null:
		return
	var cam := player.get_node_or_null("Camera2D") as Camera2D
	if cam == null:
		return
	var room := get_node_or_null("CapaSuelo") as TileMapLayer
	if room == null:
		room = get_node_or_null("Mapa/CapaSuelo") as TileMapLayer
	if room == null:
		room = get_node_or_null("Mapa/Room") as TileMapLayer
	if room == null or room.tile_set == null:
		return
	var used := room.get_used_rect()
	var tile := room.tile_set.tile_size
	cam.limit_left = used.position.x * tile.x
	cam.limit_top = used.position.y * tile.y
	cam.limit_right = used.end.x * tile.x
	cam.limit_bottom = used.end.y * tile.y
	cam.zoom = camera_zoom
	cam.position_smoothing_enabled = camera_smoothing
	if camera_smoothing:
		cam.position_smoothing_speed = 8.0
