class_name IntrusoTemporal
extends Resource
## Personaje fuera de su época (anomalía a propósito). Se registra también en
## `docs/fuentes_historicas.md`, sección «Anomalías a propósito».

@export var id: StringName = &""
@export var nombre: String = ""
@export var epoca_origen: String = ""
@export var anio_origen: int = 0
## Lo que delata que no es de aquí (ropa, utilería, forma de hablar).
@export var pistas_visuales: Array[String] = []
## Texto al cerrar la grieta, p. ej. «Pancho Villa regresa a 1910».
@export var mensaje_retorno: String = ""
