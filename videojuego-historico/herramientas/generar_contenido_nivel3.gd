extends SceneTree
## Genera los recursos del Nivel 3 (Alhóndiga de Granaditas, 1810): materiales
## de la tradición del Pípila y los diálogos del asalto.
##
##   godot --headless --path <proyecto> --script res://herramientas/generar_contenido_nivel3.gd

const RUTA_ITEMS := "res://datos/objetos/nivel3"
const RUTA_DLG := "res://datos/dialogos/nivel3"

const ITEMS: Array[Dictionary] = [
	{
		"id": &"losa_piedra",
		"nombre": "Losa de piedra",
		"texto":
		(
			"Una losa plana de cantera: la tradición dice que el Pípila"
			+ " la usó como escudo en la espalda."
		),
	},
	{
		"id": &"brea",
		"nombre": "Brea",
		"texto": "Pegajosa y oscura. Sirve para pegar el fuego a la puerta de la Alhóndiga.",
	},
	{
		"id": &"tea",
		"nombre": "Tea sin encender",
		"texto": "Un manojo de trapos con brea. Hay que encenderlo en el fogón.",
	},
	{
		"id": &"tea_encendida",
		"nombre": "Tea encendida",
		"texto": "Arde despacio y no se apaga con el viento de la cuesta.",
	},
]


func _init() -> void:
	for ruta: String in [RUTA_ITEMS, RUTA_DLG]:
		DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(ruta))
	for datos: Dictionary in ITEMS:
		var item := Item.new()
		item.id = datos["id"]
		item.display_name = datos["nombre"]
		item.description = datos["texto"]
		item.grid_size = Vector2i(1, 1)
		item.valid_for = [&"material_nivel3"]
		# Icono de herramientas/generar_arte_provisional.gd (null si todavía no existe).
		item.icon = ArteGenerado.icono(item.id)
		_guardar(item, RUTA_ITEMS + "/" + String(datos["id"]) + ".tres")

	_guardar_dialogo(
		"pipila_intro",
		"El Pípila",
		[
			"Dicen que soy barretero y que la puerta no aguantará… si me cubren la espalda.",
			"Tráeme una losa para la espalda, brea para la puerta y una tea encendida.",
			"Cubre la cuesta mientras subo: la trinchera y el agua sirven; el saboteador, no.",
		]
	)
	_guardar_dialogo(
		"pipila_sin_materiales",
		"El Pípila",
		[
			"Todavía no tengo lo que necesito: losa, brea y tea encendida.",
		]
	)
	_guardar_dialogo(
		"pipila_listo",
		"El Pípila",
		[
			"Con esto me cubro. ¡Quédate atrás y cúbreme la espalda!",
		]
	)
	_guardar_dialogo(
		"hidalgo_contexto",
		"Miguel Hidalgo",
		[
			(
				"La Alhóndiga es un granero, no un fuerte. Pero Riaño se encerró"
				+ " ahí con los españoles de la ciudad para resistir."
			),
			(
				"Le escribí a Riaño: que los españoles reunidos ahí se rindan como"
				+ " prisioneros o se declaren enemigos. Si no aceptan, habrá que entrar."
			),
		]
	)
	_guardar_dialogo(
		"barretero_ayuda",
		"El barretero",
		[
			"¿Sin palanca? Yo te ayudo con la losa; conozco la cantera mejor que nadie.",
		]
	)
	_guardar_dialogo(
		"aguador",
		"El aguador",
		[
			"Lleva esta cubeta al pozo y llénala. Con agua se apagan las chispas del saboteador.",
		]
	)
	_guardar_dialogo(
		"tendero",
		"El tendero",
		[
			"La brea está en el barril. Y si buscas la tea, ya sabes: el fuego está en el fogón.",
		]
	)
	_guardar_dialogo(
		"saboteador",
		"El saboteador",
		[
			"¡Ni un paso más! Esta puerta no se quema en esta guerra.",
			"Con mi extintor apago sus teas y bloqueo al barretero.",
		]
	)
	_guardar_dialogo(
		"derrota_agua",
		"El Pípila",
		[
			"¡El agua no protege de las balas! Necesito una losa en la espalda.",
		]
	)
	_guardar_dialogo(
		"derrota_losa",
		"El narrador",
		[
			(
				"La tradición cuenta que el Pípila usó una losa sobre la espalda"
				+ " para llegar a la puerta… y que no lo logró sin ella."
			),
		]
	)
	_guardar_dialogo(
		"derrota_tiempo",
		"El narrador",
		[
			"El asalto se prolongó demasiado. La Alhóndiga siguió cerrada y la ciudad pagó el precio.",
		]
	)
	_guardar_dialogo(
		"victoria",
		"El narrador",
		[
			"La puerta arde y los insurgentes entran. El saboteador regresa a su guerra.",
			(
				"Guanajuato cae ese día; después vendrán el saqueo y las represalias,"
				+ " que la historia no oculta."
			),
		]
	)
	print("CONTENIDO_NIVEL3_OK")
	quit()


func _guardar_dialogo(nombre: String, hablante: String, textos: Array) -> void:
	var dialogo := Dialogue.new()
	dialogo.npc_name = hablante
	for texto: String in textos:
		var linea := DialogueLine.new()
		linea.text = texto
		dialogo.lines.append(linea)
	_guardar(dialogo, RUTA_DLG + "/" + nombre + ".tres")


func _guardar(recurso: Resource, ruta: String) -> void:
	var error := ResourceSaver.save(recurso, ruta)
	if error != OK:
		push_error("No se pudo guardar " + ruta)
	else:
		print("guardado ", ruta)
