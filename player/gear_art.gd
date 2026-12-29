extends RefCounted
## Pictures of the gear. Wick's hand, the corner of the screen and the
## inventory all use these. "on" is the thing that does the drawing.

const Piece := preload("res://world/piece.gd")
const INK := Color(0.13, 0.09, 0.12)
## Wood, stone and sparkle colors.
const STAFFS := {
	"storm_staff": [Color(0.42, 0.32, 0.46), Color(1.0, 0.84, 0.3), Color(0.8, 0.65, 1.0)],
	"ice_staff": [Color(0.5, 0.62, 0.74), Color(0.45, 0.8, 1.0), Color(0.9, 1.0, 1.0)],
	"wind_staff": [Color(0.62, 0.5, 0.34), Color(0.5, 0.95, 0.7), Color(0.85, 1.0, 0.92)],
	"fire_staff": [Color(0.36, 0.2, 0.18), Color(1.0, 0.42, 0.12), Color(1.0, 0.75, 0.3)],
}


## A weapon held at "hand", pointing along "angle".
static func draw_weapon(on: CanvasItem, id: String, hand: Vector2, angle: float, time: float) -> void:
	var along := Vector2.from_angle(angle)
	if id == "spear":
		var tip := hand + along * 66.0
		var end := hand - along * 18.0
		var neck := tip - along * 16.0
		on.draw_line(end, tip - along * 3.0, INK, 6.0)
		on.draw_line(end, neck, Color(0.86, 0.68, 0.42), 4.0)
		on.draw_line(end + along.orthogonal(), neck + along.orthogonal(), Color(1.0, 0.88, 0.64), 1.2)
		var side := along.orthogonal() * 3.2
		on.draw_colored_polygon(PackedVector2Array([neck + side, tip + along * 4.0, neck - side]), Color(1.0, 0.92, 0.72))
		# Red thread wound around it
		for i in 3:
			var spot := neck - along * (3.0 + i * 3.5)
			on.draw_line(spot - side, spot + side, Color(0.85, 0.25, 0.25), 2.0)
		return
	if id.ends_with("_staff"):
		# A twisted branch holding a magic stone in its fork
		var look: Array = STAFFS[id]
		var side := along.orthogonal()
		var end := hand - along * 26.0
		var fork := hand + along * 38.0
		var wood := PackedVector2Array([end, hand - along * 8.0 + side * 1.5, hand + along * 14.0 - side * 2.0, fork])
		on.draw_polyline(wood, INK, 8.0)
		on.draw_polyline(wood, look[0], 5.0)
		for way in [-1.0, 1.0]:
			var claw := PackedVector2Array([fork, fork + along * 7.0 + side * way * 10.0, fork + along * 20.0 + side * way * 8.0])
			on.draw_polyline(claw, INK, 6.0)
			on.draw_polyline(claw, look[0].lightened(0.15), 3.5)
		for i in 3:
			on.draw_line(hand - along * (2.0 + i * 4.0) - side * 3.5, hand - along * (2.0 + i * 4.0) + side * 3.5, Color(1.0, 0.8, 0.35), 2.0)
		var gem := fork + along * 13.0
		on.draw_circle(gem, 15.0 + sin(time * 9.0) * 2.0, Color(look[1], 0.24))
		on.draw_colored_polygon(PackedVector2Array([gem + along * 11.0, gem + side * 7.0, gem - along * 9.0, gem - side * 7.0]), look[1])
		on.draw_colored_polygon(PackedVector2Array([gem + along * 11.0, gem + side * 2.0, gem - along * 9.0, gem - side * 7.0]), look[1].lightened(0.65))
		for i in 2:
			var a := time * 5.0 + i * PI
			var spot := gem + Vector2.from_angle(a) * 12.0
			on.draw_polyline(PackedVector2Array([spot, spot + Vector2.from_angle(a + 0.7) * 6.0, spot + Vector2.from_angle(a) * 11.0]), look[2], 1.8)
		return
	if id == "bomb":
		draw_bomb(on, hand + along * 12.0, time)
		return
	if id == "magma_scythe":
		var side := along.orthogonal()
		var end := hand + along * 46.0
		on.draw_line(hand - along * 24.0, end, INK, 7.0)
		on.draw_line(hand - along * 23.0, end, Color(0.38, 0.22, 0.24), 4.5)
		# A curved blade of glowing magma
		var blade := PackedVector2Array()
		for i in 9:
			var t := i / 8.0
			blade.append(end + side * (6.0 - 44.0 * t) + along * (9.0 * sin(t * PI) - 20.0 * t * t + 5.0))
		for i in range(8, -1, -1):
			var t := i / 8.0
			blade.append(end + side * (6.0 - 44.0 * t) + along * (9.0 * sin(t * PI) - 20.0 * t * t - 8.0 * (1.0 - t)))
		on.draw_colored_polygon(blade, Color(1.0, 0.42 + 0.08 * sin(time * 5.0), 0.1))
		on.draw_polyline(blade.slice(0, 9), Color(1.0, 0.9, 0.5), 3.0)
		on.draw_circle(end, 5.0, Color(0.27, 0.13, 0.16))
		return
	if id == "obsidian_dagger":
		var side := along.orthogonal()
		var tip := hand + along * 38.0
		on.draw_line(hand - along * 11.0, hand + along * 4.0, INK, 8.0)
		on.draw_line(hand - along * 10.0, hand + along * 3.0, Color(0.75, 0.4, 0.2), 5.0)
		on.draw_line(hand + along * 4.0 - side * 9.0, hand + along * 4.0 + side * 9.0, Color(0.95, 0.62, 0.25), 4.0)
		var blade := PackedVector2Array([hand + along * 5.0 - side * 6.0, hand + along * 24.0 - side * 7.0, tip, hand + along * 20.0 + side * 5.0, hand + along * 5.0 + side * 5.0])
		on.draw_colored_polygon(blade, Color(0.18, 0.12, 0.27))
		blade.append(blade[0])
		on.draw_polyline(blade, Color(0.72, 0.55, 1.0), 2.0)
		return
	if id == "trident":
		var side := along.orthogonal()
		var coral := Color(1.0, 0.5, 0.52)
		var neck := hand + along * 48.0
		on.draw_line(hand - along * 24.0, neck, INK, 7.0)
		on.draw_line(hand - along * 23.0, neck, coral.darkened(0.2), 4.5)
		for way in [-1.0, 0.0, 1.0]:
			var prong := PackedVector2Array([neck, neck + side * way * 13.0 + along * 4.0, neck + side * way * 12.0 + along * (28.0 if way == 0.0 else 22.0)])
			on.draw_polyline(prong, INK, 7.0)
			on.draw_polyline(prong, coral, 4.0)
			on.draw_circle(prong[2], 2.5, Color(1.0, 0.9, 0.85))
		on.draw_circle(neck, 5.0, Color(0.55, 0.95, 1.0))
		return
	if id == "hammer":
		# A matchbox on a stick
		var side := along.orthogonal()
		on.draw_line(hand - along * 16.0, hand + along * 34.0, INK, 8.0)
		on.draw_line(hand - along * 15.0, hand + along * 33.0, Color(0.86, 0.68, 0.42), 5.0)
		var head := hand + along * 40.0
		for layer in [[15.0, 23.0, INK], [12.5, 20.5, Color(0.85, 0.3, 0.25)], [12.5, 12.0, Color(0.98, 0.86, 0.6)]]:
			var a: Vector2 = along * layer[0]
			var b: Vector2 = side * layer[1]
			on.draw_colored_polygon(PackedVector2Array([head - a - b, head + a - b, head + a + b, head - a + b]), layer[2])
		for way in [-1.0, 1.0]:
			on.draw_line(head + side * way * 21.0 - along * 11.0, head + side * way * 21.0 + along * 11.0, Color(0.35, 0.22, 0.24), 4.0)
		on.draw_circle(head, 5.0, Color(1.0, 0.5, 0.2))
		return
	if id == "quill":
		for turn in [-0.35, 0.0, 0.35]:
			draw_quill(on, hand + Vector2.from_angle(angle + turn) * 16.0, angle + turn)
		return
	if id == "hairpin":
		draw_hairpin(on, hand + along * 14.0, angle)
		return
	if id == "bow":
		# The bow, its string, and an arrow ready to go
		var side := along.orthogonal()
		var wood := PackedVector2Array()
		for i in 13:
			var a := lerpf(-1.25, 1.25, i / 12.0)
			wood.append(hand - along * 8.0 + along * cos(a) * 20.0 + side * sin(a) * 25.0)
		on.draw_line(wood[0], hand - along * 9.0, Color(0.95, 0.92, 0.85), 1.5)
		on.draw_line(wood[12], hand - along * 9.0, Color(0.95, 0.92, 0.85), 1.5)
		on.draw_polyline(wood, INK, 7.0)
		on.draw_polyline(wood, Color(0.72, 0.42, 0.24), 4.5)
		draw_arrow(on, hand + along * 12.0, angle)
		return
	if id == "needle":
		var point := hand + along * 34.0
		on.draw_line(hand - along * 12.0, point, INK, 5.0)
		on.draw_line(hand - along * 11.0, point - along, Color(0.72, 0.78, 0.9), 3.0)
		on.draw_line(hand - along * 9.0, point - along * 3.0, Color.WHITE, 1.0)
		on.draw_arc(hand - along * 14.0, 4.0, 0.0, TAU, 12, Color(0.72, 0.78, 0.9), 2.0)
		# A bit of blue thread through the eye
		var loose := hand - along * 14.0
		on.draw_polyline(PackedVector2Array([loose, loose + Vector2(-5, 6 + sin(time * 4.0)), loose + Vector2(-3, 13), loose + Vector2(-8 + sin(time * 3.0) * 2.0, 18)]), Color(0.35, 0.6, 1.0), 1.8)
		return
	var tip := hand + along * 40.0
	on.draw_line(hand - along * 8.0, tip, INK, 6.0)
	on.draw_line(hand - along * 7.0, tip, Color(0.62, 0.42, 0.24), 4.0)
	on.draw_line(hand - along * 5.0 + along.orthogonal(), tip + along.orthogonal(), Color(0.8, 0.6, 0.38), 1.2)
	on.draw_line(tip - along * 9.0, tip, Color(0.25, 0.16, 0.14), 4.0)
	if id == "blue_match":
		on.draw_circle(tip, 9.0 + sin(time * 15.0) * 1.5, Color(0.25, 0.6, 1.0, 0.45))
		on.draw_circle(tip, 5.5, Color(0.6, 0.88, 1.0))
	else:
		on.draw_circle(tip, 5.5, Color(0.6, 0.12, 0.12))
		on.draw_circle(tip, 4.2, Color(0.88, 0.24, 0.18))
		on.draw_circle(tip - Vector2(1.2, 1.5), 1.4, Color(1.0, 0.6, 0.5))


