extends CharacterBody2D
## A crab with a big crystal claw that it holds up like a shield. Hits from
## the front bounce off. Jump over it and hit it from behind, or swing down
## on its back. A Flare is strong enough to go straight through the claw.

@export var health := 3
@export var embers_when_open := 1
## Wax beads dropped when beaten. The smith takes these as money.
@export var beads := 5
@export var speed := 55.0
## How long it takes to notice that Wick is behind it.
@export var seconds_to_turn := 0.9
@export var sees_from := 330.0

var dead := false
var facing := -1.0
var turn_left := 0.0
var clang := 0.0    # 1 right after the claw stopped a hit
var flash := 0.0
var time := 0.0
var knocked := 0.0
## Wick asks for this on every hit. The claw gives nothing.
var embers_per_hit: int:
	get:
		var player := get_tree().get_first_node_in_group("player")
		return 0 if player and _is_blocked(player.attack_direction) else embers_when_open


func _ready() -> void:
	time = position.x
	turn_left = seconds_to_turn


func _physics_process(delta: float) -> void:
	if dead:
		return
	velocity.y = minf(velocity.y + 2200.0 * delta, 900.0)
	knocked = maxf(knocked - delta, 0.0)
	var player := get_tree().get_first_node_in_group("player")
	if knocked > 0.0:
		velocity.x = move_toward(velocity.x, 0.0, 900.0 * delta)
		if is_on_floor() and not _floor_at(signf(velocity.x)):
			velocity.x = 0.0
	else:
		_walk(player, delta)
	move_and_slide()


func _walk(player: Node2D, delta: float) -> void:
	if not is_on_floor():
		return
	var way: Vector2 = player.global_position - global_position if player else Vector2(9999, 0)
	if absf(way.x) < sees_from and absf(way.y) < 170.0:
		# Creep towards Wick, and turn around after a moment
		if way.x * facing < 0.0:
			turn_left -= delta
			if turn_left <= 0.0:
				facing = -facing
				turn_left = seconds_to_turn
			velocity.x = 0.0
			return
		turn_left = seconds_to_turn
		velocity.x = facing * speed if _floor_at(facing) and absf(way.x) > 12.0 else 0.0
		return
	if is_on_wall() and get_wall_normal().x * facing < 0.0 or not _floor_at(facing):
		facing = -facing
	velocity.x = facing * speed * 0.7


## The claw stops anything that comes at it from the front.
func _is_blocked(direction: Vector2) -> bool:
	return direction.x * facing < 0.0


func take_hit(damage: int, direction: Vector2) -> void:
	if dead:
		return
	knocked = 0.18
	if _is_blocked(direction) and damage < 3:
		velocity.x = direction.x * 120.0
		clang = 1.0
		Sfx.play("clink")
		return
	velocity.x = direction.x * 260.0
	health -= damage
	flash = 1.0
	Sfx.play("hit")
	if health <= 0:
		dead = true
		get_tree().call_group("main", "enemy_beaten", self)
		collision_layer = 0
		Sfx.play("splat")
		var tween := create_tween()
		tween.tween_property(self, "scale", Vector2(1.5, 0.1), 0.2)
		tween.tween_property(self, "modulate:a", 0.0, 0.35)
		tween.tween_callback(queue_free)


func _floor_at(side: float) -> bool:
	var from := global_position + Vector2(side * 38.0, -8)
	var ray := PhysicsRayQueryParameters2D.create(from, from + Vector2(0, 26), 1)
	return not get_world_2d().direct_space_state.intersect_ray(ray).is_empty()


func _process(delta: float) -> void:
	time += delta
	flash = maxf(flash - delta * 6.0, 0.0)
	clang = maxf(clang - delta * 4.0, 0.0)
	queue_redraw()


