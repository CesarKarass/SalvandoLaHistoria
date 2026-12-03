class_name DebateEnCurso
extends RefCounted
## Estado de una partida de debate: ronda actual, fallos seguidos y resultado.
## No sabe nada de la interfaz: el nivel arma el diálogo con `dialogo_ronda()`
## y le pasa la opción elegida con `responder()`.

enum Resultado { CORRECTA, FALLO, RETROCESO, REINICIO, GANADO }

var debate: DebateHistorico
var ronda: int = 0
var fallos_seguidos: int = 0
var ganado: bool = false


func _init(datos: DebateHistorico) -> void:
	debate = datos


func ronda_actual() -> RondaDebate:
	if ganado or ronda < 0 or ronda >= debate.rondas.size():
		return null
	return debate.rondas[ronda]


func responder(opcion: int) -> Resultado:
	var actual := ronda_actual()
	if actual == null:
		return Resultado.GANADO
	if opcion == actual.correcta:
		fallos_seguidos = 0
		ronda += 1
		if ronda >= debate.rondas.size():
			ganado = true
			return Resultado.GANADO
		return Resultado.CORRECTA
	fallos_seguidos += 1
	if fallos_seguidos >= debate.fallos_para_reiniciar:
		fallos_seguidos = 0
		ronda = 0
		return Resultado.REINICIO
	if actual.clave and ronda > 0:
		ronda -= 1
		return Resultado.RETROCESO
	return Resultado.FALLO


## Diálogo de la ronda actual: la pregunta con sus opciones y, tras elegir,
## la reacción de esa opción; después el diálogo termina.
func dialogo_ronda() -> Dialogue:
	var actual := ronda_actual()
	if actual == null:
		return null
	var dlg := Dialogue.new()
	dlg.npc_name = debate.hablante
	dlg.portrait = debate.retrato
	var pregunta := DialogueLine.new()
	pregunta.text = "(Ronda %d de %d) %s" % [ronda + 1, debate.rondas.size(), actual.pregunta]
	dlg.lines.append(pregunta)
	for i: int in actual.opciones.size():
		var opcion := DialogueChoice.new()
		opcion.text = actual.opciones[i]
		opcion.next_line = i + 1
		pregunta.choices.append(opcion)
		var reaccion := DialogueLine.new()
		reaccion.text = actual.reacciones[i] if i < actual.reacciones.size() else "..."
		reaccion.next_line = -2
		dlg.lines.append(reaccion)
	return dlg
