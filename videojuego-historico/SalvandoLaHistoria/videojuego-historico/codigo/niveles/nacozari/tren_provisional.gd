extends Node2D
## Locomotora de vapor y góndolas con fuego, dibujadas con formas provisionales.

var _elapsed: float = 0.0

func _process(delta: float) -> void:
	_elapsed += delta
	queue_redraw()

func _draw() -> void:
	# Dos góndolas con cajas de dinamita, detrás de la locomotora.
	for wagon_x: float in [0.0, 76.0]:
		draw_rect(Rect2(wagon_x, 47.0, 70.0, 57.0), Color("#604230"))
		draw_rect(Rect2(wagon_x - 2.0, 43.0, 74.0, 9.0), Color("#9C6D44"))
		draw_rect(Rect2(wagon_x + 8.0, 58.0, 22.0, 18.0), Color("#B4824D"))
		draw_rect(Rect2(wagon_x + 35.0, 56.0, 24.0, 20.0), Color("#A87343"))
		draw_line(Vector2(wagon_x + 11.0, 61.0), Vector2(wagon_x + 27.0, 73.0), Color("#4B3023"), 2.0)
		draw_line(Vector2(wagon_x + 38.0, 59.0), Vector2(wagon_x + 56.0, 73.0), Color("#4B3023"), 2.0)
		# Fuego animado: la silueta cambia ligeramente, no tapa la carga.
		var flicker: float = sin(_elapsed * 13.0 + wagon_x) * 3.0
		draw_colored_polygon(PackedVector2Array([
			Vector2(wagon_x + 13.0, 47.0), Vector2(wagon_x + 19.0, 30.0 + flicker),
			Vector2(wagon_x + 27.0, 45.0), Vector2(wagon_x + 35.0, 23.0 - flicker),
			Vector2(wagon_x + 43.0, 47.0), Vector2(wagon_x + 52.0, 33.0 + flicker),
			Vector2(wagon_x + 57.0, 49.0),
		]), Color("#D95531"))
		draw_colored_polygon(PackedVector2Array([
			Vector2(wagon_x + 21.0, 48.0), Vector2(wagon_x + 28.0, 36.0 + flicker),
			Vector2(wagon_x + 35.0, 48.0), Vector2(wagon_x + 46.0, 37.0 - flicker),
			Vector2(wagon_x + 50.0, 50.0),
		]), Color("#F3B34A"))
	# Enganche y bastidor de la locomotora.
	draw_rect(Rect2(142.0, 104.0, 18.0, 8.0), Color("#3B3029"))
	draw_rect(Rect2(137.0, 52.0, 292.0, 58.0), Color("#344A4A"))
	draw_rect(Rect2(142.0, 46.0, 280.0, 12.0), Color("#62706A"))
	draw_rect(Rect2(152.0, 61.0, 254.0, 8.0), Color("#B34F36"))
	draw_rect(Rect2(160.0, 75.0, 260.0, 28.0), Color("#52615A"))
	# Caldera cilíndrica.
	draw_rect(Rect2(164.0, 39.0, 195.0, 29.0), Color("#3F5A56"))
	draw_rect(Rect2(169.0, 42.0, 188.0, 5.0), Color("#819187"))
	draw_rect(Rect2(174.0, 67.0, 178.0, 4.0), Color("#263B3B"))
	# Cabina y ventanas.
	draw_rect(Rect2(352.0, 19.0, 72.0, 88.0), Color("#674936"))
	draw_rect(Rect2(360.0, 27.0, 55.0, 35.0), Color("#D5A45F"))
	draw_rect(Rect2(367.0, 32.0, 18.0, 25.0), Color("#354B50"))
	draw_rect(Rect2(390.0, 32.0, 18.0, 25.0), Color("#354B50"))
	draw_rect(Rect2(348.0, 17.0, 78.0, 7.0), Color("#3C302A"))
	# Chimenea y frente.
	draw_rect(Rect2(300.0, 22.0, 18.0, 24.0), Color("#343B3B"))
	draw_rect(Rect2(296.0, 18.0, 26.0, 7.0), Color("#8D5037"))
	draw_rect(Rect2(421.0, 65.0, 18.0, 39.0), Color("#485451"))
	draw_rect(Rect2(437.0, 77.0, 13.0, 28.0), Color("#A34B35"))
	draw_rect(Rect2(432.0, 107.0, 28.0, 7.0), Color("#3A3029"))
	# Placas y remaches.
	draw_rect(Rect2(182.0, 78.0, 30.0, 12.0), Color("#D5A04D"))
	draw_rect(Rect2(187.0, 80.0, 20.0, 8.0), Color("#61442C"))
	for x: float in [170.0, 225.0, 340.0, 412.0]:
		draw_circle(Vector2(x, 72.0), 2.0, Color("#D7B77C"))
	# Ruedas grandes.
	for wheel_x: float in [150.0, 190.0, 250.0, 315.0, 375.0, 418.0]:
		var wheel_center := Vector2(wheel_x, 116.0)
		draw_circle(wheel_center, 13.0, Color("#292E2E"))
		draw_circle(wheel_center, 8.0, Color("#A0A098"))
		draw_circle(wheel_center, 3.0, Color("#554A3C"))
		var spoke_angle: float = _elapsed * 5.0
		var spoke_end: Vector2 = wheel_center + Vector2(cos(spoke_angle), sin(spoke_angle)) * 7.0
		draw_line(wheel_center, spoke_end, Color("#D3C6A6"), 2.0)
	# Biela lateral.
	draw_line(Vector2(150.0, 116.0), Vector2(250.0, 116.0), Color("#C4B79B"), 3.0)
	draw_line(Vector2(250.0, 116.0), Vector2(375.0, 116.0), Color("#C4B79B"), 3.0)
	# Humo de chimenea.
	var smoke: float = sin(_elapsed * 2.4) * 4.0
	draw_circle(Vector2(307.0, 11.0 + smoke), 8.0, Color(0.38, 0.39, 0.38, 0.45))
	draw_circle(Vector2(316.0, 2.0 + smoke), 10.0, Color(0.48, 0.47, 0.43, 0.3))