func _draw() -> void:
	# Drawn facing right, then flipped when it looks left
	draw_set_transform(Vector2.ZERO, 0.0, Vector2(facing, 1))
	var shell := Color(0.42, 0.34, 0.62).lerp(Color.WHITE, flash)
	var belly := Color(0.68, 0.56, 0.78).lerp(Color.WHITE, flash)
	var crystal := Color(0.4, 0.9, 1.0).lerp(Color.WHITE, maxf(clang, flash))
	var walk := time * 9.0 if absf(velocity.x) > 5.0 else 0.0
	for i in 6:
		var x := -20.0 + (i % 3) * 15.0
		var step := sin(walk + i * 2.1) * 4.0
		var knee := Vector2(x + (-8 if i < 3 else 6), -15 - absf(step) * 0.5)
		var leg := shell.darkened(0.45 if i < 3 else 0.2)
		draw_polyline(PackedVector2Array([Vector2(x, -18), knee, Vector2(knee.x + step - 3, 0)]), leg, 4.5)
	# Crystals growing out of its back
	for i in 4:
		var foot := Vector2(-22 + i * 10, -30)
		var up := Vector2(-9 + i * 4, -15 - (i % 2) * 9)
		draw_colored_polygon(PackedVector2Array([foot + Vector2(-5, 3), foot + Vector2(-4, 0) + up * 0.6, foot + up, foot + Vector2(1, 3)]), Color(1.0, 0.5, 0.85))
		draw_colored_polygon(PackedVector2Array([foot + Vector2(1, 3), foot + up, foot + Vector2(5, 0) + up * 0.6, foot + Vector2(6, 3)]), Color(0.68, 0.28, 0.66))
	var body := PackedVector2Array()
	for i in 17:
		var a := PI + PI * i / 16.0
		body.append(Vector2(-6 + cos(a) * 29.0, -13 + sin(a) * 22.0))
	body.append(Vector2(16, -9))
	body.append(Vector2(-28, -9))
	draw_colored_polygon(body, shell)
	draw_line(Vector2(-29, -12), Vector2(18, -12), belly, 6.0)
	draw_arc(Vector2(-6, -13), 21.0, PI * 1.15, PI * 1.6, 9, shell.lightened(0.3), 3.0)
	for spot in 3:
		draw_circle(Vector2(-18 + spot * 9, -22 - (spot % 2) * 5), 2.2, shell.darkened(0.3))
	# Eyes on stalks
	for i in 2:
		var eye := Vector2(8 + i * 9, -42 + sin(time * 3.0 + i) * 1.5)
		draw_line(Vector2(6 + i * 7, -28), eye, shell.darkened(0.1), 3.0)
		draw_circle(eye, 5.0, Color(0.97, 0.96, 1.0))
		draw_circle(eye + Vector2(1.8, 0.5), 2.4, Color(0.1, 0.07, 0.14))
	# The shield claw, in two halves
	var claw := Vector2(31 - clang * 6.0, -24 + sin(time * 3.0) * 1.5)
	draw_line(Vector2(14, -16), claw, shell.darkened(0.15), 7.0)
	draw_colored_polygon(PackedVector2Array([claw + Vector2(-9, 14), claw + Vector2(-11, -10), claw + Vector2(-2, -25), claw + Vector2(1, -3)]), crystal.darkened(0.3))
	draw_colored_polygon(PackedVector2Array([claw + Vector2(-9, 14), claw + Vector2(1, -3), claw + Vector2(9, -23), claw + Vector2(14, -2), claw + Vector2(5, 17)]), crystal)
	draw_line(claw + Vector2(9, -22), claw + Vector2(6, 12), Color(1, 1, 1, 0.7), 2.0)
	if clang > 0.0:
		for i in 5:
			var way := Vector2.from_angle((i - 2) * 0.5)
			draw_line(claw + way * (20.0 + (1.0 - clang) * 16.0), claw + way * (30.0 + (1.0 - clang) * 22.0), Color(1, 1, 1, clang), 2.5)
	draw_set_transform(Vector2.ZERO)
