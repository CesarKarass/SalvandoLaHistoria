class_name RondaDebate
extends Resource
## Una ronda de un debate histórico: pregunta del intruso, tres respuestas
## (una correcta, con dato verificado en docs/fuentes_historicas.md) y la
## reacción que provoca cada una.

@export_multiline var pregunta: String = ""
@export var opciones: Array[String] = []
## Índice de la opción correcta dentro de `opciones`.
@export var correcta: int = 0
## Reacción o explicación tras elegir cada opción (mismo orden que `opciones`).
@export var reacciones: Array[String] = []
## Ronda clave: fallarla hace retroceder una ronda.
@export var clave: bool = false
