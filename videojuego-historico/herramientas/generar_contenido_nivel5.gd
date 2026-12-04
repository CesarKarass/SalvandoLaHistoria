extends SceneTree
## Genera los recursos del Nivel 5 (La Convergencia Temporal) y de los
## créditos: diálogos, las tres reliquias (debates de repaso), sus objetos y
## el texto de la pantalla de créditos. Cada dato histórico de las reliquias
## está en docs/fuentes_historicas.md.
##
##   godot --headless --path <proyecto> --script res://herramientas/generar_contenido_nivel5.gd

const RUTA_ITEMS := "res://datos/objetos/nivel5"
const RUTA_DLG := "res://datos/dialogos/nivel5"
const RUTA_DEBATES := "res://datos/debates"
const RUTA_CREDITOS := "res://datos/interfaz/creditos.tres"

const RELIQUIAS: Array[Dictionary] = [
	{
		"id": &"reliquia_independencia",
		"nombre": "Reliquia de la Independencia",
		"texto": "Guarda el orden de 1810: la conspiración, el Grito, Granaditas y la captura.",
		"color": Color("#3f7d4e"),
	},
	{
		"id": &"reliquia_reforma",
		"nombre": "Reliquia de la Reforma",
		"texto": "Guarda los artículos de la Constitución de 1857.",
		"color": Color("#8a6a2f"),
	},
	{
		"id": &"reliquia_anomalias",
		"nombre": "Reliquia de las anomalías",
		"texto": "Guarda a cada intruso en su época.",
		"color": Color("#6a4c8c"),
	},
]


func _init() -> void:
	for ruta: String in [RUTA_ITEMS, RUTA_DLG, RUTA_DEBATES, "res://datos/interfaz"]:
		DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(ruta))
	_guardar_objetos()
	_guardar_dialogos()
	_guardar_reliquia_independencia()
	_guardar_reliquia_reforma()
	_guardar_reliquia_anomalias()
	_guardar_creditos()
	print("CONTENIDO_NIVEL5_OK")
	quit()


func _guardar_objetos() -> void:
	for datos: Dictionary in RELIQUIAS:
		var item := Item.new()
		item.id = datos["id"]
		item.display_name = datos["nombre"]
		item.description = datos["texto"]
		item.valid_for = [&"portal_nivel5"]
		# Icono de herramientas/generar_arte_provisional.gd (null si todavía no existe).
		item.icon = ArteGenerado.icono(item.id)
		item.grid_color = datos["color"]
		_guardar(item, RUTA_ITEMS + "/" + String(datos["id"]) + ".tres")


func _guardar_dialogos() -> void:
	_guardar_dialogo(
		"intro",
		"El narrador",
		[
			"La Plaza de la Convergencia: aquí chocan las cuatro épocas que salvaste.",
			(
				"Los fuegos dañan la plaza. La cubeta los apaga, la pala los contiene"
				+ " y el martillo repara las barricadas."
			),
			"Resuelve las tres reliquias de las esquinas y llévalas a la fuente-portal.",
		]
	)
	_guardar_dialogo(
		"aliado_hidalgo",
		"Miguel Hidalgo",
		["Llamaré a los vecinos: en este cuadrante el fuego se propagará más despacio."]
	)
	_guardar_dialogo(
		"aliado_juarez",
		"Benito Juárez",
		["Mientras haya ley habrá orden: las barricadas se irán reparando solas."]
	)
	_guardar_dialogo(
		"aliado_pipila",
		"El Pípila",
		["Traigo mi losa: el primer fuego que aparezca no le hará daño a la plaza."]
	)
	_guardar_dialogo(
		"aliado_jesus_garcia",
		"Jesús García",
		["Conozco el fuego de cerca: lo voy a retrasar para que tengas más tiempo."]
	)
	_guardar_dialogo(
		"portal_incompleto",
		"La fuente-portal",
		["La fuente necesita las tres reliquias para abrir el regreso."]
	)
	_guardar_dialogo(
		"gran_cierre",
		"El narrador",
		[
			"Las tres reliquias encajan en la fuente y la plaza se queda en silencio.",
			"Cada héroe regresa a su época, y cada intruso a la suya.",
			"La historia vuelve a su lugar. Gracias por salvarla.",
		]
	)
	_guardar_dialogo(
		"derrota",
		"El narrador",
		[
			"Los fuegos consumieron la plaza.",
			(
				"Recuerda: la cubeta apaga (y se llena en la fuente), la pala contiene"
				+ " y el martillo repara. Las reliquias que ya tienes se quedan contigo."
			),
		]
	)