static func draw_arrow(on: CanvasItem, middle: Vector2, angle: float) -> void:
	var along := Vector2.from_angle(angle)
	var side := along.orthogonal()
	var tip := middle + along * 16.0
	var end := middle - along * 18.0
	on.draw_line(end, tip, INK, 5.0)
	on.draw_line(end, tip, Color(0.9, 0.74, 0.48), 2.6)
	on.draw_colored_polygon(PackedVector2Array([tip + along * 8.0, tip + side * 5.0, tip - side * 5.0]), Color(1.0, 0.62, 0.25))
	for way in [-1.0, 1.0]:
		on.draw_line(end + along * 6.0, end + side * way * 5.0, Color(0.9, 0.35, 0.35), 2.5)


static func draw_hairpin(on: CanvasItem, middle: Vector2, angle: float) -> void:
	var points := PackedVector2Array()
	for spot in [Vector2(17, -15), Vector2(5, -8), Vector2(-8, -5), Vector2(-13, 0), Vector2(-8, 5), Vector2(5, 8), Vector2(17, 15)]:
		points.append(middle + spot.rotated(angle))
	on.draw_polyline(points, INK, 7.0)
	on.draw_polyline(points, Color(0.78, 0.82, 0.92), 4.0)
	on.draw_circle(points[0], 3.2, Color(1.0, 0.72, 0.36))
	on.draw_circle(points[6], 3.2, Color(1.0, 0.72, 0.36))


