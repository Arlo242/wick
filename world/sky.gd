extends Node2D
## The night sky outside the cave: stars and a moon. It follows the camera.

const HALF := Vector2(720, 420)


func _process(_delta: float) -> void:
	var camera := get_viewport().get_camera_2d()
	if camera:
		position = camera.get_screen_center_position()


func _draw() -> void:
	var top := Color(0.07, 0.09, 0.24)
	var bottom := Color(0.36, 0.3, 0.52)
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
