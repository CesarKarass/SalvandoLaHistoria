class_name ContornoTierra
extends Resource
## Polígonos de tierra firme del pergamino de México (en píxeles del mapa). El
## mapa general no deja que el jugador salga de ellos: así no camina sobre el
## mar. Los genera `herramientas/generar_costas_mapa.gd` a partir de
## `arte/mapa/mapa_mexico.png` (no editar a mano).

@export var poligonos: Array[PackedVector2Array] = []


## ¿El punto está sobre tierra firme? Sin polígonos, todo cuenta como tierra.
func es_tierra(punto: Vector2) -> bool:
	if poligonos.is_empty():
		return true
	for poligono: PackedVector2Array in poligonos:
		if Geometry2D.is_point_in_polygon(punto, poligono):
			return true
	return false
