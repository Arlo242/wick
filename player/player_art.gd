extends Node2D
## Draws Wick with simple shapes. To use your own picture later, add a
## Sprite2D to the Player scene and delete this node's script.

const GearArt := preload("res://player/gear_art.gd")
const WAX := Color(0.96, 0.89, 0.74)
const WAX_SHADE := Color(0.78, 0.66, 0.52)
const INK := Color(0.13, 0.09, 0.12)

var time := 0.0
var lean := 0.0
var steps := 0.0
var trail: Array[Vector2] = []  # where Wick has just been, for the dash streak

@onready var player: CharacterBody2D = get_parent()
var in_rock := false   # swimming in the obsidian ball, not the air bubble
var roll := 0.0        # how far the ball has turned


func _process(delta: float) -> void:
	time += delta
	steps += absf(player.velocity.x) * delta * 0.05
	lean = lerpf(lean, player.velocity.x / 330.0, 1.0 - exp(-10.0 * delta))
	scale = Vector2(player.facing, 1.0)
	# Blink while Wick can't be hurt.
	visible = player.safe_left <= 0.0 or player.frozen or fmod(time, 0.16) < 0.1
	$"../Glow".energy = 0.0 if player.dead else 1.15 + sin(time * 9.0) * 0.05
	if player.dash_left > 0.0:
		trail.append(player.global_position)
	elif not trail.is_empty():
		trail.pop_front()
	queue_redraw()


