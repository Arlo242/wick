@tool
extends Node2D
## A cosy wax cottage, just for looks. Its position is the middle of the
## bottom edge, so put that on the ground.

@export var size := Vector2(220, 170)
@export var walls := Color(0.44, 0.34, 0.4)
@export var roof := Color(0.72, 0.58, 0.55)
## Words on a hanging sign. Leave empty for no sign.
@export var sign_text := ""

var time := 0.0


func _process(delta: float) -> void:
	time += delta
	queue_redraw()


func _draw() -> void:
	var half := size.x / 2.0
	var eaves := -size.y * 0.62
	var warm := Color(1.0, 0.76, 0.36).lightened(sin(time * 5.0 + position.x) * 0.05 + 0.05)
	# Chimney, with little puffs of smoke
	draw_rect(Rect2(half * 0.42, -size.y - 18, 26, 60), walls.darkened(0.25))
	for i in 3:
		var rise := fmod(time * 0.25 + i / 3.0, 1.0)
		draw_circle(Vector2(half * 0.42 + 13 + sin(rise * 6.0 + position.x) * 8.0, -size.y - 24 - rise * 60.0), 5.0 + rise * 9.0, Color(0.8, 0.75, 0.85, 0.22 * (1.0 - rise)))
	draw_rect(Rect2(-half, eaves, size.x, -eaves), walls)
	for i in 4:
		draw_line(Vector2(-half + size.x * (i + 0.5) / 4.0, eaves), Vector2(-half + size.x * (i + 0.5) / 4.0, 0), walls.darkened(0.12), 3.0)
	# Rounded roof with melted drips along its edge
	var top := PackedVector2Array()
	for i in 21:
		var a := PI + PI * i / 20.0
		top.append(Vector2(cos(a) * (half + 20.0), eaves + 6.0 + sin(a) * size.y * 0.42))
	draw_colored_polygon(top, roof)
	draw_polyline(top, roof.lightened(0.25), 4.0)
	var x := -half - 12.0
	var count := 0
	while x < half + 14.0:
		var drip := 8.0 + fmod(count * 7.3, 17.0)
		draw_line(Vector2(x, eaves + 4), Vector2(x, eaves + drip), roof, 11.0)
		draw_circle(Vector2(x, eaves + drip), 5.5, roof)
		x += 17.0
		count += 1
	# Door and round windows
	var door := Rect2(-22, -70, 44, 70)
	draw_circle(Vector2(0, -70), 22.0, walls.darkened(0.45))
	draw_rect(door, walls.darkened(0.45))
	draw_circle(Vector2(12, -36), 3.0, warm)
	for side in [-1.0, 1.0]:
		var window := Vector2(side * half * 0.62, eaves * 0.52)
		draw_circle(window, 20.0, walls.darkened(0.4))
		draw_circle(window, 16.0, warm)
		draw_line(window + Vector2(-16, 0), window + Vector2(16, 0), walls.darkened(0.4), 3.0)
		draw_line(window + Vector2(0, -16), window + Vector2(0, 16), walls.darkened(0.4), 3.0)
	if sign_text != "":
		draw_rect(Rect2(-48, eaves + 14, 96, 30), Color(0.3, 0.2, 0.18))
		draw_rect(Rect2(-48, eaves + 14, 96, 30), Color(0.6, 0.44, 0.32), false, 3.0)
		draw_string(ThemeDB.fallback_font, Vector2(-46, eaves + 35), sign_text, HORIZONTAL_ALIGNMENT_CENTER, 92, 18, Color(1, 0.9, 0.7))
