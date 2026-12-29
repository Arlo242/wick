extends Node2D
## The night sky outside the cave: stars and a moon. It follows the camera.

## Turn on for a dark sky with clouds and lightning far away.
@export var stormy := false

var time := 0.0

const HALF := Vector2(720, 420)


func _process(delta: float) -> void:
	time += delta
	if stormy:
		queue_redraw()
	var camera := get_viewport().get_camera_2d()
	if camera:
		position = camera.get_screen_center_position()


func _draw() -> void:
	var top := Color(0.07, 0.09, 0.24)
	var bottom := Color(0.36, 0.3, 0.52)
	if stormy:
		_draw_storm()
		return
	draw_polygon(PackedVector2Array([-HALF, Vector2(HALF.x, -HALF.y), HALF, Vector2(-HALF.x, HALF.y)]),
		PackedColorArray([top, top, bottom, bottom]))
	var dice := RandomNumberGenerator.new()
	dice.seed = 7
	for i in 130:
		var star := Vector2(dice.randf_range(-HALF.x, HALF.x), dice.randf_range(-HALF.y, HALF.y * 0.5))
		draw_circle(star, dice.randf_range(0.8, 2.4), Color(1.0, 0.96, 0.88, dice.randf_range(0.35, 1.0)))
	var moon := Vector2(330, -210)
	for i in 4:
		draw_circle(moon, 150.0 - i * 24.0, Color(0.9, 0.92, 1.0, 0.045))
	draw_circle(moon, 56.0, Color(0.98, 0.96, 0.88))
	for crater in [Vector3(-18, -12, 11), Vector3(14, 16, 14), Vector3(20, -22, 7), Vector3(-14, 26, 7)]:
		draw_circle(moon + Vector2(crater.x, crater.y), crater.z, Color(0.86, 0.84, 0.8))


func _draw_storm() -> void:
	# Two quick flashes every few seconds
	var beat := fmod(time, 5.3)
	var bright := maxf(1.0 - absf(beat - 0.1) * 9.0, 0.0) + maxf(1.0 - absf(beat - 0.38) * 7.0, 0.0) * 0.6
	var top := Color(0.06, 0.05, 0.13).lerp(Color(0.5, 0.45, 0.75), bright * 0.35)
	var bottom := Color(0.27, 0.22, 0.4).lerp(Color(0.8, 0.75, 1.0), bright * 0.35)
	draw_polygon(PackedVector2Array([-HALF, Vector2(HALF.x, -HALF.y), HALF, Vector2(-HALF.x, HALF.y)]),
		PackedColorArray([top, top, bottom, bottom]))
	if bright > 0.05:
		var dice := RandomNumberGenerator.new()
		dice.seed = int(time / 5.3) + 3
		var spot := Vector2(dice.randf_range(-450, 450), -HALF.y)
		var line := PackedVector2Array([spot])
		for i in 9:
			spot += Vector2(dice.randf_range(-45, 45), 52)
			line.append(spot)
		draw_polyline(line, Color(0.9, 0.85, 1.0, minf(bright, 1.0)), 3.0)
	# Heavy clouds roll past
	for row in 3:
		for i in 9:
			var x := fmod(i * 190.0 + row * 83.0 + time * (9.0 + row * 6.0), 1710.0) - 855.0
			var big := 95.0 + fmod(i * 37.0 + row * 19.0, 50.0)
			draw_circle(Vector2(x, -HALF.y + 10.0 + (2 - row) * 46.0), big, Color(0.13 + row * 0.03, 0.12 + row * 0.03, 0.23 + row * 0.04).lerp(Color(0.6, 0.55, 0.8), bright * 0.25))
