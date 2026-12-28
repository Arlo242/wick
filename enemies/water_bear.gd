extends CharacterBody2D
## A water bear (tardigrade), nearly impossible to hurt twice in a row.
## After each hit it curls into a hard ball for a moment. Swings bounce off
## the ball and knock it around, and Wick can bounce on it too.

@export var health := 3
@export var embers_per_hit := 1
@export var speed := 45.0
@export var curl_seconds := 1.3
## Turn this on and the bear drifts through the air instead of walking.
@export var floats := false
## How far a floating bear drifts from where it started.
@export var drift_distance := 130.0

var dead := false
var curl_left := 0.0
var curl := 0.0   # how curled up it looks, from 0 to 1
var facing := -1.0
var flash := 0.0
var time := 0.0
var home := Vector2.ZERO
var embers_when_open := 1


func _ready() -> void:
	home = position
	time = position.x
	embers_when_open = embers_per_hit


func _physics_process(delta: float) -> void:
	if dead:
		return
	curl_left = maxf(curl_left - delta, 0.0)
	embers_per_hit = 0 if curl_left > 0.0 else embers_when_open
	if floats:
		_float(delta)
	else:
		_walk(delta)
	move_and_slide()


func _walk(delta: float) -> void:
	velocity.y = minf(velocity.y + 2200.0 * delta, 900.0)
	if curl_left > 0.0:
		# Roll, but stop at edges
		velocity.x = move_toward(velocity.x, 0.0, 420.0 * delta)
		if is_on_floor() and not _floor_at(signf(velocity.x)):
			velocity.x = 0.0
		return
	if is_on_floor() and (is_on_wall() and get_wall_normal().x * facing < 0.0 or not _floor_at(facing)):
		facing = -facing
	velocity.x = facing * speed


func _float(delta: float) -> void:
	var wish := Vector2(facing * speed, (home.y - position.y) * 2.0 + sin(time * 1.8) * 22.0)
	if curl_left > 0.0:
		wish.x = 0.0
	elif is_on_wall() and get_wall_normal().x * facing < 0.0:
		facing = -facing
	elif (position.x - home.x) * facing > drift_distance:
		facing = -facing
	velocity = velocity.move_toward(wish, 500.0 * delta)


func take_hit(damage: int, direction: Vector2) -> void:
	if dead:
		return
	velocity.x = direction.x * 300.0
	if floats:
		velocity.y = direction.y * 220.0
	if curl_left > 0.0:
		Sfx.play("clink")
		return
	health -= damage
	flash = 1.0
	curl_left = curl_seconds
	Sfx.play("hit")
	if health <= 0:
		dead = true
		collision_layer = 0
		Sfx.play("splat")
		var tween := create_tween()
		tween.tween_property(self, "scale", Vector2(1.5, 0.1), 0.2)
		tween.tween_property(self, "modulate:a", 0.0, 0.35)
		tween.tween_callback(queue_free)


func _floor_at(side: float) -> bool:
	var from := global_position + Vector2(side * 36.0, -8)
	var ray := PhysicsRayQueryParameters2D.create(from, from + Vector2(0, 26), 1)
	return not get_world_2d().direct_space_state.intersect_ray(ray).is_empty()


func _process(delta: float) -> void:
	time += delta
	flash = maxf(flash - delta * 6.0, 0.0)
	# Start uncurling a little early, so you can see it is about to open
	curl = move_toward(curl, 1.0 if curl_left > 0.25 else 0.0, delta * 7.0)
	queue_redraw()


func _draw() -> void:
	var skin := Color(0.72, 0.6, 0.5).lerp(Color.WHITE, flash)
	var fold := Color(0.5, 0.4, 0.38)
	var light := Color(0.88, 0.77, 0.64).lerp(Color.WHITE, flash)
	if curl > 0.55:
		# A hard ball, shaking just before it opens
		var shake := sin(time * 60.0) * 2.0 if curl_left < 0.5 else 0.0
		var middle := Vector2(shake, -24)
		draw_circle(middle, 25.0, fold)
		draw_circle(middle, 22.5, skin.darkened(0.12))
		for i in 4:
			var turn := position.x * 0.04 + i * PI / 2.0
			draw_arc(middle, 14.0, turn, turn + 1.1, 8, fold, 3.0)
		draw_arc(middle, 18.0, -2.4, -1.2, 10, light, 3.0)
		return
	# Eight stubby legs: four in front, and four behind that are darker
	for i in 8:
		var behind := i < 4
		var step := time * (3.0 if floats else 7.0) + i * 1.7
		var foot := Vector2(-27 + (i % 4) * 16 + (5 if behind else 0) + sin(step) * 4.0, -4.0 - maxf(cos(step), 0.0) * 4.0)
		foot.x *= facing
		draw_line(Vector2(foot.x, -17), foot, fold if behind else skin.darkened(0.1), 11.0)
		draw_circle(foot, 5.5, fold if behind else skin.darkened(0.1))
		for claw in [-3.0, 0.0, 3.0]:
			draw_line(foot + Vector2(claw, 3), foot + Vector2(claw + facing * 2.0, 7), Color(0.2, 0.15, 0.18), 1.5)
	# Plump body made of overlapping rolls, tail to head
	for i in 5:
		var spot := Vector2(facing * (-27 + i * 13), -25 + sin(time * 3.0 + i) * 1.0)
		var size: float = [15.0, 19.0, 20.0, 18.0, 15.0][i]
		draw_circle(spot, size + 2.0, fold)
		draw_circle(spot, size, skin)
		draw_circle(spot + Vector2(0, -size * 0.45), size * 0.45, light)
	# Head, tiny eyes and the round snout
	var head := Vector2(facing * 36, -24)
	draw_circle(head, 12.0, skin)
	draw_circle(head + Vector2(facing * 10, 3), 6.0, fold)
	draw_circle(head + Vector2(facing * 11, 3), 3.0, Color(0.2, 0.12, 0.16))
	draw_circle(head + Vector2(facing * 1, -5), 2.6, Color(0.1, 0.07, 0.12))
	draw_circle(head + Vector2(facing * 1.8, -5.8), 0.9, Color.WHITE)
