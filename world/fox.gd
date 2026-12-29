@tool
extends "res://world/villager.gd"
## Rowan, the shaman fox. Talks and sells like any villager, but looks like
## a fox. In his den he sells fire. On the mountain he teaches Fire Breath.

const Gear := preload("res://player/gear.gd")

const FUR := Color(0.93, 0.48, 0.2)
const DARK_FUR := Color(0.72, 0.32, 0.14)
const CREAM := Color(1.0, 0.92, 0.8)
const PAINT := Color(0.72, 0.42, 1.0)
const DARK := Color(0.16, 0.09, 0.12)

## The id in gear.gd of a spell he teaches for free. Empty for none.
@export var teaches := ""


func _talk(player: Node2D) -> void:
	super(player)
	if teaches != "" and not player.gear.has(teaches):
		player.get_gear(Gear.find(teaches))
		Sfx.play("lantern")


func _draw() -> void:
	var breath := sin(time * 2.0) * 1.0
	# Everything is drawn facing right, then flipped to face Wick
	draw_set_transform(Vector2.ZERO, 0.0, Vector2(facing, 1.0))

	# Big fluffy tail, swishing behind
	var swish := sin(time * 1.6) * 6.0
	for i in 9:
		var t := i / 8.0
		var spot := Vector2(-12.0 - sin(t * 2.3) * 30.0, -8.0 - t * 40.0 + swish * t * 0.4)
		var puff := 7.0 + sin(t * PI * 0.85) * 9.0
		draw_circle(spot, puff, CREAM if i > 6 else FUR.lerp(DARK_FUR, 0.25))

	# Staff with a spirit flame and two little charms
	draw_line(Vector2(27, 0), Vector2(23, -70), Color(0.45, 0.3, 0.2), 4.0)
	draw_arc(Vector2(22, -77), 8.0, 0.6, TAU - 0.4, 14, Color(0.45, 0.3, 0.2), 3.5)
	_spirit(Vector2(22, -78), 5.0)
	for side in [-5.0, 6.0]:
		var hang := Vector2(23 + side + sin(time * 2.4 + side) * 1.5, -58)
		draw_line(Vector2(23, -68), hang, CREAM, 1.5)
		draw_circle(hang, 2.5, PAINT.lightened(0.3))

	# Sitting body, back leg, chest and front legs
	draw_colored_polygon(PackedVector2Array([Vector2(-19, 0), Vector2(-21, -14), Vector2(-13, -32),
		Vector2(0, -44 + breath), Vector2(12, -40 + breath), Vector2(15, -20), Vector2(15, 0)]), FUR)
	draw_circle(Vector2(-10, -11), 11.5, DARK_FUR)
	draw_circle(Vector2(-9, -11), 9.5, FUR)
	draw_colored_polygon(PackedVector2Array([Vector2(3, -40 + breath), Vector2(13, -38 + breath),
		Vector2(15, -20), Vector2(9, -13), Vector2(4, -22)]), CREAM)
	for x in [5.0, 12.0]:
		draw_line(Vector2(x, -18), Vector2(x, -3), FUR, 7.0)
		draw_line(Vector2(x, -8), Vector2(x, -2), DARK, 7.0)
	draw_line(Vector2(-15, -2), Vector2(-3, -2), DARK, 5.0)

	# A shaman's cloak of leaves and a bead necklace
	for i in 5:
		var leaf := Vector2(-13.0 + i * 5.0, -31.0 - i * 2.0 + breath)
		draw_colored_polygon(PackedVector2Array([leaf + Vector2(-4, -3), leaf + Vector2(4, -4), leaf + Vector2(-2, 12)]),
			Color(0.3, 0.52, 0.36) if i % 2 else Color(0.38, 0.6, 0.4))
	for i in 5:
		draw_circle(Vector2(1.0 + i * 3.4, -36.0 + sin(i / 4.0 * PI) * 5.0 + breath), 2.2, PAINT if i % 2 else CREAM)

	# Head: ears, face, snout
	var head := Vector2(8, -54 + breath)
	# Feathers behind the ears
	for i in 3:
		var lean := -2.5 + i * 0.32
		var tip := head + Vector2(-5, -6) + Vector2.from_angle(lean) * (27.0 + (i % 2) * 5.0)
		draw_line(head + Vector2(-5, -6), tip, PAINT.lerp(CREAM, i * 0.3), 5.0)
		draw_circle(tip, 3.0, DARK)
	for ear in [Vector2(-9, -7), Vector2(5, -9)]:
		var twitch := 2.0 if fmod(time + ear.x, 4.0) > 3.85 else 0.0
		draw_colored_polygon(PackedVector2Array([head + ear + Vector2(-6, 4), head + ear + Vector2(-1 + twitch, -16), head + ear + Vector2(7, 2)]), FUR)
		draw_colored_polygon(PackedVector2Array([head + ear + Vector2(-2.5, 1), head + ear + Vector2(-0.5 + twitch, -10), head + ear + Vector2(4, 1)]), DARK)
	draw_circle(head, 14.0, FUR)
	draw_colored_polygon(PackedVector2Array([head + Vector2(6, -5), head + Vector2(24, 4),
		head + Vector2(22, 8), head + Vector2(5, 12), head + Vector2(-4, 9)]), CREAM)
	draw_colored_polygon(PackedVector2Array([head + Vector2(4, -9), head + Vector2(24, 3), head + Vector2(8, 3)]), FUR)
	draw_circle(head + Vector2(23, 4), 3.0, DARK)
	draw_line(head + Vector2(20, 8), head + Vector2(12, 9), DARK, 1.5)
	# Wise half-closed eye and painted marks
	if fmod(time, 4.2) > 4.0:
		draw_line(head + Vector2(3, -1), head + Vector2(9, -1), DARK, 2.0)
	else:
		draw_circle(head + Vector2(6, -1), 3.2, DARK)
		draw_circle(head + Vector2(7, -2), 1.2, Color.WHITE)
		draw_line(head + Vector2(2, -4), head + Vector2(10, -3), DARK_FUR, 2.0)
	draw_circle(head + Vector2(-1, -9), 2.0, PAINT)
	for i in 2:
		draw_line(head + Vector2(-5 + i * 4, 5), head + Vector2(-3 + i * 4, 10), PAINT, 2.0)

	# Spirit flames drift around
	for i in 3:
		var turn := time * 0.9 + i * TAU / 3.0
		_spirit(Vector2(cos(turn) * 50.0, -46.0 + sin(turn * 2.0) * 13.0), 4.0)

	draw_set_transform(Vector2.ZERO)
	_draw_prompt(-112.0)


func _spirit(spot: Vector2, big: float) -> void:
	draw_circle(spot, big * 2.0, Color(PAINT, 0.25))
	draw_circle(spot, big, PAINT)
	draw_colored_polygon(PackedVector2Array([spot + Vector2(-big * 0.9, -big * 0.3), spot + Vector2(big * 0.9, -big * 0.3),
		spot + Vector2(sin(time * 9.0 + spot.x) * 1.5, -big * 2.8)]), PAINT)
	draw_circle(spot, big * 0.45, Color.WHITE)
