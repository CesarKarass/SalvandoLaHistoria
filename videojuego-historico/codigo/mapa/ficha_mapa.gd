class_name FichaMapa
extends Resource
## Datos de un destino del mapa general de México: nombre, época, ilustración,
## frase de contexto y a dónde lleva. Se guarda en `datos/mapa/fichas/*.tres`.

## Identificador del nivel o región ("nivel_1", "region_bajio"…).
@export var nivel_id: String = ""
## Título que se ve en la ficha ("Plaza de Dolores").
@export var nombre: String = ""
## Lugar y fecha ("Guanajuato · 16 de septiembre de 1810").
@export var fecha: String = ""
## Una o dos frases de contexto histórico.
@export_multiline var contexto: String = ""
## Ilustración de la ficha (240×140).
@export var imagen: Texture2D
## Escena a la que viaja.
@export var escena: String = ""
## Punto de aparición dentro de la escena destino.
@export var spawn_id: String = ""
## Texto del botón ("Viajar", "Entrar").
@export var accion: String = "Viajar"
## Bandera que debe estar puesta para abrir el destino (vacío = siempre).
@export var requisito: String = ""
## Nombre del nivel anterior, para el mensaje de bloqueo.
@export var requisito_nombre: String = ""
## Posición del marcador en el mapa grande.
@export var punto_mapa: Vector2 = Vector2.ZERO
## Posición del marcador en el recuadro del Bajío.
@export var punto_inset: Vector2 = Vector2.ZERO
## Si el destino vive en el recuadro del Bajío (mapa_bajio.tscn).
@export var esta_en_inset: bool = false
