extends Node2D
## Pantalla de créditos: carga su texto, nombra cada asset de terceros que
## registra docs/creditos_assets.md (la regla pide que lo que se usa aparezca
## en el juego), sube sola y tiene botón para volver al menú.
## Ejecuta: godot --headless --path <proyecto> res://pruebas/prueba_creditos.tscn

const ESCENA := "res://escenas/interfaz/menus/creditos.tscn"
const REGISTRO := "res://../docs/creditos_assets.md"

var _r: Array[String] = []


func _ready() -> void:
	_run()


func _ok(nombre: String, valor: bool) -> void:
	_r.append("%s=%s" % [nombre, str(valor)])


## Nombres de los packs de la tabla «Registro» de docs/creditos_assets.md.
func _packs_registrados() -> Array[String]:
	var packs: Array[String] = []
	var texto := FileAccess.get_file_as_string(ProjectSettings.globalize_path(REGISTRO))
	var en_registro := false
	for linea: String in texto.split("\n"):
		if linea.begins_with("## "):
			en_registro = linea.strip_edges() == "## Registro"
			continue
		if not en_registro or not linea.begins_with("| ") or linea.begins_with("| Asset"):
			continue
		packs.append(linea.split("|")[1].strip_edges())
	return packs


func _run() -> void:
	var pantalla := (load(ESCENA) as PackedScene).instantiate() as PantallaCreditos
	add_child(pantalla)
	await get_tree().process_frame
	var lineas := pantalla.lineas()
	var todo := "\n".join(lineas)
	_ok("tiene_texto", lineas.size() > 5)
	_ok("tiene_titulo_equipo", "# Equipo" in lineas)
	var packs := _packs_registrados()
	_ok("registro_leido", packs.size() >= 4)
	var faltan: Array[String] = []
	for pack: String in packs:
		if not pack in todo:
			faltan.append(pack)
	_ok("todos_los_packs_en_creditos", faltan.is_empty())
	if not faltan.is_empty():
		_r.append("faltan=" + ", ".join(faltan))
	_ok("boton_volver", pantalla.find_child("BotonVolver", true, false) is Button)
	var lista := pantalla.find_child("Lista", true, false) as Control
	var y0 := lista.position.y
	for i: int in 5:
		await get_tree().process_frame
	_ok("texto_sube", lista.position.y < y0)
	pantalla.free()
	for linea: String in _r:
		print("TEST: ", linea)
	print("TEST_DONE")
	get_tree().quit()