## Any piece of gear as a small picture, about 60 pixels wide.
static func draw_icon(on: CanvasItem, id: String, middle: Vector2, time: float) -> void:
	match id:
		"match", "blue_match":
			draw_weapon(on, id, middle + Vector2(-12, 12), -PI / 4.0, time)
		"storm_staff", "ice_staff", "wind_staff", "fire_staff":
			draw_weapon(on, id, middle + Vector2(-9, 9), -PI / 4.0, time)
		"spear":
			draw_weapon(on, id, middle + Vector2(-17, 17), -PI / 4.0, time)
		"needle":
			draw_weapon(on, id, middle + Vector2(-6, 6), -PI / 4.0, time)
		"magma_scythe":
			draw_weapon(on, id, middle + Vector2(-11, 16), -PI / 3.0, time)
		"obsidian_dagger":
			draw_weapon(on, id, middle + Vector2(-10, 10), -PI / 4.0, time)
		"bomb":
			draw_bomb(on, middle, time)
		"ash_cloak":
			on.draw_colored_polygon(PackedVector2Array([middle + Vector2(-8, -17), middle + Vector2(8, -17), middle + Vector2(19, 16), middle + Vector2(9, 12), middle + Vector2(1, 19), middle + Vector2(-8, 13), middle + Vector2(-19, 17)]), Color(0.42, 0.4, 0.46))
			on.draw_line(middle + Vector2(-9, -16), middle + Vector2(9, -16), Color(1.0, 0.6, 0.25), 4.0)
			for spark in [Vector2(-9, 8), Vector2(3, 2), Vector2(10, 9)]:
				on.draw_circle(middle + spark, 2.0, Color(1.0, 0.6, 0.25, 0.6 + 0.4 * sin(time * 4.0 + spark.x)))
		"bellows":
			on.draw_colored_polygon(PackedVector2Array([middle + Vector2(-19, -12), middle + Vector2(6, -3), middle + Vector2(6, 3), middle + Vector2(-19, 12)]), Color(0.7, 0.3, 0.22))
			for x in [-14.0, -8.0, -2.0]:
				on.draw_line(middle + Vector2(x, -10 - x * 0.35 + -4), middle + Vector2(x, 10 + x * 0.35 + 4), Color(0.4, 0.15, 0.14), 2.0)
			on.draw_line(middle + Vector2(6, 0), middle + Vector2(20, 0), Color(0.9, 0.7, 0.35), 5.0)
			on.draw_circle(middle + Vector2(-21, 0), 4.0, Color(0.9, 0.7, 0.35))
		"soot_socks":
			for foot in [Vector2(-8, -3), Vector2(7, 3)]:
				var at: Vector2 = middle + foot
				on.draw_line(at + Vector2(-3, -13), at + Vector2(-3, 6), Color(0.3, 0.27, 0.34), 11.0)
				on.draw_line(at + Vector2(-3, 8), at + Vector2(8, 8), Color(0.3, 0.27, 0.34), 9.0)
				on.draw_line(at + Vector2(-9, -12), at + Vector2(3, -12), Color(1.0, 0.58, 0.25), 4.0)
		"trident":
			draw_weapon(on, id, middle + Vector2(-17, 17), -PI / 4.0, time)
		"hammer":
			draw_weapon(on, id, middle + Vector2(-18, 18), -PI / 4.0, time)
		"quill":
			draw_weapon(on, id, middle + Vector2(-7, 7), -PI / 4.0, time)
		"hairpin":
			draw_hairpin(on, middle, -0.6)
		"bow":
			draw_weapon(on, id, middle + Vector2(-2, 2), -PI / 4.0, time)
		"wick_rope":
			for i in 3:
				on.draw_arc(middle + Vector2(0, 3), 15.0 - i * 3.5, 0.0, TAU, 24, INK, 5.0)
				on.draw_arc(middle + Vector2(0, 3), 15.0 - i * 3.5, 0.0, TAU, 24, Color(0.97, 0.9, 0.72).darkened(i * 0.1), 3.0)
			on.draw_polyline(PackedVector2Array([middle + Vector2(12, 10), middle + Vector2(20, 14), middle + Vector2(18, 21)]), Color(0.97, 0.9, 0.72), 3.0)
			on.draw_circle(middle + Vector2(18, 21), 4.0 + sin(time * 6.0), Color(1.0, 0.6, 0.2))
		"bookmark":
			on.draw_colored_polygon(PackedVector2Array([middle + Vector2(-9, -20), middle + Vector2(9, -20), middle + Vector2(9, 18), middle + Vector2(0, 9), middle + Vector2(-9, 18)]), Color(0.82, 0.25, 0.32))
			on.draw_line(middle + Vector2(-6, -17), middle + Vector2(-6, 10), Color(1, 0.55, 0.55), 2.0)
			on.draw_arc(middle + Vector2(0, -6), 5.0, 0.0, TAU, 14, Color(1.0, 0.82, 0.4), 2.5)
		"paper_wings":
			var flap := sin(time * 4.0) * 3.0
			for side in [-1.0, 1.0]:
				on.draw_colored_polygon(PackedVector2Array([middle + Vector2(0, 6), middle + Vector2(side * 23, -14 + flap), middle + Vector2(side * 19, 1 + flap), middle + Vector2(side * 13, 10)]), Color(0.96, 0.92, 0.82))
				on.draw_line(middle + Vector2(0, 6), middle + Vector2(side * 19, 1 + flap), Color(0.68, 0.6, 0.55), 1.5)
				on.draw_line(middle + Vector2(side * 6, 1), middle + Vector2(side * 17, -8 + flap), Color(0.5, 0.45, 0.55), 1.2)
		"book_armor":
			on.draw_rect(Rect2(middle + Vector2(-16, -19), Vector2(32, 38)), INK)
			on.draw_rect(Rect2(middle + Vector2(-14, -17), Vector2(28, 34)), Color(0.27, 0.42, 0.62))
			on.draw_rect(Rect2(middle + Vector2(-14, -17), Vector2(6, 34)), Color(0.18, 0.28, 0.45))
			on.draw_rect(Rect2(middle + Vector2(-4, -12), Vector2(14, 24)), Color(1.0, 0.82, 0.45), false, 2.0)
			on.draw_circle(middle + Vector2(3, 0), 4.0, Color(1.0, 0.82, 0.45))
		"air_bubble":
			on.draw_circle(middle, 19.0, Color(0.55, 0.88, 1.0, 0.3))
			on.draw_arc(middle, 19.0 + sin(time * 4.0), 0.0, TAU, 28, Color(0.8, 0.97, 1.0), 2.5)
			on.draw_arc(middle, 13.0, 3.5, 4.6, 9, Color.WHITE, 3.0)
			on.draw_colored_polygon(PackedVector2Array([middle + Vector2(-6, 8), middle + Vector2(-5, -1), middle + Vector2(sin(time * 7.0) * 2.0, -12), middle + Vector2(6, 0), middle + Vector2(5, 8)]), Color(1.0, 0.65, 0.25))
		"fish_fin":
			var fin := Color(0.35, 0.75, 0.85)
			on.draw_colored_polygon(PackedVector2Array([middle + Vector2(-16, 14), middle + Vector2(-8, -6), middle + Vector2(17, -19), middle + Vector2(11, -2), middle + Vector2(18, 8), middle + Vector2(6, 9), middle + Vector2(2, 16)]), fin)
			for tip in [Vector2(13, -14), Vector2(12, 5), Vector2(3, 12)]:
				on.draw_line(middle + Vector2(-10, 9), middle + tip, fin.darkened(0.35), 2.0)
		"pearl":
			on.draw_circle(middle, 19.0, Color(0.9, 0.85, 1.0, 0.18 + 0.08 * sin(time * 3.0)))
			on.draw_circle(middle, 12.0, Color(0.93, 0.88, 0.97))
			on.draw_circle(middle + Vector2(3, 3), 8.0, Color(0.82, 0.74, 0.92))
			on.draw_circle(middle + Vector2(-4, -4), 3.5, Color.WHITE)
		"coral_armor":
			on.draw_colored_polygon(PackedVector2Array([middle + Vector2(-17, -13), middle + Vector2(-7, -17), middle + Vector2(0, -11), middle + Vector2(7, -17), middle + Vector2(17, -13), middle + Vector2(12, 0), middle + Vector2(12, 18), middle + Vector2(-12, 18), middle + Vector2(-12, 0)]), Color(0.9, 0.42, 0.48))
			for side in [-1.0, 1.0]:
				for spike in [Vector2(17, -13), Vector2(12, 2), Vector2(12, 13)]:
					on.draw_line(middle + spike * Vector2(side, 1), middle + (spike + Vector2(8, -5)) * Vector2(side, 1), Color(1.0, 0.72, 0.7), 4.0)
			Piece.draw_coral(on, middle + Vector2(0, 14), 0.6)
		"obsidian_armor":
			on.draw_colored_polygon(PackedVector2Array([middle + Vector2(-20, -12), middle + Vector2(-7, -18), middle + Vector2(0, -11), middle + Vector2(7, -18), middle + Vector2(20, -12), middle + Vector2(12, 0), middle + Vector2(8, 19), middle + Vector2(-8, 19), middle + Vector2(-12, 0)]), Color(0.18, 0.12, 0.27))
			on.draw_polyline(PackedVector2Array([middle + Vector2(-20, -12), middle + Vector2(-7, -18), middle + Vector2(0, -11), middle + Vector2(7, -18), middle + Vector2(20, -12)]), Color(0.68, 0.52, 0.95), 2.5)
			on.draw_polyline(PackedVector2Array([middle + Vector2(-7, -4), middle + Vector2(0, 3), middle + Vector2(-3, 9), middle + Vector2(4, 17)]), Color(1.0, 0.5 + 0.12 * sin(time * 3.0), 0.2), 2.5)
		"magma_heart":
			var beat := 1.0 + 0.07 * sin(time * 5.0)
			on.draw_circle(middle, 21.0 * beat, Color(1.0, 0.4, 0.1, 0.22))
			for side in [-1.0, 1.0]:
				on.draw_circle(middle + Vector2(side * 7.0, -5) * beat, 9.0 * beat, Color(0.34, 0.12, 0.14))
			on.draw_colored_polygon(PackedVector2Array([middle + Vector2(-15, -1) * beat, middle + Vector2(15, -1) * beat, middle + Vector2(0, 18) * beat]), Color(0.34, 0.12, 0.14))
			on.draw_polyline(PackedVector2Array([middle + Vector2(-10, -7), middle + Vector2(-2, -1), middle + Vector2(-4, 7), middle + Vector2(1, 14)]), Color(1.0, 0.62, 0.2), 3.0)
			on.draw_line(middle + Vector2(-2, -1), middle + Vector2(10, -6), Color(1.0, 0.62, 0.2), 3.0)
		"shell_armor":
			var shell := PackedVector2Array([middle + Vector2(0, 19)])
			for i in 9:
				shell.append(middle + Vector2(0, 14) + Vector2.from_angle(PI + PI * i / 8.0) * Vector2(21, 32))
			on.draw_colored_polygon(shell, Color(0.95, 0.66, 0.6))
			for i in range(1, 9):
				on.draw_line(middle + Vector2(0, 17), shell[i + 1 if i < 8 else 8], Color(0.68, 0.38, 0.42), 2.0)
			on.draw_circle(middle + Vector2(0, 15), 5.0, Color(1.0, 0.86, 0.76))
		"thick_wax":
			var wax := Color(0.86, 0.46, 0.36)
			on.draw_colored_polygon(PackedVector2Array([middle + Vector2(-20, -18), middle + Vector2(-8, -13), middle + Vector2(8, -13),
				middle + Vector2(20, -18), middle + Vector2(16, 12), middle + Vector2(0, 22), middle + Vector2(-16, 12)]), wax)
			for x in [-11.0, 0.0, 11.0]:
				on.draw_line(middle + Vector2(x, -12), middle + Vector2(x, 2 + absf(x) * 0.5), wax.lightened(0.3), 5.0)
				on.draw_circle(middle + Vector2(x, 3 + absf(x) * 0.5), 2.5, wax.lightened(0.3))
		"ember_pouch":
			on.draw_circle(middle + Vector2(0, 5), 17.0, Color(0.5, 0.32, 0.22))
			on.draw_circle(middle + Vector2(-4, 1), 10.0, Color(0.62, 0.42, 0.28))
			on.draw_colored_polygon(PackedVector2Array([middle + Vector2(-12, -19), middle + Vector2(12, -19), middle + Vector2(6, -9), middle + Vector2(-6, -9)]), Color(0.5, 0.32, 0.22))
			on.draw_line(middle + Vector2(-8, -9), middle + Vector2(8, -9), Color(1, 0.76, 0.4), 3.0)
			for spot in [Vector2(-6, 7), Vector2(5, 3), Vector2(3, 13)]:
				on.draw_circle(middle + spot, 3.4 + sin(time * 4.0 + spot.x) * 0.5, Color(1.0, 0.62, 0.22))
		"quick_wick":
			var rope := PackedVector2Array()
			for i in 15:
				rope.append(middle + Vector2(sin(i * 0.75) * 9.0, 20.0 - i * 2.2))
			on.draw_polyline(rope, Color(0.95, 0.88, 0.74), 5.0)
			var flame := middle + Vector2(sin(14 * 0.75) * 9.0, -12)
			on.draw_circle(flame, 6.0, Color(1.0, 0.55, 0.18))
			on.draw_colored_polygon(PackedVector2Array([flame + Vector2(-6, -1), flame + Vector2(sin(time * 7.0) * 2.0, -15), flame + Vector2(6, -1)]), Color(1.0, 0.55, 0.18))
			on.draw_circle(flame + Vector2(0, 1), 3.0, Color(1.0, 0.92, 0.6))
		"lucky_button":
			on.draw_circle(middle, 19.0, Color(0.55, 0.16, 0.24))
			on.draw_circle(middle, 16.5, Color(0.88, 0.3, 0.38))
			on.draw_arc(middle, 12.0, 0.0, TAU, 24, Color(0.66, 0.18, 0.28), 2.0)
			for hole in [Vector2(-4, -4), Vector2(4, -4), Vector2(-4, 4), Vector2(4, 4)]:
				on.draw_circle(middle + hole, 2.4, INK)
			on.draw_circle(middle + Vector2(-8, -10), 2.2, Color(1, 0.8, 0.82))
		"thimble":
			on.draw_colored_polygon(PackedVector2Array([middle + Vector2(-17, 14), middle + Vector2(-12, -12), middle + Vector2(-6, -18),
				middle + Vector2(6, -18), middle + Vector2(12, -12), middle + Vector2(17, 14)]), Color(0.68, 0.72, 0.82))
			on.draw_line(middle + Vector2(-19, 15), middle + Vector2(19, 15), Color(0.88, 0.9, 0.98), 5.0)
			for dent in [Vector2(-6, -10), Vector2(2, -10), Vector2(-8, -2), Vector2(0, -2), Vector2(8, -2), Vector2(-9, 6), Vector2(0, 6), Vector2(9, 6)]:
				on.draw_circle(middle + dent, 1.8, Color(0.42, 0.45, 0.56))
		"moth_ribbon":
			var silk := Color(0.7, 0.55, 0.95)
			var sway := sin(time * 3.0) * 2.0
			for side in [-1.0, 1.0]:
				on.draw_colored_polygon(PackedVector2Array([middle, middle + Vector2(side * 20, -13), middle + Vector2(side * 17, 7)]), silk)
				on.draw_line(middle, middle + Vector2(side * 9 + sway, 20), silk.darkened(0.2), 5.0)
			on.draw_circle(middle, 5.5, silk.lightened(0.4))
		"jelly_bell":
			var pink := Color(1.0, 0.55, 0.8)
			var bell := PackedVector2Array()
			for i in 13:
				bell.append(middle + Vector2(cos(PI + PI * i / 12.0) * 17.0, sin(PI + PI * i / 12.0) * 19.0 + 4.0))
			on.draw_colored_polygon(bell, pink)
			on.draw_line(middle + Vector2(-19, 5), middle + Vector2(19, 5), pink.lightened(0.45), 5.0)
			on.draw_circle(middle + Vector2(sin(time * 5.0) * 4.0, 13), 4.5, Color(1, 0.8, 0.4))
		"petal_shoes":
			for side in [-1.0, 1.0]:
				var heel := middle + Vector2(side * 10.0 - 6.0, 8.0 + side * 4.0)
				on.draw_circle(heel, 7.0, Color(0.95, 0.5, 0.62))
				on.draw_colored_polygon(PackedVector2Array([heel + Vector2(-6, 6), heel + Vector2(0, -8), heel + Vector2(17, 7)]), Color(0.95, 0.5, 0.62))
				on.draw_line(heel + Vector2(-6, 7), heel + Vector2(17, 7), Color(0.45, 0.75, 0.42), 3.0)
				on.draw_circle(heel + Vector2(1, -8), 3.0, Color(1, 0.86, 0.5))
		"gear_claws":
			var brass := Color(0.86, 0.64, 0.32)
			for i in 8:
				on.draw_line(middle + Vector2(0, 6), middle + Vector2(0, 6) + Vector2.from_angle(i * TAU / 8.0 + time * 0.5) * 15.0, brass, 6.0)
			on.draw_circle(middle + Vector2(0, 6), 11.0, brass)
			on.draw_circle(middle + Vector2(0, 6), 4.0, INK)
			for x in [-11.0, 0.0, 11.0]:
				var root := middle + Vector2(x * 0.7, -4)
				on.draw_colored_polygon(PackedVector2Array([root + Vector2(-4, 0), root + Vector2(x * 0.5 + 2.0, -17), root + Vector2(4, 0)]), Color(0.9, 0.93, 1.0))
		"tool_belt":
			var leather := Color(0.6, 0.38, 0.22)
			on.draw_arc(middle + Vector2(0, -22), 27.0, 0.45, PI - 0.45, 20, leather.darkened(0.35), 13.0)
			on.draw_arc(middle + Vector2(0, -22), 27.0, 0.45, PI - 0.45, 20, leather, 9.0)
			on.draw_rect(Rect2(middle + Vector2(-6, -2), Vector2(12, 13)), Color(1.0, 0.82, 0.45), false, 3.0)
			for x in [-17.0, 17.0]:
				on.draw_rect(Rect2(middle + Vector2(x - 6, 0), Vector2(12, 15)), leather.darkened(0.2))
				on.draw_line(middle + Vector2(x, 2), middle + Vector2(x, -13), Color(0.8, 0.84, 0.94), 3.0)
		"magma_slam":
			for i in 5:
				var x := (i - 2) * 9.0
				var tall := 20.0 - absf(i - 2) * 5.0 + sin(time * 8.0 + i) * 2.0
				on.draw_colored_polygon(PackedVector2Array([middle + Vector2(x - 6, 15), middle + Vector2(x * 1.3, 13 - tall), middle + Vector2(x + 6, 15)]), Color(1.0, 0.45, 0.12))
			on.draw_line(middle + Vector2(0, -20), middle + Vector2(0, 2), Color(1.0, 0.9, 0.5), 6.0)
			on.draw_colored_polygon(PackedVector2Array([middle + Vector2(-11, -2), middle + Vector2(11, -2), middle + Vector2(0, 13)]), Color(1.0, 0.9, 0.5))
			on.draw_line(middle + Vector2(-20, 16), middle + Vector2(20, 16), Color(0.4, 0.24, 0.26), 4.0)
		"heavy_boots":
			for foot in [Vector2(-10, -2), Vector2(8, 2)]:
				var at: Vector2 = middle + foot
				on.draw_line(at + Vector2(-2, -13), at + Vector2(-2, 5), Color(0.42, 0.36, 0.44), 11.0)
				on.draw_line(at + Vector2(-7, 9), at + Vector2(10, 9), Color(0.3, 0.26, 0.33), 9.0)
				on.draw_line(at + Vector2(-8, 14), at + Vector2(11, 14), Color(1.0, 0.55, 0.2), 3.0)
				on.draw_line(at + Vector2(-7, -8), at + Vector2(3, -8), Color(0.72, 0.68, 0.78), 3.0)
		"moss_cloak":
			on.draw_colored_polygon(PackedVector2Array([middle + Vector2(-8, -17), middle + Vector2(8, -17), middle + Vector2(18, 15), middle + Vector2(9, 11), middle + Vector2(0, 18), middle + Vector2(-9, 12), middle + Vector2(-18, 16)]), Color(0.3, 0.5, 0.32))
			for leaf in [Vector2(-6, -6), Vector2(5, -3), Vector2(-9, 5), Vector2(1, 7), Vector2(10, 7)]:
				on.draw_circle(middle + leaf, 3.6, Color(0.5, 0.72, 0.4))
			on.draw_line(middle + Vector2(-9, -16), middle + Vector2(9, -16), Color(0.95, 0.75, 0.85), 4.0)
		"echo_crystal":
			for ring in 2:
				var wide := fmod(time * 14.0 + ring * 11.0, 22.0)
				on.draw_arc(middle, wide, 0.0, TAU, 24, Color(0.75, 0.6, 1.0, 1.0 - wide / 22.0), 2.0)
			on.draw_colored_polygon(PackedVector2Array([middle + Vector2(0, -19), middle + Vector2(9, -5), middle + Vector2(5, 16), middle + Vector2(-5, 16), middle + Vector2(-9, -5)]), Color(0.66, 0.5, 0.98))
			on.draw_colored_polygon(PackedVector2Array([middle + Vector2(0, -19), middle + Vector2(2, -4), middle + Vector2(-2, 16), middle + Vector2(-5, 16), middle + Vector2(-9, -5)]), Color(0.86, 0.76, 1.0))
		"warm_coal":
			on.draw_colored_polygon(PackedVector2Array([middle + Vector2(-18, 6), middle + Vector2(-11, -12), middle + Vector2(5, -17),
				middle + Vector2(18, -4), middle + Vector2(13, 13), middle + Vector2(-8, 16)]), Color(0.24, 0.18, 0.22))
			var hot := Color(1.0, 0.5 + sin(time * 3.0) * 0.12, 0.18)
			on.draw_polyline(PackedVector2Array([middle + Vector2(-13, 3), middle + Vector2(-3, -3), middle + Vector2(1, 8), middle + Vector2(12, 1)]), hot, 3.5)
			on.draw_line(middle + Vector2(-3, -3), middle + Vector2(3, -13), hot, 3.0)
		"ember_ring":
			on.draw_arc(middle + Vector2(0, 5), 13.0, 0.0, TAU, 28, Color(0.75, 0.52, 0.22), 6.0)
			on.draw_arc(middle + Vector2(0, 5), 14.0, 0.0, TAU, 28, Color(1.0, 0.82, 0.45), 2.0)
			on.draw_circle(middle + Vector2(0, -11), 9.0 + sin(time * 4.0), Color(1.0, 0.45, 0.15, 0.4))
			on.draw_circle(middle + Vector2(0, -11), 6.0, Color(1.0, 0.62, 0.22))
			on.draw_circle(middle + Vector2(-1.5, -13), 2.2, Color(1, 0.95, 0.75))


