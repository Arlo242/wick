@tool
extends "res://world/villager.gd"
## Hush, the shaman owl on the mountain. The first time Wick talks to her,
## she teaches him to breathe fire. This also draws her.

const Gear := preload("res://player/gear.gd")
const FEATHER := Color(0.86, 0.9, 0.98)
const SHADE := Color(0.62, 0.68, 0.84)
const GOLD := Color(1.0, 0.82, 0.4)
const DARK := Color(0.12, 0.1, 0.2)


func _talk(player: Node2D) -> void:
	super(player)
	player.get_gear(Gear.find("fire_breath"))
	Sfx.play("lantern")


func _draw() -> void:
	var breath := sin(time * 1.7) * 1.2
	draw_set_transform(Vector2.ZERO, 0.0, Vector2(facing, 1.0))
	# Perch: an old gear on a post
	draw_line(Vector2(0, 0), Vector2(0, -20), Color(0.36, 0.28, 0.32), 9.0)
	for i in 8:
		draw_line(Vector2(0, -24), Vector2(0, -24) + Vector2.from_angle(i * TAU / 8.0) * Vector2(27, 8), Color(0.62, 0.46, 0.3), 7.0)
	draw_set_transform(Vector2(0, -24), 0.0, Vector2(facing, 0.35))
	draw_circle(Vector2.ZERO, 22.0, Color(0.72, 0.54, 0.34))
	draw_set_transform(Vector2(0, -28), 0.0, Vector2(facing, 1.0))
	# Tail, body and folded wings
	draw_colored_polygon(PackedVector2Array([Vector2(-8, -8), Vector2(-20, 14), Vector2(-6, 12), Vector2(2, -4)]), SHADE)
	var body := PackedVector2Array()
	for i in 20:
		var a := i * TAU / 20.0
		body.append(Vector2(cos(a) * 21.0, -27.0 + sin(a) * 28.0 + breath * 0.4))
	draw_colored_polygon(body, FEATHER)
	for row in 4:
		for i in 3 + row % 2:
			draw_arc(Vector2((i - 1.0 - (row % 2) * 0.5) * 9.0 + 3.0, -30.0 + row * 8.0), 4.0, 0.2, PI - 0.2, 6, SHADE, 2.0)
	draw_colored_polygon(PackedVector2Array([Vector2(-12, -46 + breath), Vector2(-24, -30), Vector2(-20, -6), Vector2(-9, -14), Vector2(-5, -34)]), SHADE)
	for i in 3:
		draw_line(Vector2(-14, -34 + i * 8), Vector2(-20, -22 + i * 8), FEATHER, 2.0)
	for x in [-6.0, 6.0]:
		for toe in [-3.0, 0.0, 3.0]:
			draw_line(Vector2(x, -1), Vector2(x + toe, 5), GOLD, 2.5)
	# A cloak pin with a little lightning bolt
	draw_circle(Vector2(6, -36 + breath), 6.0, Color(0.36, 0.26, 0.55))
	draw_polyline(PackedVector2Array([Vector2(8, -41 + breath), Vector2(4, -36 + breath), Vector2(8, -36 + breath), Vector2(4, -31 + breath)]), GOLD, 2.0)
	# Head with ear tufts, a pale face and huge eyes
	var head := Vector2(3, -60 + breath)
	for side in [-1.0, 1.0]:
		draw_colored_polygon(PackedVector2Array([head + Vector2(side * 6, -12), head + Vector2(side * 19, -27), head + Vector2(side * 17, -6)]), SHADE)
	draw_circle(head, 19.0, FEATHER)
	for x in [-7.5, 8.5]:
		draw_circle(head + Vector2(x, 0), 10.0, Color(1, 0.98, 0.94))
		draw_arc(head + Vector2(x, 0), 10.0, 0.0, TAU, 20, SHADE, 1.5)
		if fmod(time, 4.6) > 4.4:
			draw_line(head + Vector2(x - 6, 0), head + Vector2(x + 6, 0), DARK, 2.0)
		else:
			draw_circle(head + Vector2(x, 0), 6.5, GOLD)
			draw_circle(head + Vector2(x + 1, 0), 3.8, DARK)
			draw_circle(head + Vector2(x + 2.2, -1.6), 1.4, Color.WHITE)
	draw_colored_polygon(PackedVector2Array([head + Vector2(-3, 5), head + Vector2(4, 5), head + Vector2(1, 13)]), GOLD)
	for i in 3:
		draw_circle(head + Vector2(-5 + i * 5.5, -14 - (i % 2) * 2), 1.8, Color(0.55, 0.4, 1.0))
	# Small flames she breathes out circle around her
	for i in 3:
		var turn := time * 1.1 + i * TAU / 3.0
		var spot := Vector2(cos(turn) * 46.0, -44.0 + sin(turn * 2.0) * 12.0)
		draw_circle(spot, 8.0, Color(1.0, 0.55, 0.2, 0.22))
		draw_circle(spot, 4.0, Color(1.0, 0.6, 0.22))
		draw_colored_polygon(PackedVector2Array([spot + Vector2(-3.6, -1), spot + Vector2(sin(time * 9.0 + i) * 1.5, -11), spot + Vector2(3.6, -1)]), Color(1.0, 0.6, 0.22))
	draw_set_transform(Vector2.ZERO)
	_draw_prompt(-128.0)
