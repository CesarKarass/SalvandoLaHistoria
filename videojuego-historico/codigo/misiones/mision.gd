class_name Mision
extends Resource
## Encargo de un NPC (plan maestro 7.2): objetos que hay que entregarle y
## banderas que deben estar activas; al cumplirse da una recompensa.
## Su estado vive en banderas de `GameManager`, así se guarda con la partida.

@export var id: StringName = &""
@export var titulo: String = ""
## Objetos que el NPC entrega al aceptar el encargo (por ejemplo, un recado).
@export var objetos_al_aceptar: Array[Item] = []
## Objetos que hay que traerle; se gastan al cumplir.
@export var entregas: Array[StringName] = []
## Banderas que deben estar activas (favores hechos a otros NPC).
@export var banderas_requeridas: Array[String] = []
@export var recompensa: Item
## Se activa al cumplir la misión (además de `mision_<id>_cumplida`).
@export var bandera_al_cumplir: String = ""


func bandera_aceptada() -> String:
	return "mision_%s_aceptada" % id


func bandera_cumplida() -> String:
	return "mision_%s_cumplida" % id


func aceptada() -> bool:
	return GameManager.get_flag(bandera_aceptada())


func cumplida() -> bool:
	return GameManager.get_flag(bandera_cumplida())


func pendientes() -> Array[String]:
	var faltan: Array[String] = []
	for item_id: StringName in entregas:
		if not Inventory.has_item(item_id):
			faltan.append(String(item_id))
	for bandera: String in banderas_requeridas:
		if not GameManager.get_flag(bandera):
			faltan.append(bandera)
	return faltan


func lista_para_entregar() -> bool:
	return not cumplida() and pendientes().is_empty()
