extends SceneTree
## Genera los recursos del Nivel 2 (Congreso de 1857): documentos, diálogos y
## el debate con el oidor. Es reproducible: se corre y se versionan los .tres.
##
##   godot --headless --path <proyecto> --script res://herramientas/generar_contenido_nivel2.gd

const RUTA_DOCS := "res://datos/objetos/nivel2"
const RUTA_DLG := "res://datos/dialogos/nivel2"
const RUTA_DEBATES := "res://datos/debates"

const DOCS: Array[Dictionary] = [
	{
		"id": &"doc_derechos",
		"nombre": "Artículo 1.º: derechos del hombre",
		"texto":
		(
			"«El pueblo mexicano reconoce que los derechos del "
			+ "hombre son la base y el objeto de las instituciones sociales.»"
		),
		"correcto": true,
	},
	{
		"id": &"doc_federal",
		"nombre": "Artículo 40: república federal",
		"texto":
		(
			"«Es voluntad del pueblo mexicano constituirse "
			+ "en una república representativa, democrática, federal…»"
		),
		"correcto": true,
	},
	{
		"id": &"doc_fueros",
		"nombre": "Artículo 13: sin fueros",
		"texto": "«Nadie puede ser juzgado por leyes privativas ni por tribunales especiales.»",
		"correcto": true,
	},
	{
		"id": &"doc_imprenta",
		"nombre": "Artículo 7.º: libertad de imprenta",
		"texto":
		"«Es inviolable la libertad de escribir y publicar escritos en cualquiera materia.»",
		"correcto": true,
	},
	{
		"id": &"doc_soberania",
		"nombre": "Artículo 39: soberanía popular",
		"texto": "«La soberanía nacional reside esencial y originariamente en el pueblo.»",
		"correcto": true,
	},
	{
		"id": &"doc_cedula_1760",
		"nombre": "Real Cédula de 1760",
		"texto": "«Toda ley de estos reinos requiere la sanción de Su Majestad Católica.»",
		"correcto": false,
	},
	{
		"id": &"doc_sello_real",
		"nombre": "Sello real de la Audiencia",
		"texto": "«Sin el sello real ningún acuerdo del Congreso tendrá valor.»",
		"correcto": false,
	},
	{
		"id": &"doc_nobleza",
		"nombre": "Título de nobleza hereditaria",
		"texto": "«Los títulos de Castilla se heredan y dan derecho a voz en el gobierno.»",
		"correcto": false,
	},
]


func _init() -> void:
	for ruta: String in [RUTA_DOCS, RUTA_DLG]:
		DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(ruta))
	for datos: Dictionary in DOCS:
		_guardar_item(datos)
	_guardar_dialogo(
		"gomez_farias",
		"Valentín Gómez Farías",
		[
			(
				"Joven, esta Constitución reconoce los derechos del "
				+ "hombre. No permitiremos que nadie nos impida jurarla."
			),
			(
				"Un oidor de la Real Audiencia levantó una barricada "
				+ "frente a la mesa y exige «obedecer a Su Majestad»."
			),
			(
				"Necesitamos abrir el paso. Consigue un martillo o una palanca en "
				+ "el taller, o desarma su argumento con los documentos del archivo."
			),
		]
	)
	_guardar_dialogo(
		"gomez_listo",
		"Valentín Gómez Farías",
		[
			"¡El paso está libre! Diputados, tomemos la mesa: hoy jura la Constitución.",
		]
	)
	_guardar_dialogo(
		"comonfort",
		"Ignacio Comonfort",
		[
			"Yo también quiero la Constitución… pero me preocupan los desórdenes que puedan venir.",
			(
				"Los documentos del archivo prueban lo que somos: una república. "
				+ "Llévalos a las columnas: «Ley de 1857» y «Fuera de época»."
			),
		]
	)
	_guardar_dialogo(
		"oidor_intro",
		"El oidor",
		[
			"¡Insolentes! Ninguna ley vale sin la sanción de Su Majestad Católica.",
			(
				"Si traen papeles de esa Constitución, los espero. "
				+ "Pero cada cédula real que presenten, la defenderé."
			),
		]
	)
	_guardar_dialogo(
		"oidor_sin_documentos",
		"El oidor",
		[
			"¿Vienen a debatir con las manos vacías? Ordenen los documentos del archivo primero.",
		]
	)
	_guardar_dialogo(
		"jura",
		"El Congreso",
		[
			(
				"«En el nombre de Dios y con la autoridad del pueblo mexicano…»: así empieza"
				+ " la Constitución de 1857, que hoy queda jurada."
			),
			(
				"Gómez Farías firma. Comonfort la expide. El oidor, "
				+ "sin cédulas que lo sostengan, se desvanece hacia 1760."
			),
			(
				"El Viajero lleva un ejemplar a Oaxaca. Años después, Juárez "
				+ "escribirá en sus Apuntes: «me apresuré a ponerla en práctica»."
			),
		]
	)
	_guardar_dialogo(
		"objeto_incorrecto",
		"Valentín Gómez Farías",
		[
			(
				"Eso no abre la barricada, joven. Prueba con un "
				+ "martillo, una palanca o con los documentos del archivo."
			),
		]
	)
	_guardar_debate()
	print("CONTENIDO_NIVEL2_OK")
	quit()


