class_name NivelAlhondigaGranaditas
extends EventBase
## Nivel 3 — Guanajuato, 28 de septiembre de 1810: toma de la Alhóndiga de Granaditas.
##
## Por ahora es sólo el mapa: lo genera `herramientas/construir_mapas_niveles.gd`
## (no editar la escena a mano: cambiar el constructor y volver a correrlo).
## Las rutas de victoria y derrota se programan en el paso del plan maestro
## que le toca a este nivel (`docs/plan_maestro_niveles.md`, sección 6.3).
## Los lugares importantes están como Marker2D en `PuntosClave`.

const BANDERA_VICTORIA := "is_pipila_saved"
const MAPA_GENERAL := "res://escenas/mapa_general/mapa_general.tscn"
const APARICION_REGRESO := "AparicionDesdeNivel3"


func _ready() -> void:
	super._ready()
	clamp_camera_to_map()


## Posición de un lugar clave del mapa (p. ej. "MesaPresidencia").
func punto_clave(nombre: String) -> Vector2:
	var marcador := get_node_or_null("PuntosClave/" + nombre) as Node2D
	return marcador.global_position if marcador != null else Vector2.ZERO


func _on_win() -> void:
	GameManager.set_flag(BANDERA_VICTORIA, true)
	SceneTransition.change_scene(MAPA_GENERAL, APARICION_REGRESO)
