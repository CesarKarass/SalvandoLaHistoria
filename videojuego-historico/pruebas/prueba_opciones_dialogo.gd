extends Node2D
## Smoke test del sistema de diálogos con opciones múltiples:
## - estado CHOOSING y navegación de alternativas (quick_1..4)
## - 3 alternativas con su propia rama (salto con `next_line` y bucle)
## - alternativas usadas marcadas en gris al volver a mostrarlas
## - pausa del temporizador del evento mientras hay diálogo abierto
## Ejecuta: godot --headless --path <proyecto> res://pruebas/prueba_opciones_dialogo.tscn

func _ready() -> void:
	_run()

## ¿Hay una etiqueta VISIBLE con el texto de salida colgando de `nodo`,
## sin entrar en el panel `evitado` (la lista de alternativas)?
func _hay_salir_visible_fuera_de(nodo: Node, evitado: Node) -> bool:
	if nodo == evitado:
		return false
	if nodo is Label and (nodo as Label).is_visible_in_tree() \
			and (nodo as Label).text == DialogueBox.TEXTO_SALIR:
		return true
	for hijo in nodo.get_children():
		if _hay_salir_visible_fuera_de(hijo, evitado):
			return true
	return false

func _tap(action: String) -> void:
	# Alinea el press con el inicio de un frame (si se presiona justo después
	# de un `create_timer`, el borde just_pressed no lo llegaría a ver _process).
	await get_tree().process_frame
	Input.action_press(action)
	await get_tree().process_frame
	await get_tree().process_frame
	Input.action_release(action)
	await get_tree().process_frame
	await get_tree().process_frame

## Abre el diálogo y espera a que el frame de guardia (`_start_frame`) pase.
func _start_dialogue(dlg: Dialogue) -> void:
	DialogueManager.start(dlg)
	await get_tree().process_frame
	await get_tree().process_frame

## Completa el tecleo de la línea actual (si hace falta) y avanza a la
## siguiente. Con el efecto máquina de escribir hacen falta hasta dos pulsaciones.
func _avanzar_linea() -> void:
	var guard: int = 0
	while DialogueManager.state == DialogueManager.State.TYPING and guard < 8:
		await _tap("confirm")
		guard += 1
	if DialogueManager.state == DialogueManager.State.WAITING:
		await _tap("confirm")


## Avanza completando tecleos hasta cerrar el diálogo.
func _avanzar_hasta_fin() -> void:
	var guard: int = 0
	while DialogueManager.state != DialogueManager.State.IDLE and guard < 20:
		await _tap("confirm")
		guard += 1


## Lleva el diálogo hasta la línea con alternativas (líneas 0, 1 y 2).
## Con el efecto máquina de escribir cada línea necesita una pulsación para
## completar el tecleo y otra para avanzar, así que se pulsa hasta llegar a
## CHOOSING (la línea 2 entra sola al terminar).
func _reach_choices() -> void:
	var guard: int = 0
	while DialogueManager.state != DialogueManager.State.CHOOSING and guard < 16:
		await _tap("confirm")
		guard += 1

