class_name UISkinData
extends Resource
## Datos de skin de la interfaz. Las texturas son opcionales: si están en null,
## UISkin genera placeholders (StyleBoxFlat). Para re-skinear, rellena los slots
## de textura en datos/interfaz/estilo_interfaz.tres (y opcionalmente la fuente).

@export var font: Font
@export var menu_background: Texture2D
@export var logo: Texture2D

@export var panel_bg: Texture2D
@export var panel_margin: int = 12

@export var button_normal: Texture2D
@export var button_hover: Texture2D
@export var button_pressed: Texture2D
@export var button_disabled: Texture2D
@export var button_margin: int = 10

@export var slot_bg: Texture2D
@export var slot_selected: Texture2D
@export var portrait_frame: Texture2D

# Colores/medidas de los placeholders (cuando la textura es null).
# Paleta histórica mexicana del GDD: obsidiana, terracota, mostaza y oro.
@export var panel_color: Color = Color(0.094, 0.071, 0.047, 0.96)  # #18120C
@export var panel_border: Color = Color(0.831, 0.627, 0.141)      # #D4A024
@export var button_color: Color = Color(0.384, 0.243, 0.161)      # #623E29
@export var button_hover_color: Color = Color(0.784, 0.541, 0.333) # #C88A55
@export var button_pressed_color: Color = Color(0.294, 0.184, 0.118)
@export var accent: Color = Color(0.949, 0.808, 0.267)            # #F2CE44
@export var text_color: Color = Color(0.949, 0.914, 0.847)
@export var muted: Color = Color(0.710, 0.675, 0.627)             # #B5ACA0
@export var corner_radius: int = 4
@export var border_width: int = 2
