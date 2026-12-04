class_name FuegoConvergencia
extends InteractTarget
## Foco de fuego de la Plaza de la Convergencia (Nivel 5, plan maestro 6.5).
## Mientras arde daña la plaza (o primero la barricada de su cuadrante) y,
## con el tiempo, se propaga. La cubeta lo apaga; la pala lo contiene: deja
## de propagarse y hace la mitad de daño.

const COLOR_ARDE := Color(0.95, 0.42, 0.12)
const COLOR_CONTENIDO := Color(0.48, 0.36, 0.26)
const COLOR_INOFENSIVO := Color(0.62, 0.66, 0.74)
const LADO := 24

var cuadrante: int = 0
## Segundos desde que apareció o desde que se propagó por última vez.
var edad: float = 0.0
var contenido: bool = false
## Escudo de losa del Pípila: este fuego no hace daño.
var inofensivo: bool = false


func contener() -> void:
	if contenido:
		return
	contenido = true
	_pintar(COLOR_CONTENIDO)


func proteger() -> void:
	inofensivo = true
	_pintar(COLOR_INOFENSIVO)


func _pintar(color: Color) -> void:
	var sprite := get_node_or_null("Sprite2D") as Sprite2D
	if sprite != null:
		sprite.texture = PlaceholderArt.square(LADO, color)
