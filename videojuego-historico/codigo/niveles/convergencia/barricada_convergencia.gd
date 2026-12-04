class_name BarricadaConvergencia
extends InteractTarget
## Barricada de un cuadrante de la Convergencia (Nivel 5). Mientras tenga
## resistencia, recibe el daño de los fuegos de su cuadrante en lugar de la
## plaza. El martillo la repara; con Juárez de aliado se repara sola.

signal resistencia_cambiada(valor: float)

const RESISTENCIA_MAX := 100.0

var cuadrante: int = 0
var resistencia: float = 0.0


func reparar(cantidad: float) -> void:
	resistencia = minf(RESISTENCIA_MAX, resistencia + cantidad)
	_refrescar()


## Recibe `cantidad` de daño y devuelve lo que no pudo absorber.
func desgastar(cantidad: float) -> float:
	var absorbido := minf(resistencia, cantidad)
	resistencia -= absorbido
	_refrescar()
	return cantidad - absorbido


func _refrescar() -> void:
	var texto := get_node_or_null("Nombre") as Label
	if texto != null:
		texto.text = "Barricada %d %%" % roundi(resistencia)
	resistencia_cambiada.emit(resistencia)
