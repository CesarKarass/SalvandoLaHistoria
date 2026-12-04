class_name EstacionRespaldo
extends InteractTarget
## Estación de respaldo de la Convergencia (Nivel 5): presta las herramientas
## del nivel que el jugador NO trae, una por vez. Nunca da una que ya está en
## el maletín (regla de unicidad, plan maestro sección 5).

signal entregada(item: Item)
signal sin_faltantes

const HERRAMIENTAS: Array[StringName] = [&"cubeta_agua", &"martillo", &"pala"]
const RUTA_OBJETOS := "res://datos/objetos/%s.tres"


## Herramientas del nivel que faltan en el maletín, en orden de prioridad.
func faltantes() -> Array[StringName]:
	var faltan: Array[StringName] = []
	for id: StringName in HERRAMIENTAS:
		if not Inventory.has_item(id):
			faltan.append(id)
	return faltan


func interact() -> void:
	for id: StringName in faltantes():
		var item := load(RUTA_OBJETOS % id) as Item
		if item != null and Inventory.add_item(item):
			entregada.emit(item)
			return
	sin_faltantes.emit()