func _draw() -> void:
	for i in trail.size():
		var spot := (trail[i] - player.global_position) * Vector2(player.facing, 1.0) + Vector2(0, -28)
		var fade := (i + 1.0) / trail.size()
		draw_circle(spot, 6.0 + 14.0 * fade, Color(1.0, 0.55, 0.18, 0.28 * fade))

	if player.slamming:
		# A falling ball of fire
		for i in 5:
			var x := (i - 2) * 11.0
			draw_colored_polygon(PackedVector2Array([Vector2(x - 9, -18), Vector2(x * 0.5 + sin(time * 30.0 + i) * 4.0, -104 + absf(i - 2) * 16.0), Vector2(x + 9, -18)]), Color(1.0, 0.42, 0.1, 0.75))
		draw_circle(Vector2(0, -22), 31.0, Color(1.0, 0.5, 0.14, 0.7))
		draw_circle(Vector2(0, -16), 21.0, Color(1.0, 0.85, 0.4, 0.8))
	var on_floor: bool = player.was_on_floor
	var moving := on_floor and absf(player.velocity.x) > 40.0
	var bob := absf(sin(steps)) * 3.0 if moving else sin(time * 2.5) * 1.0
	var stretch := clampf(-player.velocity.y / 900.0, -0.5, 1.0) * 5.0 if not on_floor else 0.0
	var top := -46.0 - bob - stretch

	# Feet
	for side in [-1.0, 1.0]:
		var swing := sin(steps + side * PI / 2.0) * 7.0 if moving else 0.0
		var lift := maxf(cos(steps + side * PI / 2.0), 0.0) * 4.0 if moving else 0.0
		draw_circle(Vector2(side * 7.0 + swing, -4.0 - lift), 5.0, INK)

	# A dark outline, then the body with melted wax at the base and down one side
	draw_polyline(PackedVector2Array([Vector2(-17, -6), Vector2(-14, -16), Vector2(-12, top + 4), Vector2(-9, top), Vector2(9, top),
		Vector2(12, top + 4), Vector2(14, -16), Vector2(17, -6), Vector2(-17, -6)]), INK, 4.0)
	draw_colored_polygon(PackedVector2Array([
		Vector2(-12, top + 4), Vector2(-9, top), Vector2(9, top), Vector2(12, top + 4),
		Vector2(14, -16), Vector2(17, -7), Vector2(-17, -7), Vector2(-14, -16)]), WAX)
	draw_colored_polygon(PackedVector2Array([
		Vector2(-12, top + 4), Vector2(-9, top), Vector2(-4, top), Vector2(-7, top + 16),
		Vector2(-8, -7), Vector2(-17, -7), Vector2(-14, -16)]), WAX_SHADE)
	# Runs of wax, each with a shadow and a shine
	for run in [[-9.0, 21.0, 2.6], [-3.0, 9.0, 2.4], [5.0, 7.0, 2.2], [11.0, 15.0, 2.8]]:
		var end := Vector2(run[0], top + run[1])
		draw_line(Vector2(run[0] + 1, top + 2), end + Vector2(1, 1), WAX_SHADE.darkened(0.12), run[2] * 2.0)
		draw_line(Vector2(run[0], top + 1), end, WAX.lightened(0.25), run[2] * 1.7)
		draw_circle(end, run[2], WAX.lightened(0.25))
	# Wax glows from inside near the flame
	for i in 4:
		draw_rect(Rect2(-9 + i, top + 1 + i * 2.5, 18 - i * 2, 3), Color(1.0, 0.66, 0.25, 0.4 - i * 0.09))
	# Folds and puddled wax at the bottom
	draw_polyline(PackedVector2Array([Vector2(-13, -15), Vector2(-4, -12), Vector2(5, -14), Vector2(14, -12)]), WAX_SHADE, 1.5)
	for x in [-14.0, -6.0, 3.0, 12.0]:
		draw_circle(Vector2(x, -8), 3.4, WAX.lightened(0.15))
	draw_line(Vector2(12, top + 20), Vector2(13, -18), Color(1.0, 0.97, 0.88), 1.5)

	if player.worn.has("book_armor"):
		# A little book worn like a coat
		var cover := Color(0.27, 0.42, 0.62)
		draw_rect(Rect2(-14, top + 27, 28, 13), INK)
		draw_rect(Rect2(-13, top + 28, 26, 11), cover)
		draw_rect(Rect2(-13, top + 28, 4, 11), cover.darkened(0.3))
		draw_circle(Vector2(3, top + 33), 2.5, Color(1.0, 0.82, 0.45))
	if player.worn.has("coral_armor"):
		draw_rect(Rect2(-13, top + 27, 26, 12), Color(0.9, 0.42, 0.48))
		for i in 3:
			draw_circle(Vector2(-8 + i * 8, top + 33), 2.0, Color(1.0, 0.75, 0.72))
		for side in [-1.0, 1.0]:
			for low in [28.0, 36.0]:
				draw_line(Vector2(side * 12, top + low), Vector2(side * 20, top + low - 5), Color(1.0, 0.68, 0.68), 3.5)
	if player.worn.has("obsidian_armor"):
		draw_colored_polygon(PackedVector2Array([Vector2(-18, top + 25), Vector2(18, top + 25), Vector2(13, top + 40), Vector2(-13, top + 40)]), Color(0.2, 0.13, 0.3))
		draw_line(Vector2(-18, top + 25), Vector2(18, top + 25), Color(0.68, 0.52, 0.95), 2.5)
		draw_polyline(PackedVector2Array([Vector2(-5, top + 28), Vector2(0, top + 32), Vector2(-2, top + 38)]), Color(1.0, 0.55, 0.2), 2.0)
	if player.worn.has("moss_cloak"):
		draw_colored_polygon(PackedVector2Array([Vector2(-12, top + 24), Vector2(12, top + 24), Vector2(17, top + 41), Vector2(6, top + 37), Vector2(-5, top + 42), Vector2(-17, top + 38)]), Color(0.3, 0.5, 0.32))
		for leaf in [Vector2(-7, 29), Vector2(3, 31), Vector2(10, 35), Vector2(-11, 36)]:
			draw_circle(leaf + Vector2(0, top), 3.0, Color(0.5, 0.72, 0.4))
	if player.worn.has("ash_cloak"):
		draw_colored_polygon(PackedVector2Array([Vector2(-12, top + 24), Vector2(12, top + 24), Vector2(17, top + 41), Vector2(6, top + 37), Vector2(-5, top + 42), Vector2(-17, top + 38)]), Color(0.42, 0.4, 0.46))
		draw_line(Vector2(-12, top + 24), Vector2(12, top + 24), Color(1.0, 0.6, 0.25), 3.0)
	if player.worn.has("shell_armor"):
		for i in 5:
			draw_circle(Vector2(-11.0 + i * 5.5, top + 32.0 + absf(i - 2.0) * -1.5), 5.0, Color(0.95, 0.66, 0.6) if i % 2 == 0 else Color(0.8, 0.48, 0.5))
	if player.worn.has("thick_wax"):
		# A thick collar of extra wax
		draw_line(Vector2(-13, top + 27), Vector2(13, top + 27), Color(0.86, 0.46, 0.36), 8.0)
		for x in [-11.0, -3.0, 6.0]:
			draw_line(Vector2(x, top + 28), Vector2(x, top + 36 + fmod(absf(x), 4.0)), Color(0.86, 0.46, 0.36), 6.0)

	# Eyes
	var blink := fmod(time, 3.4) > 3.28
	for x in [1.5, 9.0]:
		if blink:
			draw_line(Vector2(x - 2, top + 18), Vector2(x + 2, top + 18), INK, 2.0)
		else:
			draw_circle(Vector2(x, top + 16), 2.6, INK)
			draw_circle(Vector2(x, top + 20), 2.6, INK)
			draw_circle(Vector2(x + 0.8, top + 15.4), 1.0, Color.WHITE)
	for x in [-2.5, 12.0]:
		draw_circle(Vector2(x, top + 23), 2.0, Color(0.95, 0.5, 0.36, 0.55))

	# Flame. Wick's flame trails behind when running.
	draw_line(Vector2(0, top), Vector2(0, top - 6), INK, 2.0)
	if not player.dead:
		var back := -absf(lean) * 13.0 + sin(time * 11.0) * 1.5
		var tall := 25.0 + sin(time * 17.0) * 2.0
		_flame(top - 3, 9.5, tall, back, Color(1.0, 0.45, 0.12))
		_flame(top - 3, 6.5, tall * 0.68, back * 0.6, Color(1.0, 0.76, 0.25))
		_flame(top - 3, 3.5, tall * 0.4, back * 0.3, Color(1.0, 0.97, 0.8))
		draw_circle(Vector2(0, top - 3), 3.0, Color(0.35, 0.6, 1.0, 0.55))
		# Sparks float up
		for i in 4:
			var rise := fmod(time * 0.9 + i * 0.27, 1.0)
			draw_circle(Vector2(sin(time * 4.0 + i * 2.2) * 6.0 + back * rise * 2.0, top - 18.0 - rise * 30.0), 1.8 * (1.0 - rise), Color(1.0, 0.75, 0.3, 1.0 - rise))

	if player.swimming():
		in_rock = player.waters[0].lava or player.can_swim < 1
	if player.wax < 0.995:
		_draw_wax_bar(Vector2(0, -102))
	if player.bubble > 0.02 and in_rock:
		_draw_obsidian_ball(Vector2(0, -34), 43.0 * player.bubble)
	elif player.bubble > 0.02:
		var middle := Vector2(0, -34)
		var big: float = 41.0 * player.bubble + sin(time * 4.0) * 1.2
		draw_circle(middle, big, Color(0.6, 0.9, 1.0, 0.13))
		draw_arc(middle, big, 0.0, TAU, 40, Color(0.8, 0.97, 1.0, 0.75), 2.2)
		draw_arc(middle, big - 6.0, 3.6, 4.6, 10, Color(1, 1, 1, 0.8), 3.0)
		for i in 3:
			var rise := fmod(time * 0.7 + i * 0.33, 1.0)
			draw_arc(middle + Vector2(-26.0 + i * 25.0 + sin(time * 3.0 + i) * 4.0, -big * 0.7 - rise * 46.0), 3.0 + i, 0.0, TAU, 9, Color(0.8, 0.97, 1.0, 0.7 * (1.0 - rise)), 1.4)
	if player.gliding:
		var flap := sin(time * 5.0) * 4.0
		for side in [-1.0, 1.0]:
			var root := Vector2(side * 8.0, top + 20.0)
			var wing := PackedVector2Array([root, root + Vector2(side * 44, -20 + flap), root + Vector2(side * 38, 2 + flap), root + Vector2(side * 22, 14)])
			draw_colored_polygon(wing, Color(0.97, 0.93, 0.83))
			draw_line(root, root + Vector2(side * 38, 2 + flap), Color(0.65, 0.58, 0.55), 2.0)
			for i in 3:
				draw_line(root + Vector2(side * (12 + i * 9), -2.0 - i * 4), root + Vector2(side * (15 + i * 9), 6.0 - i * 2.0 + flap * 0.5), Color(0.5, 0.46, 0.56, 0.7), 1.2)
	if player.breathing:
		_draw_breath(top)
	_draw_weapon(top)
	if player.heal_time > 0.0:
		_draw_healing(top)


