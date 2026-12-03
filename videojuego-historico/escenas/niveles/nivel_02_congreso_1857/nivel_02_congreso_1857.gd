class_name NivelCongreso1857
extends EventBase
## Nivel 2 — Ciudad de México, 5 de febrero de 1857: jura de la Constitución
## en el salón de sesiones del Congreso (Palacio Nacional).
##
## Por ahora es sólo el mapa: lo genera `herramientas/construir_mapas_niveles.gd`
## (no editar la escena a mano: cambiar el constructor y volver a correrlo).
## Las rutas de victoria y derrota se programan en el paso del plan maestro
## que le toca a este nivel (`docs/plan_maestro_niveles.md`, sección 6.2).
## Los lugares importantes están como Marker2D en `PuntosClave`.

const BANDERA_VICTORIA := "is_juarez_constitution_done"
const MAPA_GENERAL := "res://escenas/mapa_general/mapa_general.tscn"
const APARICION_REGRESO := "AparicionDesdeNivel2"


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
