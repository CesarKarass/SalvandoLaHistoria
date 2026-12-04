class_name DatosCreditos
extends Resource
## Texto de la pantalla de créditos, línea por línea. Una línea que empieza
## con "# " es un título; una línea vacía deja un espacio.
## Lo genera `herramientas/generar_contenido_nivel5.gd` (no editar a mano).

@export var lineas: Array[String] = []
