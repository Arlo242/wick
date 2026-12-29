extends "res://enemies/drip.gd"
## Spilled ink that has come alive. As a puddle it slides under Wick, and
## nothing can hurt it. When it bubbles, move away! Then it rises up, and that
## is the time to hit it.

@export var sees_from := 460.0

var harmless := true     # a puddle can't hurt or be hurt
var state := "puddle"
var state_left := 1.0
var tall := 0.0          # 0 = flat, 1 = all the way up


func _ready() -> void:
	super()
	collision_layer = 0


func _physics_process(delta: float) -> void:
	velocity.y = minf(velocity.y + 2200.0 * delta, 900.0)
	state_left -= delta
	var player := get_tree().get_first_node_in_group("player")
	if dead or player == null:
		velocity.x = 0.0
		move_and_slide()
		return
	var gap: Vector2 = player.global_position - global_position
	match state:
		"puddle":
			var sees: bool = absf(gap.x) < sees_from and absf(gap.y) < 190.0 and not player.dead
			if absf(gap.x) > 8.0:
				facing = signf(gap.x)
			var moving := sees and absf(gap.x) > 12.0 and _floor_at(facing)
			velocity.x = facing * speed if moving else 0.0
			if sees and state_left <= 0.0 and (absf(gap.x) < 34.0 or not moving and absf(gap.x) < 150.0):
				_change("bubble", 0.5)
				Sfx.play("fizzle")
		"bubble":
			velocity.x = 0.0
			if state_left <= 0.0:
				_change("up", 1.5)
				harmless = false
				collision_layer = 4
				Sfx.play("splash")
		"up":
			velocity.x = move_toward(velocity.x, 0.0, 1400.0 * delta)
			if state_left <= 0.0:
				_change("puddle", 0.7)
				harmless = true
				collision_layer = 0
	move_and_slide()


func _change(new_state: String, seconds: float) -> void:
	state = new_state
	state_left = seconds


func take_hit(damage: int, direction: Vector2) -> void:
	if harmless:
		return
	super(damage, direction)
	velocity.x = direction.x * 130.0


func _process(delta: float) -> void:
	super(delta)
	tall = move_toward(tall, 1.0 if state == "up" else 0.0, delta * (9.0 if state == "up" else 5.0))


func _draw() -> void:
	var ink := Color(0.2, 0.13, 0.36).lerp(Color.WHITE, flash)
	var shine := Color(0.55, 0.42, 0.9)
	var wide := lerpf(38.0, 27.0, tall) + sin(time * 5.0) * 2.0
	var pool := PackedVector2Array()
	for i in 25:
		var a := TAU * i / 24.0
		pool.append(Vector2(cos(a) * (wide + 5.0), -4.0 + sin(a) * 6.0))
	draw_colored_polygon(pool, ink)
	draw_polyline(pool, shine, 1.8)
	if state == "bubble":
		for i in 6:
			var rise := fmod(time * 2.6 + i * 0.29, 1.0)
			draw_circle(Vector2((i - 2.5) * 11.0, -6.0 - rise * 26.0), 6.0 * (1.0 - rise) + 1.0, shine)
	if tall < 0.05:
		for x in [-7.0, 7.0]:
			draw_circle(Vector2(x + facing * 6.0, -6), 3.0, Color(1.0, 0.95, 0.7))
		return
	var high := 78.0 * tall
	var body := PackedVector2Array()
	for i in 21:
		var t := i / 20.0
		var side := lerpf(-1.0, 1.0, t)
		var up := sqrt(maxf(1.0 - side * side, 0.0))
		body.append(Vector2(side * wide * (1.0 - up * 0.18) + sin(time * 4.0 + up * 3.0) * 5.0 * up, -up * high - 3.0))
	draw_colored_polygon(body, ink)
	draw_polyline(body, shine, 2.5)
	var face := Vector2(sin(time * 4.0 + 2.6) * 4.0 + facing * 5.0, -high * 0.68)
	for side in [-1.0, 1.0]:
		draw_circle(face + Vector2(side * 9.0, 0), 6.0 * tall, Color(1.0, 0.95, 0.7))
		draw_circle(face + Vector2(side * 9.0 + facing * 2.0, 1), 2.6 * tall, Color(0.13, 0.05, 0.2))
		# Arms of ink that reach up
		var arm := PackedVector2Array([Vector2(side * wide * 0.7, -high * 0.45), Vector2(side * (wide + 13.0), -high * 0.62), Vector2(side * (wide + 9.0), -high * (0.95 + 0.08 * sin(time * 8.0 + side)))])
		draw_polyline(arm, ink, 9.0)
		draw_circle(arm[2], 6.0, ink)
	draw_arc(face + Vector2(0, 15), 7.0, PI, TAU, 10, Color(1.0, 0.95, 0.7), 2.5)
