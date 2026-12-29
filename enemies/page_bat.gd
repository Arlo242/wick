extends "res://enemies/drip.gd"
## A page torn from a book. It flutters around, then folds itself into a paper
## plane and darts straight at where Wick was. Step aside, then hit it.

const Paint := preload("res://enemies/paint.gd")

@export var sees_from := 430.0
@export var dart_speed := 560.0

var state := "flutter"
var state_left := 1.0
var home := Vector2.ZERO
var way := Vector2.RIGHT


func _ready() -> void:
	super()
	home = position


func _physics_process(delta: float) -> void:
	if dead:
		return
	state_left -= delta
	var player := get_tree().get_first_node_in_group("player")
	var wick: Vector2 = player.global_position + Vector2(0, -28) if player else home
	var sees: bool = player != null and not player.dead and global_position.distance_to(wick) < sees_from
	match state:
		"flutter":
			# Stays above Wick, a little to the side
			var goal := home
			if sees:
				goal = wick + Vector2(-170.0 if wick.x > global_position.x else 170.0, -130.0)
			var wish := global_position.direction_to(goal) * speed if global_position.distance_to(goal) > 14.0 else Vector2.ZERO
			wish.y += sin(time * 6.0) * 70.0
			velocity = velocity.move_toward(wish, 520.0 * delta)
			if absf(wick.x - global_position.x) > 4.0:
				facing = signf(wick.x - global_position.x)
			if state_left <= 0.0 and sees:
				state = "fold"
				state_left = 0.5
				Sfx.play("paper")
		"fold":
			velocity = velocity.move_toward(Vector2.ZERO, 1500.0 * delta)
			if state_left > 0.12:
				way = global_position.direction_to(wick)
			if state_left <= 0.0:
				state = "dart"
				state_left = 0.62
				Sfx.play("swing")
		"dart":
			velocity = way * dart_speed
			if state_left <= 0.0 or is_on_wall() or is_on_floor() or is_on_ceiling():
				state = "flutter"
				state_left = randf_range(1.1, 1.7)
				velocity = -way * 90.0
	move_and_slide()


func take_hit(damage: int, direction: Vector2) -> void:
	super(damage, direction)
	velocity = direction * 380.0
	if state != "flutter":
		state = "flutter"
		state_left = 1.2


