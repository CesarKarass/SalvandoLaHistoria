extends Node2D
## Prueba de desbloqueos del mapa general (plan maestro, paso 3).
## Comprueba que cada nivel se abra sólo con la bandera del anterior, que el
## mensaje de bloqueo exista y que cada ficha apunte a una escena y a un punto
## de aparición reales.
## Ejecuta: godot --headless --path <proyecto> res://pruebas/prueba_mapa_desbloqueos.tscn

const RUTA_FICHAS := "res://datos/mapa/fichas"


func _ready() -> void:
	_run()


func _cargar_fichas() -> Dictionary:
	var por_id: Dictionary = {}
	var dir := DirAccess.open(RUTA_FICHAS)
	if dir == null:
		return por_id
	for nombre: String in dir.get_files():
		if not nombre.ends_with(".tres"):
			continue
		var ficha := load(RUTA_FICHAS + "/" + nombre) as FichaMapa
		if ficha != null:
			por_id[ficha.nivel_id] = ficha
	return por_id


func _run() -> void:
	var results: Array[String] = []
	var fichas := _cargar_fichas()
	results.append("fichas=" + str(fichas.size()))
	results.append("tiene_bajio=" + str(fichas.has("region_bajio")))

	GameManager.reset_progress()
	results.append("n1_abierto=" + str(Desbloqueos.esta_desbloqueada(fichas.get("nivel_1"))))
	results.append("bajio_abierto=" + str(Desbloqueos.esta_desbloqueada(fichas.get("region_bajio"))))
	results.append("n2_cerrado=" + str(not Desbloqueos.esta_desbloqueada(fichas.get("nivel_2"))))
	results.append("n3_cerrado=" + str(not Desbloqueos.esta_desbloqueada(fichas.get("nivel_3"))))
	results.append("n4_cerrado=" + str(not Desbloqueos.esta_desbloqueada(fichas.get("nivel_4"))))
	results.append("n5_cerrado=" + str(not Desbloqueos.esta_desbloqueada(fichas.get("nivel_5"))))
	results.append("n2_con_motivo=" + str(not Desbloqueos.motivo(fichas.get("nivel_2")).is_empty()))

	# Tras el Nivel 1 se abre Nacozari, que es el Nivel 2 del recorrido.
	GameManager.set_flag("is_hidalgo_saved")
	results.append("n2_nacozari_abierto=" + str(Desbloqueos.esta_desbloqueada(fichas.get("nivel_2"))))
	results.append("n4_sigue_cerrado=" + str(not Desbloqueos.esta_desbloqueada(fichas.get("nivel_4"))))
	results.append("n3_sigue_cerrado=" + str(not Desbloqueos.esta_desbloqueada(fichas.get("nivel_3"))))

	# Al salvar Nacozari se abre el Congreso de 1857 (ficha nivel_4).
	GameManager.set_flag("is_nacozari_saved")
	results.append("n4_congreso_abierto=" + str(Desbloqueos.esta_desbloqueada(fichas.get("nivel_4"))))
	results.append("n3_sigue_cerrado=" + str(not Desbloqueos.esta_desbloqueada(fichas.get("nivel_3"))))

	# Al terminar el Congreso se abre la Alhóndiga (ficha nivel_3).
	GameManager.set_flag("is_juarez_constitution_done")
	results.append("n3_alhondiga_abierto=" + str(Desbloqueos.esta_desbloqueada(fichas.get("nivel_3"))))
	results.append("n5_sigue_cerrado=" + str(not Desbloqueos.esta_desbloqueada(fichas.get("nivel_5"))))

	GameManager.set_flag("is_pipila_saved")
	results.append("n5_abierto=" + str(Desbloqueos.esta_desbloqueada(fichas.get("nivel_5"))))

	# La tabla de requisitos del código debe coincidir con las fichas.
	var coincide: bool = true
	for nivel_id: String in Desbloqueos.REQUISITOS:
		var ficha: FichaMapa = fichas.get(nivel_id)
		if ficha == null or ficha.requisito != Desbloqueos.REQUISITOS[nivel_id]:
			coincide = false
	results.append("requisitos_coinciden=" + str(coincide))

	# Cada ficha lleva a una escena que existe y a un spawn real.
	for nivel_id: String in fichas:
		var ficha: FichaMapa = fichas[nivel_id]
		var escena_ok: bool = ResourceLoader.exists(ficha.escena)
		results.append("escena_" + nivel_id + "=" + str(escena_ok))
		if not escena_ok:
			continue
		var paquete := load(ficha.escena) as PackedScene
		if paquete == null:
			results.append("spawn_" + nivel_id + "=false")
			continue
		var instancia := paquete.instantiate()
		var spawn := instancia.get_node_or_null("PuntosDeAparicion/" + ficha.spawn_id)
		results.append("spawn_" + nivel_id + "=" + str(spawn != null))
		instancia.free()

	for linea: String in results:
		print("TEST: ", linea)
	print("TEST_DONE")
	get_tree().quit()
