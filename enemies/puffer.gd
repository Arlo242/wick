extends "res://enemies/drip.gd"
## A small round fish. When Wick comes close it puffs up into a ball of
## spikes, and hits just bounce off. Then it shoots its spikes and is small
## again. That is when to hit it.

const Paint := preload("res://enemies/paint.gd")
const Spike := preload("res://enemies/spike.gd")

@export var sees_from := 260.0

var state := "swim"
var state_left := 0.0
var puffed := 0.0      # 0 = small, 1 = a big spiky ball
var home := Vector2.ZERO
var water := Rect2()


func _ready() -> void:
	super()
	home = position
	water = _my_water()


func _physics_process(delta: float) -> void:
	if dead:
		return
	state_left -= delta
	knocked_left = maxf(knocked_left - delta, 0.0)
	var player := get_tree().get_first_node_in_group("player")
	var wick: Vector2 = player.global_position + Vector2(0, -28) if player else Vector2(99999, 0)
	var close: bool = player != null and not player.dead and global_position.distance_to(wick) < sees_from
	var wish := Vector2.ZERO
	match state:
		"swim":
			if absf(position.x - home.x) > 170.0:
				facing = signf(home.x - position.x)
			if is_on_wall():
				facing = signf(get_wall_normal().x)
			wish = Vector2(facing * speed, (home.y - position.y) * 0.8 + sin(time * 2.0) * 24.0)
			if close and state_left <= 0.0:
				_change("puff", 1.3)
				Sfx.play("flutter")
		"puff":
			wish = global_position.direction_to(wick) * 40.0
			if state_left <= 0.0:
				_shoot()
				_change("tired", 1.9)
		"tired":
			wish = Vector2(0, sin(time * 5.0) * 18.0)
			if state_left <= 0.0:
				_change("swim", 0.6)
	if knocked_left <= 0.0:
		velocity = velocity.move_toward(wish, 700.0 * delta)
	move_and_slide()
	position = position.clamp(water.position, water.end)


func _change(new_state: String, seconds: float) -> void:
	state = new_state
	state_left = seconds


func _shoot() -> void:
	Sfx.play("zap")
	for i in 8:
		var spike := Node2D.new()
		spike.set_script(Spike)
		spike.position = position + Vector2.from_angle(i * TAU / 8.0) * 26.0
		spike.velocity = Vector2.from_angle(i * TAU / 8.0) * 330.0
		get_parent().add_child(spike)


func take_hit(damage: int, direction: Vector2) -> void:
	if state == "puff" and damage < 3:
		Sfx.play("clink")
		velocity = direction * 200.0
		knocked_left = 0.15
		return
	super(damage, direction)
	velocity = direction * 300.0


## The water it lives in, so it never swims out.
func _my_water() -> Rect2:
	for thing in get_parent().get_children():
		if "leap_height" in thing and Rect2(thing.position, thing.size).has_point(position):
			return Rect2(thing.position, thing.size).grow(-34.0)
	return Rect2(Vector2(-9999, -9999), Vector2(99999, 99999))


func _process(delta: float) -> void:
	super(delta)
	puffed = move_toward(puffed, 1.0 if state == "puff" else 0.0, delta * 6.0)


