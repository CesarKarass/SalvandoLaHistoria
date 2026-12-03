class_name DebateHistorico
extends Resource
## Debate por rondas con un intruso temporal (plan maestro, 6.1 ruta 2).
## Los datos van en `datos/debates/*.tres`; el avance lo lleva `DebateEnCurso`.

@export var hablante: String = ""
@export var retrato: Texture2D
@export var rondas: Array[RondaDebate] = []
## Fallos seguidos que reinician el debate desde la primera ronda.
@export var fallos_para_reiniciar: int = 2