static func draw_quill(on: CanvasItem, middle: Vector2, angle: float) -> void:
	var along := Vector2.from_angle(angle)
	var side := along.orthogonal()
	on.draw_colored_polygon(PackedVector2Array([middle + along * 6.0, middle - along * 6.0 + side * 6.0, middle - along * 20.0 + side * 2.0,
		middle - along * 17.0 - side * 3.0, middle - along * 5.0 - side * 6.0]), Color(0.93, 0.93, 1.0))
	on.draw_line(middle - along * 17.0, middle + along * 14.0, INK, 2.5)
	on.draw_line(middle - along * 6.0 + side * 5.0, middle - along * 11.0, Color(0.6, 0.62, 0.78), 1.2)


static func draw_bomb(on: CanvasItem, middle: Vector2, time: float) -> void:
	on.draw_circle(middle, 13.0, INK)
	on.draw_circle(middle, 11.0, Color(0.32, 0.17, 0.2))
	on.draw_polyline(PackedVector2Array([middle + Vector2(-8, 2), middle + Vector2(-2, -2), middle + Vector2(1, 5), middle + Vector2(8, 1)]), Color(1.0, 0.5, 0.15), 3.0)
	on.draw_line(middle + Vector2(3, -10), middle + Vector2(8, -17), Color(0.85, 0.75, 0.6), 2.5)
	on.draw_circle(middle + Vector2(8, -18), 4.0 + sin(time * 20.0), Color(1.0, 0.8, 0.35))