func _flame(y: float, wide: float, tall: float, back: float, color: Color) -> void:
	var points := PackedVector2Array()
	for i in 17:
		var a := PI * i / 16.0
		var up := sin(a)
		points.append(Vector2(cos(a) * wide, y + up * wide * 0.7))
	for i in range(1, 8):
		var t := i / 8.0
		points.append(Vector2(-wide * (1.0 - t * t) + back * t, y - tall * t))
	points.append(Vector2(back, y - tall))
	for i in range(7, 0, -1):
		var t := i / 8.0
		points.append(Vector2(wide * (1.0 - t * t) + back * t, y - tall * t))
	draw_colored_polygon(points, color)


## Embers spiral in and a ring fills up while the heal button is held.
func _draw_healing(top: float) -> void:
	var done: float = player.heal_time / player.heal_seconds
	var center := Vector2(0, top + 18)
	draw_arc(center, 46.0, -PI / 2.0, -PI / 2.0 + TAU, 40, Color(1.0, 0.6, 0.2, 0.2), 4.0)
	draw_arc(center, 46.0, -PI / 2.0, -PI / 2.0 + TAU * done, 40, Color(1.0, 0.75, 0.3), 4.0)
	for i in 6:
		var pull := fmod(time * 1.6 + i / 6.0, 1.0)
		var spot := center + Vector2.from_angle(i * TAU / 6.0 + time * 3.0) * lerpf(44.0, 6.0, pull)
		draw_circle(spot, 3.0, Color(1.0, 0.8, 0.4, pull))


