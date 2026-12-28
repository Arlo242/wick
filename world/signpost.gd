@tool
extends Node2D
## A signpost with two boards that both point to the right: one up, one down.

@export var upper_way := "The Frozen Hall":
	set(value):
		upper_way = value
		queue_redraw()
@export var lower_way := "The Sunken Garden":
	set(value):
		lower_way = value
		queue_redraw()


func _ready() -> void:
	z_index = 1


func _draw() -> void:
	draw_line(Vector2(0, 0), Vector2(0, -176), Color(0.36, 0.25, 0.22), 13.0)
	draw_line(Vector2(-3, 0), Vector2(-3, -176), Color(0.52, 0.37, 0.3), 4.0)
	# Wax has dripped over the top of the post
	draw_circle(Vector2(0, -176), 10.0, Color(0.93, 0.85, 0.72))
	draw_line(Vector2(5, -174), Vector2(5, -160), Color(0.93, 0.85, 0.72), 6.0)
	_board(Vector2(0, -140), -0.13, upper_way, Color(0.35, 0.62, 0.6))
	_board(Vector2(0, -84), 0.13, lower_way, Color(0.5, 0.64, 0.36))
	draw_set_transform(Vector2.ZERO)


func _board(at: Vector2, tilt: float, words: String, color: Color) -> void:
	draw_set_transform(at, tilt)
	var shape := PackedVector2Array([Vector2(-34, -19), Vector2(182, -19), Vector2(208, 0), Vector2(182, 19), Vector2(-34, 19), Vector2(-26, 0)])
	draw_colored_polygon(shape, color.darkened(0.35))
	shape.append(shape[0])
	draw_polyline(shape, color.lightened(0.25), 3.0)
	for y in [-7.0, 8.0]:
		draw_line(Vector2(-22, y), Vector2(178, y + 1.0), color.darkened(0.48), 1.5)
	draw_string(ThemeDB.fallback_font, Vector2(-24, 7), words, HORIZONTAL_ALIGNMENT_CENTER, 208, 20, Color(1.0, 0.95, 0.84))
