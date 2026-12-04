class_name ObjetivoMundo
extends RefCounted
## Arma un `InteractTarget` creado por código: forma, sprite (arte de
## `ArteGenerado` si se indica `arte`; si no, un cuadro de color),
## aviso y nombre, en la capa 3 (la única que detecta el jugador:
## `AreaInteraccion.collision_mask = 4`). Sin esto, el objetivo existe en las
## pruebas pero el jugador no puede usarlo.

const CAPA_INTERACCION := 4
const RADIO := 18.0
const TAMANO_NOMBRE := 10


static func preparar(
	objetivo: InteractTarget,
	nombre: String,
	etiqueta: String,
	aviso: String,
	color: Color,
	arte: String = "",
) -> InteractTarget:
	objetivo.name = nombre
	objetivo.collision_layer = CAPA_INTERACCION
	objetivo.collision_mask = 0
	objetivo.prompt_text = aviso
	objetivo.sprite_texture = PlaceholderArt.square(24, color)
	var forma := CollisionShape2D.new()
	forma.name = "Colision"
	var circulo := CircleShape2D.new()
	circulo.radius = RADIO
	forma.shape = circulo
	objetivo.add_child(forma)
	var sprite := Sprite2D.new()
	sprite.name = "Sprite2D"
	sprite.position = Vector2(0, -12)
	objetivo.add_child(sprite)
	var texto_aviso := Label.new()
	texto_aviso.name = "Aviso"
	texto_aviso.position = Vector2(-50, -44)
	texto_aviso.size = Vector2(100, 18)
	texto_aviso.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	objetivo.add_child(texto_aviso)
	var texto_nombre := Label.new()
	texto_nombre.name = "Nombre"
	texto_nombre.text = etiqueta
	texto_nombre.position = Vector2(-60, -62)
	texto_nombre.size = Vector2(120, 18)
	texto_nombre.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	texto_nombre.add_theme_font_size_override("font_size", TAMANO_NOMBRE)
	objetivo.add_child(texto_nombre)
	var tex := ArteGenerado.textura(arte)
	if tex != null:
		objetivo.sprite_texture = tex
		ArteGenerado.subir_letreros(objetivo, ArteGenerado.colocar(sprite, tex))
	return objetivo
