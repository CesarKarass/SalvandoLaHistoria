extends Node2D
## Test funcional del Nivel 3 (plan maestro, sección 6.3): Alhóndiga de Granaditas.
##
## Comprueba:
##   - La cantera necesita palanca; el barretero es el respaldo.
##   - La tea sólo se enciende en el fogón y con la tea seleccionada.
##   - Sin los 3 materiales el Pípila no sube; con ellos sí.
##   - Un objeto incorrecto (cubeta) provoca derrota.
##   - Si el Pípila cae, derrota; si llega, victoria y bandera.
## Ejecuta: godot --headless --path <proyecto> res://pruebas/prueba_nivel4_alhondiga_rutas.tscn

const ESCENA := (
	"res://escenas/niveles/nivel_04_alhondiga_granaditas/" + "nivel_04_alhondiga_granaditas.tscn"
)
const RUTA_MATERIALES := "res://datos/objetos/nivel3/"

var _resultados: PackedStringArray = []


func _ready() -> void:
	_run()


func _esperar(frames: int = 2) -> void:
	for i: int in frames:
		await get_tree().process_frame


func _limpiar_dialogos() -> void:
	var guard: int = 0
	while DialogueManager.state != DialogueManager.State.IDLE and guard < 8:
		DialogueManager.close_now()
		await get_tree().process_frame
		guard += 1
	await get_tree().process_frame


func _nueva_instancia() -> NivelAlhondiga1810:
	GameManager.reset_progress()
	Inventory.clear()
	var nivel: NivelAlhondiga1810 = (
		(load(ESCENA) as PackedScene).instantiate() as NivelAlhondiga1810
	)
	add_child(nivel)
	return nivel


func _dar(id: StringName, qty: int = 1) -> void:
	var ruta := RUTA_MATERIALES + String(id) + ".tres"
	if not ResourceLoader.exists(ruta):
		ruta = "res://datos/objetos/" + String(id) + ".tres"
	var item := load(ruta) as Item
	for i: int in qty:
		Inventory.add_item(item, 1)


func _seleccionar(id: StringName) -> void:
	for i: int in Inventory.items.size():
		var dato: Dictionary = Inventory.items[i]
		var item := dato["item"] as Item
		if item != null and item.id == id:
			Inventory.select(i)
			return


func _ok(nombre: String, valor: bool) -> void:
	_resultados.append("TEST: " + nombre + "=" + ("true" if valor else "false"))


func _run() -> void:
	# --- Estructura del mapa ---
	var nivel := _nueva_instancia()
	await _esperar(3)
	_ok("puntos_clave", (nivel.get_node_or_null("PuntosClave") as Node) != null)
	_ok("jugador", (nivel.get_node_or_null("CapaObjetos/Jugador") as Node) != null)
	var claves := nivel.get_node_or_null("PuntosClave") as Node
	_ok("puntos_clave_cantidad", claves != null and claves.get_child_count() >= 12)
	_ok("pipila_existe", nivel.pipila != null)
	_ok("zonas_fuego", nivel.zona_oeste != null and nivel.zona_este != null)

	# --- Cantera: sin palanca no hay losa; con palanca sí ---
	nivel = _nueva_instancia()
	await _esperar(2)
	nivel._on_cantera()
	_ok("cantera_sin_palanca", not Inventory.has_item(&"losa_piedra"))
	_dar(&"palanca")
	nivel._on_cantera()
	_ok("cantera_con_palanca", Inventory.has_item(&"losa_piedra"))
	await _limpiar_dialogos()

	# --- Barretero: respaldo si no hay losa ---
	nivel = _nueva_instancia()
	await _esperar(2)
	nivel._on_barretero()
	_ok("barretero_da_losa", Inventory.has_item(&"losa_piedra"))
	await _limpiar_dialogos()

	# --- Fogón: sólo enciende la tea seleccionada ---
	nivel = _nueva_instancia()
	await _esperar(2)
	_dar(&"losa_piedra")
	_dar(&"tea")
	_seleccionar(&"losa_piedra")
	nivel._on_fogon()
	_ok("fogon_sin_seleccion", not Inventory.has_item(&"tea_encendida"))
	_seleccionar(&"tea")
	nivel._on_fogon()
	_ok("fogon_con_tea", Inventory.has_item(&"tea_encendida"))
	await _limpiar_dialogos()

	# --- Entrega incompleta ---
	nivel = _nueva_instancia()
	await _esperar(2)
	_dar(&"losa_piedra")
	_dar(&"tea_encendida")
	_ok("materiales_incompletos", not nivel.tiene_materiales())
	nivel._on_pipila()
	await _esperar(2)
	_ok("no_avanza_sin_materiales", not nivel.materiales_entregados)
	await _limpiar_dialogos()

	# --- Entrega completa (simulada, sin diálogo) ---
	nivel = _nueva_instancia()
	await _esperar(2)
	_dar(&"losa_piedra")
	_dar(&"brea")
	_dar(&"tea_encendida")
	_ok("materiales_completos", nivel.tiene_materiales())
	nivel.simular_entrega()
	await _esperar(2)
	_ok("entrega_completa", nivel.materiales_entregados)
	_ok("se_consumen_materiales", not Inventory.has_item(&"losa_piedra"))

	# --- Trinchera cubre la zona oeste ---
	_dar(&"pala")
	nivel._on_trinchera()
	_ok("trinchera_cubre", nivel.zona_oeste.cubierta)

	# --- Derrota por objeto incorrecto ---
	nivel = _nueva_instancia()
	await _esperar(2)
	_dar(&"cubeta_agua")
	_seleccionar(&"cubeta_agua")
	nivel._on_pipila()
	await _esperar(2)
	_ok("derrota_por_agua", not nivel.is_active)
	await _limpiar_dialogos()

	# --- Derrota si el Pípila cae ---
	nivel = _nueva_instancia()
	await _esperar(2)
	nivel._al_caer_pipila()
	await _esperar(2)
	_ok("derrota_por_losa", not nivel.is_active)

	# --- Victoria ---
	nivel = _nueva_instancia()
	await _esperar(2)
	_dar(&"losa_piedra")
	_dar(&"brea")
	_dar(&"tea_encendida")
	nivel.simular_entrega()
	nivel._al_llegar_pipila()
	await _esperar(2)
	_ok("victoria", nivel.completado())
	_ok("bandera_pipila", GameManager.get_flag(NivelAlhondiga1810.BANDERA_VICTORIA))

	for linea: String in _resultados:
		print(linea)
	var todos := true
	for linea: String in _resultados:
		if linea.ends_with("=false"):
			todos = false
	print("TEST_DONE=" + ("1" if todos else "0"))
	get_tree().quit()
