extends "res://enemies/drip.gd"
## A page torn from a book. It flutters around, then folds itself into a paper
## plane and darts straight at where Wick was. Step aside, then hit it.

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
	var paper := Color(0.95, 0.9, 0.78).lerp(Color.WHITE, flash)
	var ink := Color(0.3, 0.25, 0.4)
	var red := Color(0.85, 0.25, 0.3)
	if state == "dart" or state == "fold" and state_left < 0.2:
		draw_set_transform(Vector2.ZERO, way.angle(), Vector2(1, 1 if way.x >= 0.0 else -1))
		draw_colored_polygon(PackedVector2Array([Vector2(32, 0), Vector2(-22, -17), Vector2(-14, 0)]), paper)
		draw_colored_polygon(PackedVector2Array([Vector2(32, 0), Vector2(-14, 0), Vector2(-20, 13)]), paper.darkened(0.25))
		draw_line(Vector2(32, 0), Vector2(-14, 0), ink, 1.5)
		draw_line(Vector2(6, -4), Vector2(14, -2), red, 3.0)
		draw_set_transform(Vector2.ZERO)
		return
	var shake := Vector2(randf_range(-2, 2), 0) if state == "fold" else Vector2.ZERO
	var flap := sin(time * 13.0) * 17.0 if state == "flutter" else -14.0
	for side in [-1.0, 1.0]:
		var wing := PackedVector2Array([shake, shake + Vector2(side * 33, -10 - flap), shake + Vector2(side * 30, 13 - flap * 0.7), shake + Vector2(side * 4, 17)])
		draw_colored_polygon(wing, paper if side > 0.0 else paper.darkened(0.13))
		for i in 3:
			var down := 1.0 + i * 5.0
			draw_line(shake + Vector2(side * 7, down), shake + Vector2(side * 26, down - 6.0 - flap * 0.7), Color(ink, 0.55), 1.4)
		draw_polyline(wing, ink, 1.5)
	# A blot of ink for a face
	draw_circle(shake + Vector2(0, 5), 11.0, ink)
	for x in [-4.0, 4.0]:
		draw_circle(shake + Vector2(x + facing * 1.5, 3), 3.0, Color(1.0, 0.85, 0.4) if state == "flutter" else red)
