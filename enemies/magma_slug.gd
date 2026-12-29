extends "res://enemies/drip.gd"
## A slow slug made of lava. The ground stays hot behind it for a moment, so
## jump over the glowing trail.

const HotSpot := preload("res://enemies/hot_spot.gd")

var drop_left := 0.3


func _physics_process(delta: float) -> void:
	super(delta)
	drop_left -= delta
	if drop_left <= 0.0 and not dead and is_on_floor():
		drop_left = 0.42
		var spot := Node2D.new()
		spot.set_script(HotSpot)
		spot.position = position - Vector2(facing * 34.0, 0)
		get_parent().add_child(spot)


func _draw() -> void:
	var crust := Color(0.27, 0.13, 0.17).lerp(Color.WHITE, flash)
	var hot := Color(1.0, 0.5 + 0.1 * sin(time * 5.0), 0.15)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2(facing, 1.0))
	var stretch := sin(time * 5.0) * 3.0
	draw_circle(Vector2(0, -14), 34.0, Color(1.0, 0.4, 0.1, 0.1))
	draw_colored_polygon(PackedVector2Array([Vector2(-37 - stretch, 0), Vector2(-28, -9), Vector2(26, -12), Vector2(37 + stretch, -7), Vector2(39 + stretch, 0)]), hot)
	# Its back is a row of cooling plates with lava glowing between them
	for i in 4:
		var x := -21.0 + i * 13.0
		var tall: float = [15.0, 23.0, 25.0, 19.0][i] + sin(time * 5.0 + i) * 1.5
		draw_colored_polygon(PackedVector2Array([Vector2(x - 8, -5), Vector2(x - 6, -tall), Vector2(x + 1, -tall - 6), Vector2(x + 6, -tall + 2), Vector2(x + 5, -5)]), crust)
	for side in [27.0, 36.0]:
		var tip := Vector2(side + stretch, -27.0 + sin(time * 4.0 + side) * 2.0)
		draw_line(Vector2(side - 3.0, -8), tip, hot.darkened(0.15), 4.0)
		draw_circle(tip, 5.0, Color(1.0, 0.95, 0.75))
		draw_circle(tip + Vector2(1.5, 0), 2.3, Color(0.16, 0.05, 0.08))
	draw_set_transform(Vector2.ZERO)
