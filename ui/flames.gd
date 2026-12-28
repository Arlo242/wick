extends Node2D
## Your health, shown as a row of small flames.

var health := 5
var max_health := 5


func _draw() -> void:
	for i in max_health:
		var spot := Vector2(i * 38.0, 0)
		var on := i < health
		_drop(spot, 1.0, Color(1.0, 0.5, 0.15) if on else Color(0.25, 0.26, 0.38))
		_drop(spot + Vector2(0, 2), 0.55, Color(1.0, 0.9, 0.55) if on else Color(0.1, 0.1, 0.17))


func _drop(spot: Vector2, big: float, color: Color) -> void:
	draw_circle(spot, 11.0 * big, color)
	draw_colored_polygon(PackedVector2Array([spot + Vector2(-10.4, -3.6) * big,
		spot + Vector2(10.4, -3.6) * big, spot + Vector2(2, -27) * big]), color)