func _draw() -> void:
	var big := 19.0 + puffed * 17.0 + sin(time * 5.0) * 1.0
	var skin := Color(0.72, 0.52, 0.24).lerp(Color.WHITE, flash)
	var belly := Color(0.97, 0.93, 0.82).lerp(Color.WHITE, flash)
	var dark := Color(0.28, 0.17, 0.12)
	var fin := Color(0.95, 0.68, 0.3)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2(facing, 1.0))
	if puffed > 0.1:
		# Spines all around, behind the body
		for i in 26:
			var way := Vector2.from_angle(i * TAU / 26.0 + sin(time * 24.0) * 0.02)
			Paint.spike(self, way * (big - 3.0), way * (big + (15.0 if i % 2 else 11.0) * puffed), 2.8, Color(0.93, 0.78, 0.52))
	# See-through fins with thin rays
	var wag := sin(time * 11.0) * 6.0
	var tail := Vector2(-big + 3, 0)
	_fin(tail, [Vector2(-big - 7, -7 + wag * 0.5), Vector2(-big - 18, -12 + wag), Vector2(-big - 20, -4 + wag), Vector2(-big - 19, 4 + wag), Vector2(-big - 18, 12 + wag), Vector2(-big - 7, 7 + wag * 0.5)], fin)
	_fin(Vector2(-big * 0.55, -big * 0.72), [Vector2(-big * 0.35, -big * 0.9), Vector2(-big * 0.55, -big - 9 + wag * 0.3), Vector2(-big * 0.85, -big - 7 + wag * 0.4), Vector2(-big * 0.95, -big * 0.55)], fin)
	_fin(Vector2(-big * 0.55, big * 0.72), [Vector2(-big * 0.35, big * 0.9), Vector2(-big * 0.6, big + 8 - wag * 0.3), Vector2(-big * 0.9, big + 4 - wag * 0.3), Vector2(-big * 0.95, big * 0.55)], fin)
	# Brown on top and white below, as on a real pufferfish
	var body := PackedVector2Array()
	for i in 30:
		body.append(Vector2.from_angle(TAU * i / 30.0) * Vector2(big * (1.06 - puffed * 0.06), big))
	Paint.fill(self, body, Vector2.ZERO, func(spot: Vector2) -> Color:
		return Paint.shade(skin.lerp(belly, smoothstep(0.0, 0.42, spot.y)), spot), [0.18, 0.35, 0.5, 0.66, 0.82, 0.94, 1.0])
	for i in 20:
		var out := sqrt((i + 0.5) / 20.0) * 0.86
		var spot := Vector2.from_angle(i * 2.39996) * out
		if spot.y < 0.1 and spot.distance_to(Vector2(0.45, -0.22)) > 0.34:
			Paint.ball(self, spot * big, Vector2(1.5, 1.5) + Vector2(big, big) * 0.06 * (1.2 - out), Color(dark, 0.85), 0.0)
	if puffed > 0.1:
		for i in 24:
			var spot := Vector2.from_angle(i * 2.39996 + 0.8) * sqrt((i + 1.0) / 25.0) * 0.8
			if spot.distance_to(Vector2(0.55, -0.1)) > 0.4:
				Paint.spike(self, spot * big, spot * big + spot * 13.0 * puffed + Vector2(0, -2), 2.0, Color(0.96, 0.86, 0.64))
	# A gill, a bulging eye, and a small beak
	draw_polyline(Paint.bend(Vector2(big * 0.08, -big * 0.3), Vector2(-big * 0.1, 0), Vector2(big * 0.08, big * 0.3), 6), Color(dark, 0.7), 1.8, true)
	Paint.ball(self, Vector2(big * 0.47, -big * 0.24), Vector2(9, 8.6), skin.darkened(0.1))
	Paint.eye(self, Vector2(big * 0.5, -big * 0.24), 6.4, Vector2(0.5, 0), Color(0.2, 0.62, 0.6), Color(1.0, 0.95, 0.76))
	if state == "puff":
		Paint.tube(self, Paint.bend(Vector2(big * 0.5 - 8, -big * 0.24 - 9), Vector2(big * 0.5, -big * 0.24 - 9), Vector2(big * 0.5 + 8, -big * 0.24 - 3), 5), [1.0, 2.4, 3.0, 3.0, 2.4, 1.0], skin.darkened(0.25))
	var mouth := Vector2(big * 0.95, big * 0.18)
	Paint.ball(self, mouth, Vector2(5.2, 5.4 + puffed * 1.5), Color(0.86, 0.6, 0.48))
	draw_circle(mouth + Vector2(1.2, 0), 3.0 + puffed, Color(0.16, 0.05, 0.07))
	for side in [-1.0, 1.0]:
		draw_rect(Rect2(mouth.x - 0.8, mouth.y + (-3.4 if side < 0.0 else 0.8), 3.6, 2.6), Color(0.97, 0.94, 0.84))
	_fin(Vector2(big * 0.02, big * 0.2), [Vector2(-4, big * 0.05), Vector2(-14, big * 0.12 + wag * 0.6), Vector2(-16, big * 0.36 + wag * 0.7), Vector2(-10, big * 0.52 + wag * 0.5), Vector2(-1, big * 0.42)], fin)
	draw_circle(Vector2(-big * 0.3, -big * 0.6), 2.0 + puffed, Color(1, 1, 1, 0.55))
	draw_set_transform(Vector2.ZERO)


## A thin fin you can almost see through, spread out from one spot.
func _fin(root: Vector2, tips: Array, color: Color) -> void:
	var shape := PackedVector2Array([root])
	shape.append_array(PackedVector2Array(tips))
	var colors := PackedColorArray([color.darkened(0.35)])
	for tip in tips:
		colors.append(Color(color.lightened(0.2), 0.6))
	draw_polygon(shape, colors)
	for i in tips.size() - 1:
		for k in 2:
			draw_line(root, tips[i].lerp(tips[i + 1], k * 0.5), Color(color.darkened(0.5), 0.55), 1.0, true)
