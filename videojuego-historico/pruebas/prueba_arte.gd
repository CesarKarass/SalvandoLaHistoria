extends Node2D
## Smoke test: los assets (sprites y tiles) cargan y se usan correctamente.
## Ejecuta: godot --headless --path <proyecto> res://pruebas/prueba_arte.tscn

func _ready() -> void:
	_run()

func _run() -> void:
	var results: Array[String] = []

	# Hojas del jugador y el tileset colonial (tiles de 16) que usan los niveles.
	var rutas: Array[String] = [
		"res://arte/personajes/jugador/jugador_quieto_respaldo.png", "res://arte/personajes/jugador/jugador_caminar_respaldo.png",
		"res://arte/tilesets/tileset_colonial.png",
	]
	for ruta: String in rutas:
		var tex: Texture2D = load(ruta) as Texture2D
		var n := ruta.get_file().get_basename()
		if tex != null:
			results.append(n + "=" + str(tex.get_size()))
		else:
			results.append(n + "=NULL")
	var tileset: TileSet = load("res://arte/tilesets/tileset_colonial.tres") as TileSet
	results.append("tile_16=" + str(tileset != null and tileset.tile_size == Vector2i(16, 16)))

	# Jugador: animaciones construidas desde las hojas de sprites.
	var player: Player = (load("res://escenas/personajes/jugador/jugador.tscn") as PackedScene).instantiate() as Player
	add_child(player)
	await get_tree().process_frame
	var sf: SpriteFrames = player.sprite.sprite_frames
	results.append("animaciones=" + str(sf.get_animation_names()))
	results.append("walk_down_frames=" + str(sf.get_frame_count("walk_down")))
	results.append("idle_left_frames=" + str(sf.get_frame_count("idle_left")))

	var hidalgo_tex: Texture2D = load("res://arte/personajes/npc/npc_por_defecto_hidalgo.png") as Texture2D
	results.append("npc_hidalgo=" + ("NULL" if hidalgo_tex == null else str(hidalgo_tex.get_size())))

	# NPC: usa la textura real de Hidalgo.
	var npc: NPC = (load("res://escenas/personajes/npc/npc.tscn") as PackedScene).instantiate() as NPC
	add_child(npc)
	await get_tree().process_frame
	var npc_sprite := npc.get_node("Sprite2D") as Sprite2D
	results.append("npc_sprite_ok=" + str(npc_sprite.texture != null))

	# Mapa general de México (pergamino) y sus sellos.
	var ow: Node2D = (load("res://escenas/mapa_general/mapa_general.tscn") as PackedScene).instantiate() as Node2D
	add_child(ow)
	await get_tree().process_frame
	var fondo := ow.get_node_or_null("Fondo") as Sprite2D
	var fondo_ok: bool = fondo != null and fondo.texture != null \
			and fondo.texture.get_size() == Vector2(960.0, 544.0)
	results.append("mapa_fondo=" + str(fondo_ok))
	var rotulos := ow.get_node_or_null("Rotulos") as Node2D
	results.append("mapa_rotulos=" + str(rotulos != null and rotulos.get_child_count() >= 4))
	var marcadores := ow.get_node_or_null("CapaMarcadores") as Node2D
	results.append("mapa_marcadores=" + str(marcadores != null and marcadores.get_child_count() >= 4))
	var perimetro := ow.get_node_or_null("Perimetro") as StaticBody2D
	results.append("mapa_perimetro=" + str(perimetro != null and perimetro.get_child_count() == 4))
	ow.queue_free()
	await get_tree().process_frame

	for line: String in results:
		print("TEST: ", line)
	print("TEST_DONE")
	get_tree().quit()