## Reliquia 1: ordenar los sucesos de 1810-1811.
func _guardar_reliquia_independencia() -> void:
	var debate := DebateHistorico.new()
	debate.hablante = "Reliquia de la Independencia"
	debate.rondas = [
		_ronda(
			"Ordena los sucesos. ¿Qué pasó primero?",
			[
				"Se descubrió la conspiración de Querétaro.",
				"El Grito de Dolores.",
				"La toma de la Alhóndiga de Granaditas.",
			],
			0,
			[
				(
					"Sí: la denunciaron el 9 y 10 de septiembre de 1810,"
					+ " y por eso se adelantó el levantamiento."
				),
				"Todavía no: el Grito se adelantó porque antes descubrieron la conspiración.",
				"Eso fue después, el 28 de septiembre de 1810.",
			],
			false,
		),
		_ronda(
			"¿Y qué siguió?",
			[
				"La toma de la Alhóndiga de Granaditas.",
				"El Grito de Dolores, la madrugada del 16 de septiembre de 1810.",
				"La captura de Hidalgo.",
			],
			1,
			[
				"Falta un paso antes: el Grito.",
				"Correcto: el levantamiento empezó en Dolores la madrugada del 16 de septiembre.",
				"Eso fue hasta 1811.",
			],
			false,
		),
		_ronda(
			"Después del Grito, ¿qué vino?",
			[
				"La captura de Hidalgo.",
				"La conspiración de Querétaro.",
				"La toma de la Alhóndiga de Granaditas, el 28 de septiembre.",
			],
			2,
			[
				"Todavía no: la captura fue hasta marzo de 1811.",
				"La conspiración fue antes del Grito.",
				"Así es: los insurgentes tomaron Guanajuato doce días después del Grito.",
			],
			true,
		),
		_ronda(
			"¿Con qué termina esta primera etapa?",
			[
				(
					"Con la captura de Hidalgo, Allende, Aldama y Jiménez"
					+ " en Acatita de Baján, en marzo de 1811."
				),
				"Con la Constitución de 1857.",
				"Con el Grito de Dolores.",
			],
			0,
			[
				"Correcto: los aprehendieron en Acatita de Baján, Coahuila, en marzo de 1811.",
				"Eso es otra época: la Reforma, más de 40 años después.",
				"No: el Grito fue el principio, no el final.",
			],
			false,
		),
	]
	_guardar(debate, RUTA_DEBATES + "/nivel5_reliquia_independencia.tres")


## Reliquia 2: emparejar artículos de la Constitución de 1857 con su tema.
func _guardar_reliquia_reforma() -> void:
	var debate := DebateHistorico.new()
	debate.hablante = "Reliquia de la Reforma"
	debate.rondas = [
		_ronda(
			"¿De qué trata el artículo 1.º de la Constitución de 1857?",
			[
				"De los derechos del hombre, base de las instituciones sociales.",
				"De la libertad de imprenta.",
				"De la forma de gobierno.",
			],
			0,
			[
				"Correcto: los derechos del hombre son la base y el objeto de las instituciones.",
				"Ése es el artículo 7.º.",
				"Ése es el artículo 40.",
			],
			false,
		),
		_ronda(
			"¿Y el artículo 7.º?",
			[
				"De los tribunales especiales.",
				"De la libertad de escribir y publicar.",
				"De la soberanía del pueblo.",
			],
			1,
			[
				"Ése es el artículo 13.",
				"Correcto: declara inviolable la libertad de escribir y publicar.",
				"Ése es el artículo 39.",
			],
			false,
		),
		_ronda(
			"¿Qué dice el artículo 13?",
			[
				"Que la soberanía reside en el pueblo.",
				"Que hay libertad de imprenta.",
				"Que nadie puede ser juzgado por leyes privativas ni por tribunales especiales.",
			],
			2,
			[
				"Ése es el artículo 39.",
				"Ése es el artículo 7.º.",
				"Correcto: la ley tiene que ser igual para todos.",
			],
			true,
		),
		_ronda(
			"¿Y el artículo 39?",
			[
				"Que la soberanía nacional reside esencial y originariamente en el pueblo.",
				"Que México es un imperio.",
				"Que toda ley necesita el sello del rey.",
			],
			0,
			[
				"Correcto: todo poder público viene del pueblo.",
				"No: el artículo 40 dice que México es una república.",
				"Ése era el argumento del oidor: en 1857 ya no hay rey.",
			],
			false,
		),
	]
	_guardar(debate, RUTA_DEBATES + "/nivel5_reliquia_reforma.tres")


