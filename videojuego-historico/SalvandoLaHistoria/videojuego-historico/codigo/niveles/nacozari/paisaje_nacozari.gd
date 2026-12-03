extends Node2D
## Montañas serranas y silueta urbana en capas parallax, arte temporal.

func _draw() -> void:
	# Cielo de tarde del desierto de Sonora.
	draw_rect(Rect2(-600.0, -300.0, 1700.0, 600.0), Color("#8A9B9A"))
	draw_rect(Rect2(-600.0, 30.0, 1700.0, 60.0), Color("#D49A65"))
	# Sierras distantes.
	draw_colored_polygon(PackedVector2Array([
		Vector2(-80.0, 142.0), Vector2(16.0, 83.0), Vector2(75.0, 119.0),
		Vector2(150.0, 69.0), Vector2(225.0, 122.0), Vector2(312.0, 77.0),
		Vector2(405.0, 115.0), Vector2(520.0, 72.0), Vector2(580.0, 150.0),
		Vector2(580.0, 270.0), Vector2(-80.0, 270.0),
	]), Color("#6D7671"))
	draw_colored_polygon(PackedVector2Array([
		Vector2(-80.0, 157.0), Vector2(45.0, 117.0), Vector2(122.0, 153.0),
		Vector2(227.0, 104.0), Vector2(305.0, 148.0), Vector2(400.0, 108.0),
		Vector2(520.0, 152.0), Vector2(580.0, 133.0), Vector2(580.0, 270.0),
		Vector2(-80.0, 270.0),
	]), Color("#8A765B"))
	# Casas de adobe lejanas: aparecen antes de llegar al límite exterior.
	for i: int in range(8):
		var x: float = float(i) * 68.0 - 20.0
		var height: float = 18.0 + float((i * 7) % 4) * 5.0
		var y: float = 163.0 - height
		draw_rect(Rect2(x, y, 42.0, height), Color("#9B6146"))
		draw_colored_polygon(PackedVector2Array([
			Vector2(x - 4.0, y + 2.0), Vector2(x + 21.0, y - 11.0),
			Vector2(x + 46.0, y + 2.0),
		]), Color("#5C4034"))
		draw_rect(Rect2(x + 8.0, y + 8.0, 7.0, 8.0), Color("#463A30"))
		draw_rect(Rect2(x + 27.0, y + 8.0, 7.0, 8.0), Color("#463A30"))