func _draw() -> void:
	var paper := Color(0.9, 0.82, 0.66).lerp(Color.WHITE, flash)
	var ink := Color(0.17, 0.12, 0.2)
	var red := Color(1.0, 0.25, 0.2)
	if state == "dart" or state == "fold" and state_left < 0.2:
		# Folded up tight, like a paper dart
		draw_set_transform(Vector2.ZERO, way.angle(), Vector2(1, 1 if way.x >= 0.0 else -1))
		var top := PackedVector2Array([Vector2(34, 0), Vector2(-22, -17), Vector2(-25, -13), Vector2(-14, 0)])
		var low := PackedVector2Array([Vector2(34, 0), Vector2(-14, 0), Vector2(-20, 13)])
		draw_polygon(low, PackedColorArray([paper.darkened(0.3), paper.darkened(0.5), paper.darkened(0.6)]))
		draw_polygon(top, PackedColorArray([paper.lightened(0.2), paper.darkened(0.15), paper.darkened(0.25), paper.darkened(0.3)]))
		for i in 4:
			draw_line(Vector2(12 - i * 7, -3 - i * 1.6), Vector2(-16, -5 - i * 2.6), Color(ink, 0.45), 1.0, true)
		draw_line(Vector2(34, 0), Vector2(-14, 0), Color(1, 1, 1, 0.5), 1.2, true)
		Paint.eye(self, Vector2(12, -4), 2.8, Vector2(0.8, 0), red)
		draw_set_transform(Vector2.ZERO)
		return
	var shake := Vector2(randf_range(-2, 2), 0) if state == "fold" else Vector2.ZERO
	var flap := sin(time * 13.0) * 17.0 if state == "flutter" else -14.0
	draw_set_transform(shake)
	for side in [-1.0, 1.0]:
		# An old page, torn between long fingers like the wing of a bat
		var root := Vector2(side * 5, 1)
		var wrist := Vector2(side * 19, -9 - flap * 0.75)
		var tips := [Vector2(side * 37, -11 - flap), Vector2(side * 34, 4 - flap * 0.8), Vector2(side * 24, 14 - flap * 0.5), Vector2(side * 11, 17 - flap * 0.15)]
		var wing := PackedVector2Array([Vector2(side * 4, -4), wrist])
		for i in 4:
			wing.append(tips[i])
			if i < 3:
				wing.append(tips[i].lerp(tips[i + 1], 0.35).lerp(wrist, 0.16))
				wing.append(tips[i].lerp(tips[i + 1], 0.6).lerp(wrist, 0.1))
		wing.append(Vector2(side * 4, 13))
		var fade := 0.0 if side * facing > 0.0 else 0.16
		Paint.fill(self, wing, wrist.lerp(tips[2], 0.45), func(spot: Vector2) -> Color:
			return paper.lightened(0.12 - spot.y * 0.1).darkened(fade + 0.42 * pow(spot.length(), 4.0)))
		# Faded writing
		for i in 6:
			var from := root.lerp(tips[3], 0.12 + i * 0.13)
			var to := wrist.lerp(tips[1].lerp(tips[2], 0.5), 0.1 + i * 0.13)
			for part in 3:
				draw_line(from.lerp(to, 0.12 + part * 0.3), from.lerp(to, 0.32 + part * 0.3 - i % 2 * 0.06), Color(ink, 0.5), 1.1, true)
		draw_polyline(PackedVector2Array([Vector2(side * 4, -3), wrist, tips[0]]), Color(0.42, 0.28, 0.2), 2.4, true)
		for i in range(1, 4):
			draw_polyline(Paint.bend(wrist, wrist.lerp(tips[i], 0.5) + Vector2(side * 2, 0), tips[i], 5), Color(0.42, 0.28, 0.2, 0.85), 1.5, true)
		Paint.spike(self, wrist, wrist + Vector2(side * 2, -6), 1.3, ink)
	# A furry body the color of ink, with big ears
	for side in [-1.0, 1.0]:
		var ear := Vector2(side * 5, -4)
		draw_colored_polygon(PackedVector2Array([ear + Vector2(-side * 3, 1), ear + Vector2(side * 1, -12), ear + Vector2(side * 5, 2)]), ink)
		draw_colored_polygon(PackedVector2Array([ear + Vector2(-side * 1, 1), ear + Vector2(side * 1, -8), ear + Vector2(side * 3, 1.5)]), Color(0.52, 0.32, 0.38))
	Paint.fur(self, Vector2(0, 8), Vector2(8.5, 10), 3.6, ink.lightened(0.14), 26)
	Paint.ball(self, Vector2(0, 8), Vector2(8.6, 10), ink.lightened(0.1))
	Paint.fur(self, Vector2(0, 1), Vector2(8.6, 8), 3.0, ink.lightened(0.2), 24)
	Paint.ball(self, Vector2(0, 1), Vector2(8.8, 8), ink.lightened(0.16))
	for x in [-4.0, 4.0]:
		Paint.eye(self, Vector2(x, 0), 2.9, Vector2(facing * 0.6, 0.3), Color(1.0, 0.7, 0.2) if state == "flutter" else red, Color(1.0, 0.9, 0.7))
	Paint.ball(self, Vector2(0, 4.2), Vector2(2.0, 1.4), Color(0.5, 0.3, 0.34))
	for x in [-1.8, 1.8]:
		Paint.spike(self, Vector2(x, 6), Vector2(x, 10), 1.0, Color(0.97, 0.94, 0.84))
	draw_set_transform(Vector2.ZERO)
