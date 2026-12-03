class_name NPCMision
extends NPC
## NPC que da un encargo (`Mision`). Primera plática: lo encarga (y entrega
## los objetos de `objetos_al_aceptar`); después recuerda lo que falta; con
## todo listo recibe las entregas y da la recompensa. Sin `dialogo_encargo`
## no hace falta aceptarlo: basta con llegar con lo que pide.

signal mision_cumplida(mision: Mision)

@export var mision: Mision
@export var dialogo_encargo: Dialogue
@export var dialogo_recordatorio: Dialogue
@export var dialogo_entrega: Dialogue


func interact() -> void:
	if mision == null or mision.cumplida():
		super.interact()
		return
	if dialogo_encargo != null and not mision.aceptada():
		_aceptar()
		DialogueManager.start(dialogo_encargo)
		return
	if mision.lista_para_entregar():
		if _cumplir():
			DialogueManager.start(dialogo_entrega)
			return
	if dialogo_recordatorio != null and mision.aceptada():
		DialogueManager.start(dialogo_recordatorio)
		return
	super.interact()


func _aceptar() -> void:
	GameManager.set_flag(mision.bandera_aceptada(), true)
	for item: Item in mision.objetos_al_aceptar:
		Inventory.add_item(item)


## Entrega lo pedido y da la recompensa. Si el maletín no tiene espacio para
## la recompensa, no se gasta nada.
func _cumplir() -> bool:
	if mision.recompensa != null and not Inventory.add_item(mision.recompensa):
		if not (mision.recompensa.es_unica and Inventory.has_item(mision.recompensa.id)):
			return false
	for item_id: StringName in mision.entregas:
		Inventory.remove_item(item_id)
	GameManager.set_flag(mision.bandera_cumplida(), true)
	if mision.bandera_al_cumplir != "":
		GameManager.set_flag(mision.bandera_al_cumplir, true)
	mision_cumplida.emit(mision)
	return true