## Reliquia 3: devolver a cada anomalía a su época (repaso de los niveles).
func _guardar_reliquia_anomalias() -> void:
	var debate := DebateHistorico.new()
	debate.hablante = "Reliquia de las anomalías"
	debate.rondas = [
		_ronda(
			"Pancho Villa apareció en Dolores en 1810. ¿A qué época pertenece?",
			[
				"A la Independencia, en 1810.",
				"A la Revolución, que empezó en 1910: él nació en 1878.",
				"A la Reforma, en 1857.",
			],
			1,
			[
				"No: en 1810 Villa todavía no había nacido.",
				"Correcto: regresa a la Revolución.",
				"No: en 1857 Villa todavía no había nacido.",
			],
			false,
		),
		_ronda(
			"El oidor con cédulas reales llegó al Congreso de 1857. ¿De dónde viene?",
			[
				"Del virreinato, que terminó con la independencia en 1821.",
				"De la Revolución.",
				"De Nacozari.",
			],
			0,
			[
				"Correcto: en 1857 ya no había rey que sancionara las leyes.",
				"No: los oidores eran jueces del virreinato.",
				"No: los oidores eran jueces del virreinato.",
			],
			false,
		),
		_ronda(
			"Jesús García alejó del pueblo un tren cargado de dinamita. ¿Dónde y cuándo?",
			[
				"En Guanajuato, en 1810.",
				"En la Ciudad de México, en 1857.",
				"En Nacozari, Sonora, en 1907."
			],
			2,
			[
				"No: Guanajuato fue el Nivel 3, en 1810.",
				"No: en 1857 fue la jura de la Constitución.",
				"Correcto: Nacozari, Sonora, 1907.",
			],
			true,
		),
		_ronda(
			"El saboteador de Granaditas traía casco y extintor. ¿Eran de 1810?",
			[
				"Sí, eran comunes en 1810.",
				"No: son de otra época; por eso era una anomalía.",
				"Sí, los usaba el Pípila.",
			],
			1,
			[
				"No: nadie en Guanajuato tenía un extintor en 1810.",
				"Correcto: regresó a su guerra.",
				"No: la tradición del Pípila habla de una losa y una tea, no de un extintor.",
			],
			false,
		),
	]
	_guardar(debate, RUTA_DEBATES + "/nivel5_reliquia_anomalias.tres")


func _guardar_creditos() -> void:
	var creditos := DatosCreditos.new()
	creditos.lineas = [
		"# Salvando la Historia",
		"Videojuego educativo de historia de México",
		"",
		"# Equipo",
		"AlanGandD",
		"CesarKarass",
		"Yami678",
		"",
		"# Arte de terceros (CC0)",
		"Kenney (kenney.nl):",
		"Roguelike/RPG pack, Roguelike Indoors, Tiny Town y Tiny Dungeon",
		"",
		"# Fuentes históricas",
		"INAH, SEDENA, UNAM, Archivo General del Gobierno de Guanajuato,",
		"Memoria Política de México y otras",
		"(lista completa en docs/fuentes_historicas.md)",
		"",
		"# Hecho con",
		"Godot Engine 4.7 (licencia MIT, godotengine.org)",
		"",
		"# Gracias por jugar",
	]
	_guardar(creditos, RUTA_CREDITOS)


func _guardar_dialogo(nombre: String, hablante: String, textos: Array) -> void:
	var dialogo := Dialogue.new()
	dialogo.npc_name = hablante
	for texto: String in textos:
		var linea := DialogueLine.new()
		linea.text = texto
		dialogo.lines.append(linea)
	_guardar(dialogo, RUTA_DLG + "/" + nombre + ".tres")


func _ronda(
	pregunta: String,
	opciones: Array,
	correcta: int,
	reacciones: Array,
	clave: bool,
) -> RondaDebate:
	var ronda := RondaDebate.new()
	ronda.pregunta = pregunta
	for o: String in opciones:
		ronda.opciones.append(o)
	ronda.correcta = correcta
	for r: String in reacciones:
		ronda.reacciones.append(r)
	ronda.clave = clave
	return ronda


func _guardar(recurso: Resource, ruta: String) -> void:
	var error := ResourceSaver.save(recurso, ruta)
	if error != OK:
		push_error("No se pudo guardar " + ruta)
	else:
		print("guardado ", ruta)