func _run() -> void:
	var results: Array[String] = []

	# --- 1) Recurso del Nivel 1: 6 líneas y 3 alternativas en la línea 2 ---
	var dlg: Dialogue = load("res://datos/dialogos/hidalgo_nivel1_opciones.tres")
	results.append("lineas=" + str(dlg.lines.size()))
	results.append("alternativas=" + str(dlg.lines[2].choices.size()))

	# --- 2) Rama correcta: quick_1 (bolsa) → línea 3 → fin ---
	await _start_dialogue(dlg)
	var box := DialogueManager._box
	var tam_caja := box._bg.size
	await _reach_choices()
	results.append("eligiendo=" + str(DialogueManager.state == DialogueManager.State.CHOOSING))
	results.append("panel_en_bocadillo=" + str(box._choices_box.get_parent() == box._bg))
	results.append("panel_visible=" + str(box._choices_box.visible))
	# Sin enumeración: cada alternativa se muestra SOLO con su texto
	# (sin "1.", "2.", "3." delante) y "Gracias, nos vemos" cierra la lista
	# como una alternativa más.
	var sin_numeros := true
	var n_reales := dlg.lines[2].choices.size()
	for i: int in box._choice_labels.size():
		if not box._choice_labels[i].visible:
			continue
		if i < n_reales:
			if box._choice_labels[i].text != dlg.lines[2].choices[i].text:
				sin_numeros = false
		elif box._choice_labels[i].text != DialogueBox.TEXTO_SALIR:
			sin_numeros = false
	results.append("sin_numeros=" + str(sin_numeros))
	# La opción de salida está en la lista y NO existe ninguna etiqueta de
	# salida fuera del panel de alternativas (antes había una franja inferior).
	var sin_salir_fuera := true
	for nodo in box.get_children():
		if _hay_salir_visible_fuera_de(nodo, box._choices_box):
			sin_salir_fuera = false
	results.append("salir_en_lista=" + str(box._salir_index == n_reales))
	results.append("sin_salir_en_franja=" + str(sin_salir_fuera))
	# Misma forma del cuadro con o sin alternativas: el tamaño no cambia y
	# solo se ven las opciones.
	results.append("texto_oculto=" + str(not box._text_label.visible))
	results.append("misma_forma=" + str(box._bg.size == tam_caja and box._bg.size.y > 0.0))
	await _tap("quick_1")
	results.append("texto_visible_tras_elegir=" + str(box._text_label.visible))
	results.append("rama_correcta_linea=" + str(DialogueManager._line_index))
	results.append("bandera_bolsa=" + str(GameManager.get_flag("consejo_bolsa")))
	results.append("bandera_hidalgo=" + str(GameManager.get_flag("met_hidalgo")))
	results.append("usada_bolsa=" + str(DialogueManager._used_choices.has(dlg.resource_path + ":2:0")))
	# Línea 3 (respuesta correcta): avanzar (next_line = -2 → fin).
	await _avanzar_hasta_fin()
	results.append("estado_final=" + str(DialogueManager.state == DialogueManager.State.IDLE))

	# --- 3) Rama incorrecta: quick_3 (discurso) → línea 5 → vuelve a la pregunta ---
	await _start_dialogue(dlg)
	await _reach_choices()
	await _tap("quick_3")
	results.append("rama_incorrecta_linea=" + str(DialogueManager._line_index))
	results.append("bandera_discurso=" + str(GameManager.get_flag("consejo_discurso")))
	# Línea 5 (rebuke): avanzar → next_line = 1 (vuelve a preguntar).
	await _avanzar_linea()
	results.append("vuelve_a_pregunta=" + str(DialogueManager._line_index))
	# Vuelve a mostrar las alternativas: las ya usadas deben quedar en gris.
	await _reach_choices()   # línea 1 → 2 (alternativas)
	results.append("re_eligiendo=" + str(DialogueManager.state == DialogueManager.State.CHOOSING))
	var used: Array[bool] = DialogueManager._box._choice_used
	results.append("gris_bolsa=" + str(used.size() > 0 and used[0]))
	results.append("gris_mapa_falsa=" + str(used.size() > 1 and not used[1]))
	results.append("gris_discurso=" + str(used.size() > 2 and used[2]))
	# Eligimos la opción 1 (ya usada → gris) y la respuesta cierra el diálogo.
	await _tap("quick_1")
	await _avanzar_hasta_fin()
	results.append("estado_cerrado=" + str(DialogueManager.state == DialogueManager.State.IDLE))

	# --- 4) El temporizador del evento se pausa mientras hay diálogo ---
	# El Nivel 1 juega sin reloj (use_timer = false); aquí se enciende sólo para
	# probar la pausa, que sigue sirviendo a los niveles que sí lo usan.
	var e1: Event1 = load("res://escenas/niveles/nivel_01_plaza_dolores/nivel_01_plaza_dolores.tscn").instantiate()
	e1.use_timer = true
	add_child(e1)
	await get_tree().process_frame
	var t0: float = e1.time_remaining
	await _start_dialogue(dlg)
	await get_tree().create_timer(0.5).timeout
	results.append("pausado=" + str(e1.time_remaining == t0))
	# Termina el diálogo (avanzar a las alternativas, elegir quick_1 y cerrar).
	await _reach_choices()
	await _tap("quick_1")
	await _avanzar_hasta_fin()
	await get_tree().create_timer(0.4).timeout
	results.append("reanudado=" + str(e1.time_remaining < t0))
	results.append("tiempo_restante=" + str(snappedf(e1.time_remaining, 0.1)))
	e1.free()

	for line: String in results:
		print("TEST: ", line)
	print("TEST_DONE")
	get_tree().quit()
