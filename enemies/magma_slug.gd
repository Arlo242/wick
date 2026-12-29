extends "res://enemies/drip.gd"
## A slow slug made of lava. The ground stays hot behind it for a moment, so
## jump over the glowing trail.

const Paint := preload("res://enemies/paint.gd")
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
	var crust := Color(0.25, 0.15, 0.16).lerp(Color.WHITE, flash)
	var hot := Color(1.0, 0.46 + 0.1 * sin(time * 5.0), 0.12)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2(facing, 1.0))
	var stretch := sin(time * 5.0) * 3.0
	draw_circle(Vector2(0, -14), 36.0, Color(1.0, 0.4, 0.1, 0.09))
	# The soft foot it slides on, with a rippling edge
	var foot := PackedVector2Array([Vector2(-41 - stretch, -1)])
	var foot_wide := []
	for i in 17:
		foot.append(Vector2(lerpf(-38.0 - stretch, 40.0 + stretch, i / 16.0), -4.0 + sin(i * 1.2 - time * 9.0) * 0.8))
	for i in 18:
		foot_wide.append(1.0 + 4.6 * pow(sin(PI * (i + 0.6) / 18.2), 0.5))
	Paint.tube(self, foot, foot_wide, hot)
	# A slimy body that glows from within
	var back := PackedVector2Array()
	var wide := []
	for i in 21:
		var t := i / 20.0
		back.append(Vector2(lerpf(-39.0 - stretch, 37.0 + stretch, t), -4.0 - 10.0 * pow(sin(PI * minf(t * 0.9 + 0.05, 1.0)), 0.8) - 3.0 * t * t))
		wide.append(0.6 + 12.0 * pow(sin(PI * clampf(t * 0.88, 0.0, 1.0)), 0.75) + sin(time * 5.0 + t * 9.0) * 0.6 * t)
	Paint.tube(self, back, wide, hot.darkened(0.22))
	# Cooling plates of rock on its back, with lava in the cracks between them
	for i in 6:
		var at := Vector2(-27.0 + i * 9.6 + stretch * (i / 5.0 - 0.4), -17.0 - 4.5 * sin(PI * (i + 1) / 7.0) + sin(time * 5.0 + i) * 0.7)
		var big: float = [9.0, 11.5, 13.0, 13.0, 12.0, 9.5][i]
		draw_circle(at, big * 0.62, Color(1.0, 0.75, 0.3))
		Paint.stone(self, at, Vector2(big + 1.0, 13.0 + big * 0.5), 0.12 * (i - 2.5), 300 + i, crust)
	for i in 4:
		var x := -22.0 + i * 11.5
		draw_line(Vector2(x, -13), Vector2(x + 3, -8), Color(1.0, 0.85, 0.4, 0.5 + 0.4 * sin(time * 4.0 + i)), 1.5, true)
	# Long feelers below, and eyes on stalks
	for x in [36.0, 40.0]:
		Paint.tube(self, Paint.bend(Vector2(x - 3, -7), Vector2(x + 5, -8), Vector2(x + 7 + stretch, -3), 4), [2.4, 2.0, 1.8, 1.5, 1.2], hot)
	for side in [27.0, 36.0]:
		var tip := Vector2(side + 2.0 + stretch, -29.0 + sin(time * 4.0 + side) * 2.0)
		Paint.tube(self, Paint.bend(Vector2(side - 5.0, -12), Vector2(side - 4.0, -23), tip, 6), [4.4, 3.6, 3.0, 2.6, 2.4, 2.4, 2.4], hot.darkened(0.1))
		Paint.eye(self, tip, 4.4, Vector2(0.8, 0.3), Color(0.3, 0.05, 0.02), Color(1.0, 0.72, 0.35))
	draw_set_transform(Vector2.ZERO)
