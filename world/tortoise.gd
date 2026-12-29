@tool
extends "res://world/villager.gd"
## Umber, the old shaman tortoise of Tallow Village. Candles have melted onto
## his shell for a hundred years. He teaches Firegate.

const SKIN := Color(0.5, 0.56, 0.4)
const DARK_SKIN := Color(0.35, 0.4, 0.3)
const SHELL := Color(0.46, 0.3, 0.2)
const DARK_SHELL := Color(0.28, 0.18, 0.14)
const PLATE := Color(0.62, 0.42, 0.26)
const OLD_WAX := Color(0.94, 0.88, 0.76)
const PAINT := Color(1.0, 0.55, 0.2)
const INK := Color(0.12, 0.09, 0.1)


func _draw() -> void:
	var breath := sin(time * 1.3) * 1.2
	# Everything is drawn facing right, then flipped to face Wick
	draw_set_transform(Vector2.ZERO, 0.0, Vector2(facing, 1.0))
	draw_colored_polygon(PackedVector2Array([Vector2(-38, -12), Vector2(-56, -5), Vector2(-38, -4)]), DARK_SKIN)
	for x in [-26.0, 24.0]:
		draw_rect(Rect2(x - 9, -14, 18, 14), DARK_SKIN)
	# Neck and head, slowly nodding
	var head := Vector2(52, -36 + breath * 1.6)
	draw_line(Vector2(30, -18), head + Vector2(-4, 4), DARK_SKIN, 17.0)
	draw_line(Vector2(30, -20), head + Vector2(-4, 1), SKIN, 12.0)
	draw_circle(head, 12.0, SKIN)
	draw_circle(head + Vector2(7, 3), 8.5, SKIN)
	draw_line(head + Vector2(4, 7), head + Vector2(14, 5), INK, 1.5)
	if fmod(time, 5.0) > 4.7:
		draw_line(head + Vector2(2, -3), head + Vector2(8, -3), INK, 2.0)
	else:
		draw_circle(head + Vector2(5, -3), 2.8, INK)
		draw_circle(head + Vector2(6, -4), 1.0, Color.WHITE)
	draw_line(head + Vector2(0, -8), head + Vector2(9, -7), OLD_WAX, 3.5)  # a bushy eyebrow
	draw_arc(head + Vector2(-3, 1), 5.0, 1.2, 4.6, 10, PAINT, 2.0)
	# A beard of wax
	draw_colored_polygon(PackedVector2Array([head + Vector2(0, 9), head + Vector2(13, 9), head + Vector2(8, 24 + breath), head + Vector2(3, 18)]), OLD_WAX)
	# Shell
	var shell := PackedVector2Array()
	for i in 21:
		var angle := PI + PI * i / 20.0
		shell.append(Vector2(-4 + cos(angle) * 44.0, -10 + sin(angle) * (44.0 + breath)))
	draw_colored_polygon(shell, SHELL)
	for i in 5:
		var middle := Vector2(-34 + i * 15.0, -22 - sin((i + 0.5) / 5.0 * PI) * 17.0)
		var plate := PackedVector2Array()
		for k in 6:
			plate.append(middle + Vector2.from_angle(TAU * k / 6.0) * Vector2(8.0, 9.0))
		draw_colored_polygon(plate, PLATE)
		draw_polyline(plate + PackedVector2Array([plate[0]]), DARK_SHELL, 1.5)
	draw_polyline(shell, DARK_SHELL, 2.5)
	draw_rect(Rect2(-50, -14, 92, 7), DARK_SHELL)
	draw_rect(Rect2(-50, -14, 92, 2), PLATE)
	# Candles that have melted onto it
	for candle in [[-26.0, -44.0, 12.0], [-6.0, -53.0, 19.0], [14.0, -48.0, 10.0]]:
		var foot := Vector2(candle[0], candle[1] - breath + 3.0)
		var high: float = candle[2]
		draw_circle(foot, 7.0, OLD_WAX)
		draw_line(foot + Vector2(-5, 0), foot + Vector2(-6, 9), OLD_WAX, 3.5)
		draw_line(foot + Vector2(4, 0), foot + Vector2(5, 13), OLD_WAX, 3.0)
		draw_rect(Rect2(foot + Vector2(-5, -high), Vector2(10, high)), OLD_WAX)
		draw_rect(Rect2(foot + Vector2(-5, -high), Vector2(3, high)), OLD_WAX.darkened(0.18))
		var tip := foot + Vector2(sin(time * 7.0 + candle[0]) * 1.6, -high - 17.0)
		draw_circle(foot + Vector2(0, -high - 5), 4.6, PAINT)
		draw_colored_polygon(PackedVector2Array([foot + Vector2(-4.4, -high - 6), foot + Vector2(4.4, -high - 6), tip]), PAINT)
		draw_circle(foot + Vector2(0, -high - 4), 2.2, Color(1.0, 0.94, 0.7))
	# A small ring of fire hangs in the air in front of him
	var ring := Vector2(82, -52 + sin(time * 1.7) * 4.0)
	for i in 12:
		var out := Vector2.from_angle(TAU * i / 12.0 + time * 1.4)
		draw_circle(ring + out * 12.0, 3.4 + sin(time * 8.0 + i) * 1.0, Color(1.0, 0.45, 0.15, 0.85))
		draw_circle(ring + out * 11.0, 1.6, Color(1.0, 0.85, 0.45))
	draw_set_transform(Vector2.ZERO)
	_draw_prompt(-108.0)
