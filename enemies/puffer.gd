extends "res://enemies/drip.gd"
## A small round fish. When Wick comes close it puffs up into a ball of
## spikes, and hits just bounce off. Then it shoots its spikes and is small
## again. That is when to hit it.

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
	var skin := Color(1.0, 0.76, 0.32).lerp(Color.WHITE, flash)
	var belly := Color(1.0, 0.94, 0.78)
	var ink := Color(0.24, 0.14, 0.2)
	if puffed > 0.1:
		for i in 14:
			var a := i * TAU / 14.0 + sin(time * 24.0) * 0.03
			var out := Vector2.from_angle(a)
			var side := out.orthogonal() * 4.0
			draw_colored_polygon(PackedVector2Array([out * (big - 3.0) + side, out * (big + 15.0 * puffed), out * (big - 3.0) - side]), Color(0.95, 0.5, 0.25))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2(facing, 1.0))
	var wag := sin(time * 11.0) * 6.0
	draw_colored_polygon(PackedVector2Array([Vector2(-big + 4, 0), Vector2(-big - 16, -10 + wag), Vector2(-big - 10, wag * 0.5), Vector2(-big - 16, 10 + wag)]), Color(0.92, 0.52, 0.28))
	draw_circle(Vector2.ZERO, big + 2.0, ink)
	draw_circle(Vector2.ZERO, big, skin)
	draw_arc(Vector2(0, 0), big * 0.68, 0.35, PI - 0.35, 16, belly, big * 0.5)
	for spot in [Vector2(-0.5, -0.45), Vector2(-0.1, -0.68), Vector2(-0.7, -0.05)]:
		draw_circle(spot * big, big * 0.12, Color(0.85, 0.5, 0.25))
	draw_circle(Vector2(big * 0.45, -big * 0.22), 6.5, Color.WHITE)
	draw_circle(Vector2(big * 0.45 + 2.0, -big * 0.22), 3.2, ink)
	if state == "puff":
		draw_line(Vector2(big * 0.2, -big * 0.55), Vector2(big * 0.72, -big * 0.38), ink, 3.0)
	draw_circle(Vector2(big * 0.86, big * 0.2), 3.6 + puffed * 2.0, ink)
	draw_colored_polygon(PackedVector2Array([Vector2(-3, 3), Vector2(-14, 9 + wag * 0.6), Vector2(-3, 12)]), Color(0.92, 0.52, 0.28))
	draw_set_transform(Vector2.ZERO)
