class_name RecetaFabricacion
extends Resource
## Receta de una mesa de fabricación: con estos materiales del maletín se
## obtiene `resultado`. Es el respaldo anti-bloqueo del plan maestro (sección 5):
## si el jugador nunca recogió la herramienta, la puede fabricar.

@export var resultado: Item
## Ids de los materiales (un ejemplar de cada uno).
@export var materiales: Array[StringName] = []
## Si es false, los materiales no se gastan (por ejemplo, un pozo que llena la cubeta).
@export var consume_materiales: bool = true