## Puffs of fire that grow and fade as they fly.
func _draw_breath(top: float) -> void:
	var kind := "fox" if player.worn.has("fox_fire") else "blue" if player.worn.has("blue_fire") else "plain"
	var colors: Array = preload("res://player/flare.gd").COLORS[kind]
	for i in 22:
		var t := fmod(time * 2.6 + i / 22.0, 1.0)
		var spot := Vector2(14.0 + t * (player.breath_reach - 22.0), top + 22.0 + sin(i * 2.4 + time * 9.0) * 26.0 * t)
		draw_circle(spot, 5.0 + 15.0 * sin(t * PI * 0.8), Color(colors[0].lerp(colors[1], 1.0 - t), 0.6 * (1.0 - t * 0.75)))
	for i in 8:
		var t := fmod(time * 3.2 + i / 8.0, 1.0)
		draw_circle(Vector2(14.0 + t * player.breath_reach * 0.55, top + 22.0 + sin(i * 3.1) * 9.0 * t), 3.5 + 6.0 * t, Color(1.0, 0.95, 0.75, 0.8 * (1.0 - t)))


## The weapon in Wick's hand, and the slash behind it.
func _draw_weapon(top: float) -> void:
	var hand := Vector2(13, top + 28)
	var angle := -0.95
	if player.attack_left > 0.0:
		var t: float = 1.0 - player.attack_left / player.attack_seconds
		var far: float = player.attack_reach
		var aim := 0.0
		if player.attack_direction == Vector2.UP:
			aim = -PI / 2.0
		elif player.attack_direction == Vector2.DOWN:
			aim = PI / 2.0
		angle = aim if player.throws() else aim + lerpf(-1.3, 1.3, t)
		var center := Vector2(0, -28)
		var outer := PackedVector2Array()
		var inner := PackedVector2Array()
		for i in 15:
			var k := i / 14.0
			var a := lerpf(aim - 1.35, angle + 0.1, k)
			outer.append(center + Vector2.from_angle(a) * (94.0 + far))
			inner.append(center + Vector2.from_angle(a) * lerpf(92.0 + far, 58.0 + far, k))
		inner.reverse()
		if player.throws():
			outer.clear()
		var fade := 1.0 - t * 0.6
		var slash: Color = {"blue_match": Color(0.35, 0.68, 1.0), "storm_staff": Color(0.85, 0.7, 1.0), "ice_staff": Color(0.6, 0.9, 1.0), "wind_staff": Color(0.6, 1.0, 0.8), "fire_staff": Color(1.0, 0.4, 0.12), "trident": Color(1.0, 0.6, 0.62), "hammer": Color(1.0, 0.45, 0.35), "spear": Color(0.95, 0.86, 0.6), "needle": Color(0.8, 0.88, 1.0)}.get(player.weapon(), Color(1.0, 0.62, 0.2))
		if not outer.is_empty():
			draw_colored_polygon(outer + inner, Color(slash, fade * 0.85))
			draw_polyline(outer, Color(1.0, 0.95, 0.75, fade), 3.0)
		hand = center + Vector2.from_angle(angle) * 26.0
	if player.weapon() != "hairpin" or not is_instance_valid(player.thrown):
		GearArt.draw_weapon(self, player.weapon(), hand, angle, time)
	draw_circle(hand, 4.0, WAX)


