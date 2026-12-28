extends Node2D
## The far-away cave behind the room. Slower layers look further away.

@export var room_size := Vector2(2000, 900)
@export_range(0.0, 1.0) var distance := 0.5   # 0 = close, 1 = very far
@export var color := Color(0.1, 0.11, 0.2)
@export var pattern := 1


func _process(_delta: float) -> void:
	var camera := get_viewport().get_camera_2d()
	if camera:
		position = (camera.get_screen_center_position() - room_size / 2.0) * distance


func _draw() -> void:
	var dice := RandomNumberGenerator.new()
	dice.seed = pattern
	var x := -300.0
	while x < room_size.x + 300.0:
		var wide := dice.randf_range(60, 170)
		var middle := dice.randf_range(0.3, 0.75) * room_size.y
		if dice.randf() < 0.45:
			# A column of melted wax, thick at both ends
			var thin := wide * 0.32
			var points := PackedVector2Array()
			for i in 21:
				var t := i / 20.0
				points.append(Vector2(x - lerpf(thin, wide, pow(absf(t * 2.0 - 1.0), 3.0)), lerpf(-400, room_size.y + 400, t)))
			for i in range(20, -1, -1):
				var t := i / 20.0
				points.append(Vector2(x + lerpf(thin, wide, pow(absf(t * 2.0 - 1.0), 3.0)), lerpf(-400, room_size.y + 400, t)))
			draw_colored_polygon(points, color)
		else:
			# A hanging spike above and a mound below
			draw_colored_polygon(PackedVector2Array([Vector2(x - wide, -400), Vector2(x + wide, -400),
				Vector2(x + wide * 0.25, middle * 0.5), Vector2(x, middle * 0.75), Vector2(x - wide * 0.3, middle * 0.45)]), color)
			draw_circle(Vector2(x, room_size.y + 60), wide * 1.5, color)
		x += dice.randf_range(130, 300)
