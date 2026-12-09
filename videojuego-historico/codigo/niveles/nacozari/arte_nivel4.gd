class_name ArteNivel4
extends RefCounted
## Rutas y carga de los sprites del Nivel 4 («La Locomotora en Llamas»).
##
## Todo el arte final lo exporta el equipo desde Pixelorama a
## `res://arte/accest_N4/nivel4/`. Este archivo NO genera imágenes: solo
## carga los PNG si existen y devuelve `null` si todavía no están, para que
## el nivel se pueda abrir y probar sin errores mientras se pinta el arte.
##
## Nombres esperados (todos con filtro Nearest y tamaño múltiplo de 16):
##   tren_locomotora.png   locomotora vista cenital (32x64 o 48x96)
##   tren_vagon.png        vagón de dinamita (32x48)
##   tren_vapor.png        tira de humo, 4 cuadros de 16x16
##   tren_explosion.png    tira de explosión, 5 cuadros de 32x32
##   palanca_desvio.png    2 cuadros de 16x24 (vía principal / desvío)
##   obstaculo_via.png     obstáculo destructible de la vía (16x16)
##   valvula_presion.png   válvula de alivio (16x16)
##   suelo_nacozari.png    tileset de suelo (16x16 por celda)
##   via_nacozari.png      tileset de vía (16x16 por celda)

const BASE: String = "res://arte/accest_n4/nivel4/"
## Respaldo: también se aceptan los PNG sueltos en la raíz de accest_N4.
const BASE_ALTERNATIVA: String = "res://arte/accest_n4/"

const LOCOMOTORA := "tren_locomotora.png"
const VAGON := "tren_vagon.png"
const VAPOR := "tren_vapor.png"
const EXPLOSION := "tren_explosion.png"
const PALANCA := "palanca_desvio.png"
const OBSTACULO := "obstaculo_via.png"
const VALVULA := "valvula_presion.png"
const SUELO := "suelo_nacozari.png"
## Pack Kooky Pixel Train (CC-BY) para la locomotora, el vagón y la vía.
const LOCOMOTORA_SHEET := "res://arte/accest_n4/sheet_train_v18.png"
const VAGON_SHEET := "res://arte/accest_n4/sheet_carriage_v18.png"
const RIEL := "res://arte/accest_n4/railtrack_v1.png"
## Cada cuadro de los sheets mide 256x64; la locomotora es la fila 0 y el
## vagón de carga (car9) es la fila 8 del sheet de vagones.
const CUADRO_ANCHO: int = 256
const CUADRO_ALTO: int = 64
const LOCOMOTORA_FILA: int = 0
const VAGON_FILA: int = 8
const CUADROS_TREN: int = 16
const VIA := "via_nacozari.png"


## Textura del sprite, o `null` si aún no está exportada.
static func textura(nombre: String) -> Texture2D:
	if nombre.is_empty():
		return null
	for base: String in [BASE, BASE_ALTERNATIVA]:
		var ruta: String = base + nombre
		if ResourceLoader.exists(ruta):
			return load(ruta) as Texture2D
	return null


## Construye los SpriteFrames de una tira horizontal (sin generar arte):
## corta la textura en `cuadros` de `ancho` x `alto` y los reproduce a `fps`.
static func tira(nombre: String, ancho: int, alto: int, cuadros: int, fps: float) -> SpriteFrames:
	var textura := textura(nombre)
	if textura == null or ancho <= 0 or alto <= 0 or cuadros <= 0:
		return null
	var frames := SpriteFrames.new()
	frames.remove_animation("default")
	frames.add_animation("base")
	frames.set_animation_loop("base", true)
	frames.set_animation_speed("base", fps)
	for i: int in cuadros:
		var atlas := AtlasTexture.new()
		atlas.atlas = textura
		atlas.region = Rect2(float(i * ancho), 0.0, float(ancho), float(alto))
		frames.add_frame("base", atlas)
	return frames


## Tira de una fila concreta que empieza en y = 0, o en `fila` cuadros de alto.
static func tira_fila(
	ruta: String, ancho: int, alto: int, fila: int, cuadros: int, fps: float
) -> SpriteFrames:
	if not ResourceLoader.exists(ruta):
		return null
	var textura := load(ruta) as Texture2D
	if textura == null:
		return null
	var frames := SpriteFrames.new()
	frames.remove_animation("default")
	frames.add_animation("base")
	frames.set_animation_loop("base", true)
	frames.set_animation_speed("base", fps)
	for i: int in cuadros:
		var atlas := AtlasTexture.new()
		atlas.atlas = textura
		atlas.region = Rect2(float(i * ancho), float(fila * alto), float(ancho), float(alto))
		frames.add_frame("base", atlas)
	return frames