## With Obsidian Armor, Wick rides through lava inside a ball of black glass.
func _draw_obsidian_ball(middle: Vector2, big: float) -> void:
	roll += player.velocity.x * get_process_delta_time() / 60.0
	var rim := PackedVector2Array()
	var inner := PackedVector2Array()
	for i in 10:
		rim.append(middle + Vector2.from_angle(roll + TAU * i / 10.0) * big * (1.0 if i % 2 else 0.95))
		inner.append(middle + Vector2.from_angle(roll + TAU * (i + 0.5) / 10.0) * big * 0.6)
	draw_circle(middle, big + 5.0, Color(1.0, 0.5, 0.15, 0.22))
	# Dark glass all over, so Wick just shows through. Facets around the rim.
	draw_colored_polygon(inner, Color(0.1, 0.06, 0.16, 0.42))
	for i in 10:
		var next := (i + 1) % 10
		# Each facet is lighter the more it faces the top left
		var out := (inner[i] - middle).normalized()
		var shine := maxf(out.dot(Vector2(-0.6, -0.8)), 0.0)
		var color := Color(0.09, 0.06, 0.14, 0.93).lerp(Color(0.52, 0.42, 0.72, 0.93), shine * 0.75)
		draw_colored_polygon(PackedVector2Array([rim[i], rim[next], inner[i]]), color)
		draw_colored_polygon(PackedVector2Array([inner[i], rim[next], inner[next]]), color.darkened(0.25))
		draw_line(rim[next], inner[i], Color(0.62, 0.52, 0.82, 0.55), 1.2)
	draw_polyline(inner + PackedVector2Array([inner[0]]), Color(0.7, 0.6, 0.9, 0.6), 1.4)
	draw_polyline(rim + PackedVector2Array([rim[0]]), Color(1.0, 0.55, 0.2, 0.9), 2.4)
	draw_line(middle + Vector2(-0.5, -0.62) * big, middle + Vector2(-0.16, -0.8) * big, Color(1, 1, 1, 0.85), 3.0)
	draw_circle(middle + Vector2(-0.62, -0.44) * big, 2.2, Color(1, 1, 1, 0.8))


## How much wax is left before the lava starts to hurt. The bar melts too.
func _draw_wax_bar(middle: Vector2) -> void:
	var low: bool = player.wax < 0.3
	var shake := Vector2(sin(time * 50.0) * 1.5, 0) if low else Vector2.ZERO
	var box := Rect2(middle + shake + Vector2(-40, -7), Vector2(80, 13))
	var full: float = box.size.x * player.wax
	var color := Color(0.98, 0.93, 0.82).lerp(Color(1.0, 0.35, 0.15), 1.0 - minf(player.wax * 1.6, 1.0))
	draw_rect(box.grow(3.0), Color(0.12, 0.07, 0.1, 0.9))
	draw_rect(Rect2(box.position, Vector2(full, box.size.y)), color)
	draw_rect(Rect2(box.position, Vector2(full, 3.5)), color.lightened(0.5))
	for i in 5:
		var x := 8.0 + i * 16.0
		if x < full - 3.0:
			var drip := 5.0 + fmod(time * 7.0 + i * 5.3, 9.0)
			draw_line(box.position + Vector2(x, 12), box.position + Vector2(x, 12 + drip), color, 5.0)
			draw_circle(box.position + Vector2(x, 12 + drip), 3.0, color)
	# A little flame marks where the wax ends
	var tip := box.position + Vector2(full, 6)
	draw_circle(tip, 6.0, Color(1.0, 0.45, 0.15))
	draw_colored_polygon(PackedVector2Array([tip + Vector2(-5.5, -2), tip + Vector2(5.5, -2), tip + Vector2(sin(time * 11.0) * 2.0, -15)]), Color(1.0, 0.45, 0.15))
	draw_circle(tip, 3.0, Color(1.0, 0.92, 0.6))
