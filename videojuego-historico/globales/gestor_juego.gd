extends Node
## GameManager — estado global del juego (autoload).
## Guarda banderas de progreso, el spawn pendiente, las herramientas únicas que
## el jugador ya obtuvo (regla de unicidad del plan maestro, sección 5) y la
## partida en disco (`user://partida.save`).

## Se emite la primera vez que el jugador obtiene una herramienta única.
## Los `SpawnHerramientaUnica` y las `MesaFabricacion` la escuchan para apagarse.
signal herramienta_registrada(id: StringName)

const RUTA_GUARDADO := "user://partida.save"
const VERSION_GUARDADO := 1

## Banderas de progreso (ej. "is_hidalgo_saved").
var flags: Dictionary = {}

## Identificador del spawn pendiente al cambiar de escena (Fase 3).
var pending_spawn: String = ""

## Herramientas únicas obtenidas alguna vez. Aunque se gasten, siguen aquí:
## así ningún nivel vuelve a ofrecer otra igual.
var collected_unique_tools: Array[StringName] = []

## true desde que el jugador empezó o retomó una partida en esta sesión. Así
## «Continuar» sigue con la partida en memoria (aunque todavía no tenga
## banderas) en vez de cargar del disco una partida vieja.
var partida_en_curso: bool = false


func set_flag(key: String, value: bool = true) -> void:
	flags[key] = value


func get_flag(key: String, default: bool = false) -> bool:
	return bool(flags.get(key, default))


func has_flag(key: String) -> bool:
	return flags.has(key)


func herramienta_obtenida(id: StringName) -> bool:
	return id in collected_unique_tools


func registrar_herramienta(id: StringName) -> void:
	if id == &"" or id in collected_unique_tools:
		return
	collected_unique_tools.append(id)
	herramienta_registrada.emit(id)


## Reinicia el progreso para una partida nueva.
func reset_progress() -> void:
	flags.clear()
	pending_spawn = ""
	collected_unique_tools.clear()


## «Nuevo juego»: progreso y maletín vacíos, y se borra el guardado anterior
## para que «Continuar» no lo reviva después.
func nueva_partida(ruta: String = RUTA_GUARDADO) -> void:
	reset_progress()
	Inventory.clear()
	borrar_partida(ruta)
	partida_en_curso = true


## «Continuar»: sigue la partida en memoria; si el juego se acaba de abrir,
## carga la del disco. Sin guardado válido empieza una partida vacía.
## Devuelve true si cargó una partida del disco.
func continuar_partida(ruta: String = RUTA_GUARDADO) -> bool:
	if partida_en_curso:
		return false
	var cargada := cargar(ruta)
	if not cargada:
		reset_progress()
		Inventory.clear()
	partida_en_curso = true
	return cargada


func borrar_partida(ruta: String = RUTA_GUARDADO) -> void:
	if FileAccess.file_exists(ruta):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(ruta))


## Guarda banderas, herramientas y maletín. Devuelve true si se escribió.
func guardar(ruta: String = RUTA_GUARDADO) -> bool:
	var archivo := ConfigFile.new()
	archivo.set_value("partida", "version", VERSION_GUARDADO)
	archivo.set_value("partida", "banderas", flags.duplicate())
	var herramientas: Array[String] = []
	for id: StringName in collected_unique_tools:
		herramientas.append(String(id))
	archivo.set_value("partida", "herramientas", herramientas)
	archivo.set_value("maletin", "objetos", Inventory.exportar())
	return archivo.save(ruta) == OK


## Carga la partida guardada. Si no existe o está dañada, no cambia nada.
func cargar(ruta: String = RUTA_GUARDADO) -> bool:
	var archivo := ConfigFile.new()
	if archivo.load(ruta) != OK:
		return false
	if int(archivo.get_value("partida", "version", 0)) != VERSION_GUARDADO:
		return false
	var banderas: Variant = archivo.get_value("partida", "banderas", {})
	var herramientas: Variant = archivo.get_value("partida", "herramientas", [])
	var objetos: Variant = archivo.get_value("maletin", "objetos", [])
	if not (banderas is Dictionary and herramientas is Array and objetos is Array):
		return false
	flags = (banderas as Dictionary).duplicate()
	collected_unique_tools.clear()
	for id: Variant in herramientas:
		collected_unique_tools.append(StringName(str(id)))
	pending_spawn = ""
	Inventory.importar(objetos as Array)
	return true


func hay_partida_guardada(ruta: String = RUTA_GUARDADO) -> bool:
	return FileAccess.file_exists(ruta)
