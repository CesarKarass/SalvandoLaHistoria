class_name Aliado
extends InteractTarget
## Héroe salvado que ayuda en la Convergencia (Nivel 5). Sólo aparece si el
## jugador ganó su nivel (`bandera`); el nivel aplica su `bonificacion`.

enum Bonificacion { PROPAGACION_LENTA, BARRICADAS_SOLAS, ESCUDO_LOSA, FUEGOS_ESPACIADOS }

@export var bandera: String = ""
@export var bonificacion: Bonificacion = Bonificacion.PROPAGACION_LENTA
@export var dialogo: Dialogue


## ¿El jugador ya salvó a este aliado?
static func disponible(bandera_aliado: String) -> bool:
	return GameManager.get_flag(bandera_aliado)


func interact() -> void:
	if dialogo != null:
		DialogueManager.start(dialogo)
	activated.emit()
