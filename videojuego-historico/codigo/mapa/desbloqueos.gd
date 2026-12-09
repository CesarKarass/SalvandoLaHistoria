class_name Desbloqueos
extends RefCounted
## Reglas de desbloqueo de los destinos del mapa general (plan maestro, paso 3).
##
## Cada nivel se abre cuando el anterior quedó resuelto. La bandera la pone el
## propio nivel al cerrar su conflicto (GameManager.set_flag). El Nivel 1 y la
## región del Bajío están siempre abiertos.

## Bandera que hay que tener para abrir cada nivel.
##
## Desde dic-2026 el recorrido narrativo es:
##   Nivel 1 Plaza de Dolores (1810)
##   Nivel 2 Nacozari de 1907 (la locomotora en llamas)
##   Nivel 3 Congreso de 1857
##   Nivel 4 Alhóndiga de Granaditas (1810)
##   Nivel 5 La Convergencia
## Los `nivel_id`/rutas conservan su numeración histórica (nivel_04_nacozari,
## nivel_02_congreso_1857, ...) para no romper escenas, pruebas ni guardados:
## manda la cadena de banderas, no el nombre del archivo.
const REQUISITOS := {
	"nivel_4": "is_hidalgo_saved",          # Nacozari es el segundo destino
	"nivel_2": "is_nacozari_saved",         # Congreso de 1857, tercero
	"nivel_3": "is_juarez_constitution_done",  # Alhóndiga, cuarto
	"nivel_5": "is_pipila_saved",           # Convergencia, cierre
}

## Orden real del recorrido (para el HUD, el mapa y las fichas).
const ORDEN := ["nivel_1", "nivel_4", "nivel_2", "nivel_3", "nivel_5"]

## Nombre legible de cada nivel (para el mensaje de bloqueo).
const NOMBRES := {
	"nivel_1": "Plaza de Dolores",
	"nivel_2": "Congreso de 1857",
	"nivel_3": "Alhóndiga de Granaditas",
	"nivel_4": "Nacozari de 1907",
	"nivel_5": "La Convergencia",
}


## ¿Se puede entrar ya a este destino?
static func esta_desbloqueada(ficha: FichaMapa) -> bool:
	if ficha == null:
		return false
	if ficha.requisito.is_empty():
		return true
	return GameManager.get_flag(ficha.requisito, false)


## Frase para la ficha cuando el destino todavía está cerrado.
static func motivo(ficha: FichaMapa) -> String:
	if ficha == null or ficha.requisito.is_empty():
		return ""
	var anterior: String = ficha.requisito_nombre
	if anterior.is_empty():
		anterior = "el nivel anterior"
	return "Aún no puedes viajar aquí: primero termina «%s»." % anterior