func _guardar_item(datos: Dictionary) -> void:
	var item := Item.new()
	item.id = datos["id"]
	item.display_name = datos["nombre"]
	item.description = datos["texto"]
	item.grid_size = Vector2i(1, 1)
	item.valid_for = [&"documento_nivel2"]
	# Icono de herramientas/generar_arte_provisional.gd (null si todavía no existe).
	item.icon = ArteGenerado.icono(item.id)
	if not datos["correcto"]:
		item.description += "\n\n(Fuera de época: el virreinato terminó en 1821.)"
	var ruta := RUTA_DOCS + "/" + String(datos["id"]) + ".tres"
	_guardar(item, ruta)


func _guardar_dialogo(nombre: String, hablante: String, textos: Array) -> void:
	var dialogo := Dialogue.new()
	dialogo.npc_name = hablante
	for texto: String in textos:
		var linea := DialogueLine.new()
		linea.text = texto
		dialogo.lines.append(linea)
	_guardar(dialogo, RUTA_DLG + "/" + nombre + ".tres")


func _guardar_debate() -> void:
	var debate := DebateHistorico.new()
	debate.hablante = "El oidor"
	debate.fallos_para_reiniciar = 2
	debate.rondas = [
		_ronda(
			"¿Con qué derecho juran una Constitución sin la sanción del Rey?",
			[
				"El virreinato terminó en 1821: en 1857 México es una república y no hay rey que sancione.",
				"Con el derecho que nos da la fuerza de las armas.",
				"Esperaremos a que el Rey autorice la Constitución.",
			],
			0,
			[
				"Exacto: la independencia se consumó en 1821. Ningún monarca gobierna México desde entonces.",
				"La fuerza no funda una ley; la Constitución se apoya en la soberanía del pueblo.",
				"El Rey no tiene autoridad en México desde 1821.",
			],
			false,
		),
		_ronda(
			"Esas cédulas de 1760 todavía rigen: toda ley necesita el sello real.",
			[
				"Las cédulas virreinales caducaron con el imperio; hoy manda la Constitución.",
				"Las cédulas se mantienen hasta que el Rey diga lo contrario.",
				"Da igual: el Congreso puede legislar sin fundamento.",
			],
			0,
			[
				(
					"Correcto: el orden virreinal terminó con la "
					+ "independencia. Las cédulas de 1760 no son ley vigente."
				),
				"No: no hay Rey que diga nada en México desde 1821.",
				"No es indiferente: la ley se funda en la soberanía del pueblo, no en la fuerza.",
			],
			true,
		),
		_ronda(
			"¿Y si el pueblo se equivoca al darse esa Constitución?",
			[
				"El pueblo es soberano y puede reformar su Constitución por los cauces que ella misma fija.",
				"Por eso conviene que un monarca ilustrado decida por él.",
				"El pueblo nunca se equivoca: no hace falta reformar nada.",
			],
			0,
			[
				(
					"Eso dice el artículo 39: la soberanía reside en el pueblo, "
					+ "y el artículo 127 dice cómo reformar la Constitución."
				),
				"Eso es precisamente lo que la Constitución de 1857 vino a terminar.",
				"La Constitución sí prevé reformas; la soberanía no significa infalibilidad.",
			],
			false,
		),
	]
	_guardar(debate, RUTA_DEBATES + "/nivel2_oidor.tres")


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
