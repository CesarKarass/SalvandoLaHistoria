class_name SpawnHerramientaUnica
extends Pickup
## Lugar donde aparece una herramienta única (martillo, palanca, pala…).
## Si el jugador ya la obtuvo en cualquier nivel, este punto se apaga solo:
## se oculta y deja de responder (regla de unicidad, plan maestro sección 5).
## Úsese en lugar de `ObjetoRecogible` para toda herramienta con `es_unica`.

var activo: bool = true


func _ready() -> void:
	super._ready()
	GameManager.herramienta_registrada.connect(_on_herramienta_registrada)
	if item != null and GameManager.herramienta_obtenida(item.id):
		_apagar()


func interact() -> void:
	if not activo:
		return
	super.interact()


func _on_herramienta_registrada(id: StringName) -> void:
	if item != null and id == item.id:
		_apagar()


func _apagar() -> void:
	activo = false
	visible = false
	set_deferred("monitorable", false)
	set_prompt_visible(false)
