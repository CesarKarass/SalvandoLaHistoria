class_name NivelConvergencia
extends EventBase
## Nivel 5 — La Convergencia Temporal: plaza inventada, de noche, con
## fragmentos de las cuatro épocas.
##
## Por ahora es sólo el mapa: lo genera `herramientas/construir_mapas_niveles.gd`
## (no editar la escena a mano: cambiar el constructor y volver a correrlo).
## Las rutas de victoria y derrota se programan en el paso del plan maestro
## que le toca a este nivel (`docs/plan_maestro_niveles.md`, sección 6.5).
## Los lugares importantes están como Marker2D en `PuntosClave`.

const BANDERA_VICTORIA := "juego_terminado"
const MAPA_GENERAL := "res://escenas/mapa_general/mapa_general.tscn"
const APARICION_REGRESO := "AparicionDesdeNivel5"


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
