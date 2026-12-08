class_name ZonaFuego
extends Area2D
## Zona de fuego enemigo de la cuesta (Nivel 3).
##
## Mientras no esté cubierta, cada `intervalo` segundos hace daño a quien la
## cruce con el método `recibir_dano()`. El nivel la cubre con la trinchera
## (pala) o frenando al saboteador (cubeta de agua).

signal cubierta_cambiada(cubierta: bool)

const COLOR_ACTIVA := Color(0.95, 0.45, 0.12, 0.45)
const COLOR_CUBIERTA := Color(0.55, 0.75, 0.95, 0.20)

## Área del rectángulo de fuego.
@export var tamano: Vector2 = Vector2(72, 96)
## Daño por descarga al Pípila.
@export var dano: float = 22.0
## Cada cuántos segundos descarga.
@export var intervalo: float = 0.45
## Si ya está cubierta, no hace daño.
@export var cubierta: bool = false

var _acumulado: float = 0.0
var _marca: Sprite2D
## Fogata dibujada al centro mientras la zona hace daño.
var _llamas: Sprite2D = null


func _ready() -> void:
	collision_layer = 0
	collision_mask = 4
	monitoring = true
	monitorable = false
	var forma := CollisionShape2D.new()
	forma.name = "Colision"
	var rect := RectangleShape2D.new()
	rect.size = tamano
	forma.shape = rect
	add_child(forma)
	_marca = Sprite2D.new()
	_marca.name = "Marca"
	_marca.texture = PlaceholderArt.square(int(tamano.x), COLOR_ACTIVA)
	add_child(_marca)
	var tex := ArteGenerado.textura("objetos/fuego")
	if tex != null:
		_llamas = Sprite2D.new()
		_llamas.name = "Llamas"
		_llamas.texture = tex
		add_child(_llamas)
	z_index = -1
	_refrescar()


func _process(delta: float) -> void:
	if cubierta:
		return
	_acumulado += delta
	if _acumulado < intervalo:
		return
	_acumulado = 0.0
	for area: Area2D in get_overlapping_areas():
		if area.has_method("recibir_dano"):
			area.recibir_dano(dano)


## Cubre la zona (deja de hacer daño).
func cubrir() -> void:
	if cubierta:
		return
	AudioManager.play_sfx("fuego_apagar", -5.0)
	cubierta = true
	_acumulado = 0.0
	_refrescar()
	cubierta_cambiada.emit(true)


func _refrescar() -> void:
	if _marca == null:
		return
	_marca.texture = PlaceholderArt.square(
		int(tamano.x), COLOR_CUBIERTA if cubierta else COLOR_ACTIVA
	)
	if _llamas != null:
		_llamas.visible = not cubierta
