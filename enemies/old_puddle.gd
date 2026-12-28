extends CharacterBody2D
## Old Puddle, the boss: a stone golem held together by cave water.
## It stomps closer, crouches down as a warning, then either
## leaps at Wick and makes waves, or spits drops. It speeds up at half health.

@export var max_health := 16
@export var embers_per_hit := 1
@export var crawl_speed := 80.0
## The fight starts when Wick comes this close.
@export var wakes_from := 620.0

var health := 16
var dead := false
var state := "asleep"
var state_left := 0.0
var next_move := "leap"
var facing := -1.0
var flash := 0.0
var time := 0.0
var squash := 0.0   # 1 = crouched with fists on the ground, -1 = arms up high
var crumble := 0.0  # 0 = in one piece, 1 = a pile of rocks


func _ready() -> void:
	health = max_health
	var main := get_tree().get_first_node_in_group("main")
	if main and main.is_finished("boss"):
		queue_free()


func _physics_process(delta: float) -> void:
	var player := get_tree().get_first_node_in_group("player")
	if dead or player == null:
		return
	velocity.y += 2200.0 * delta
	state_left -= delta
	var to_player: float = player.global_position.x - global_position.x
	var hurry := 0.65 if health <= max_health / 2.0 else 1.0
	match state:
		"asleep":
			velocity.x = 0.0
			if absf(to_player) < wakes_from and not player.frozen:
				get_tree().call_group("hud", "show_boss", "Old Puddle", 1.0)
				get_tree().call_group("gates", "close_up")
				_start("crawl", 0.8)
		"crawl":
			facing = signf(to_player) if to_player != 0.0 else 1.0
			# Keeps a little distance, so Wick is never squeezed into a corner
			velocity.x = facing * crawl_speed / hurry if absf(to_player) > 130.0 else 0.0
			if state_left <= 0.0:
				_start("warn", 0.55 * hurry)
		"warn":
			velocity.x = 0.0
			squash = lerpf(squash, 1.0, 1.0 - exp(-10.0 * delta))
			if state_left <= 0.0:
				if next_move == "leap":
					velocity = Vector2(clampf(to_player / 0.8, -560.0, 560.0), -880.0)
					Sfx.play("jump")
					_start("leap", 0.1)
				else:
					_spit(to_player)
					_start("rest", 0.7 * hurry)
				next_move = "spit" if next_move == "leap" else "leap"
		"leap":
			squash = lerpf(squash, -0.6, 1.0 - exp(-12.0 * delta))
			if state_left <= 0.0 and is_on_floor():
				_make_waves()
				squash = 1.0
				_start("rest", 1.0 * hurry)
		"rest":
			velocity.x = 0.0
			if state_left <= 0.0:
				_start("crawl", 0.9 * hurry)
	if state in ["crawl", "rest"]:
		squash = lerpf(squash, 0.0, 1.0 - exp(-7.0 * delta))
	move_and_slide()


func _start(new_state: String, seconds: float) -> void:
	state = new_state
	state_left = seconds


func _make_waves() -> void:
	Sfx.play("thud")
	get_tree().call_group("main", "add_shake", 9.0)
	for side in [-1.0, 1.0]:
		_throw(Vector2(side * 70.0, 0), Vector2(side * 380.0, 0), true)


func _spit(to_player: float) -> void:
	Sfx.play("splash")
	squash = -0.8
	for i in 3:
		var speed := clampf(to_player, -600.0, 600.0) * (0.55 + i * 0.35) + facing * 40.0
		_throw(Vector2(0, -90), Vector2(speed, -620.0), false)


func _throw(from: Vector2, speed: Vector2, is_wave: bool) -> void:
	var splash := Node2D.new()
	splash.set_script(preload("res://enemies/splash.gd"))
	splash.position = position + from
	splash.velocity = speed
	splash.is_wave = is_wave
	splash.z_index = 4
	get_parent().add_child(splash)


func take_hit(damage: int, _direction: Vector2) -> void:
	if dead:
		return
	health -= damage
	flash = 1.0
	Sfx.play("hit")
	$Splash.restart()
	get_tree().call_group("hud", "show_boss", "Old Puddle", maxf(float(health) / max_health, 0.0))
	if health <= 0:
		dead = true
		collision_layer = 0
		Sfx.play("splat")
		get_tree().call_group("main", "add_shake", 14.0)
		get_tree().call_group("main", "finish", "boss")
		var tween := create_tween()
		tween.tween_property(self, "crumble", 1.0, 0.9).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
		tween.tween_property(self, "modulate:a", 0.0, 0.9).set_delay(0.5)
		tween.tween_callback(queue_free)


func _process(delta: float) -> void:
	time += delta
	flash = maxf(flash - delta * 7.0, 0.0)
	queue_redraw()


func _draw() -> void:
	var angry := health <= max_health / 2.0
	var water := Color(1.0, 0.45, 0.35) if angry else Color(0.4, 0.88, 1.0)
	if state == "asleep":
		water = water.darkened(0.6)
	var crouch := maxf(squash, 0.0)
	var reach := maxf(-squash, 0.0)
	var breath := sin(time * 2.5) * 1.5
	var walking := state == "crawl" and absf(velocity.x) > 5.0
	var stomp := time * 8.0
	var chest := Vector2(0, -64.0 + crouch * 20.0 - reach * 6.0 + breath)

	# Legs, stepping one at a time
	for side in [-1.0, 1.0]:
		var lift := maxf(sin(stomp + side * PI / 2.0), 0.0) * 10.0 if walking else 0.0
		_rock(Vector2(side * (27.0 + crouch * 9.0), -15.0 - lift), Vector2(38, 32), 3 + int(side), 0.82)

	# Water running through the joints, seen between the rocks
	if crumble < 0.1:
		draw_circle(chest + Vector2(0, 26), 20.0, water.darkened(0.25))
		for side in [-1.0, 1.0]:
			draw_circle(chest + Vector2(side * 43, -8), 13.0, water.darkened(0.25))

	_rock(chest, Vector2(92, 64), 10, 1.0)

	# Glowing cracks around a bright heart
	if crumble < 0.1:
		var heart := chest + Vector2(facing * 6.0, 2)
		for crack in [[Vector2(-30, -16), Vector2(-15, -8)], [Vector2(28, -20), Vector2(14, -7)],
				[Vector2(-26, 20), Vector2(-12, 9)], [Vector2(24, 22), Vector2(10, 12)]]:
			draw_polyline(PackedVector2Array([heart, heart + crack[1], heart + crack[0]]), water, 3.0)
		var beat := 9.0 + sin(time * (9.0 if angry else 5.0)) * 1.5
		draw_circle(heart, beat + 4.0, Color(water, 0.35))
		draw_circle(heart, beat, water)
		draw_circle(heart, beat * 0.45, Color.WHITE)

	# Head, sunk between the shoulders, with a crown of dead candle stubs
	var head := chest + Vector2(facing * 9.0, -43.0 + crouch * 7.0)
	if crumble < 0.1:
		for i in 4:
			var x := (i - 1.5) * 11.0
			var stub := 11.0 + fmod(i * 7.0, 9.0)
			draw_rect(Rect2(head.x + x - 4, head.y - 14 - stub, 8, stub + 4), Color(0.75, 0.68, 0.62))
			draw_line(Vector2(head.x + x, head.y - 14 - stub), Vector2(head.x + x + 2, head.y - 20 - stub), Color(0.1, 0.08, 0.1), 2.0)
	_rock(head, Vector2(52, 36), 20, 1.12)
	if crumble < 0.1:
		var brow := head + Vector2(facing * 6.0, -3)
		draw_rect(Rect2(brow.x - 19, brow.y - 5, 38, 11), Color(0.07, 0.07, 0.13))
		for x in [-10.0, 10.0]:
			if state == "asleep":
				draw_line(brow + Vector2(x - 4, 2), brow + Vector2(x + 4, 2), water, 2.0)
			else:
				draw_circle(brow + Vector2(x, 0.5), 4.5, water)
				draw_circle(brow + Vector2(x + facing, 0.5), 2.0, Color.WHITE)

	# Arms: hanging, then fists on the ground to warn, then up high in a leap
	for side in [-1.0, 1.0]:
		var swing := sin(stomp + side * PI / 2.0) * 7.0 if walking else 0.0
		var shoulder := chest + Vector2(side * 50, -18)
		var fist := chest + Vector2(side * (62.0 + swing * 0.3), 30.0 + swing)
		fist = fist.lerp(Vector2(side * 66.0, -17), crouch)
		fist = fist.lerp(chest + Vector2(side * 56.0, -66), reach)
		if crumble < 0.1:
			draw_line(shoulder, fist, water.darkened(0.25), 11.0)
		_rock(shoulder.lerp(fist, 0.5), Vector2(24, 24), 30 + int(side), 0.88)
		_rock(shoulder, Vector2(40, 34), 40 + int(side), 1.06)
		_rock(fist, Vector2(38, 34), 50 + int(side), 1.0)


## One lumpy boulder: a dark edge, a face, a sunlit top and a patch of moss.
## When the golem is beaten, each one tumbles to the ground.
func _rock(middle: Vector2, size: Vector2, looks: int, bright: float) -> void:
	var dice := RandomNumberGenerator.new()
	dice.seed = looks * 977
	var turn := 0.0
	if crumble > 0.0:
		middle.x *= 1.0 + crumble * 0.55
		middle.y = lerpf(middle.y, -size.y * 0.42, crumble)
		turn = dice.randf_range(-1.2, 1.2) * crumble
	var edge := PackedVector2Array()
	var face := PackedVector2Array()
	var top := PackedVector2Array()
	for i in 10:
		var a := i * TAU / 10.0 + 0.3
		# Between a circle and a box, with uneven corners
		var corner := Vector2(signf(cos(a)) * pow(absf(cos(a)), 0.65), signf(sin(a)) * pow(absf(sin(a)), 0.65))
		corner *= size * 0.5 * dice.randf_range(0.9, 1.08)
		edge.append(middle + (corner * 1.0).rotated(turn))
		face.append(middle + (corner * 0.88).rotated(turn))
		top.append(middle + (Vector2(corner.x * 0.7, corner.y * 0.32 - size.y * 0.2)).rotated(turn))
	var stone := Color(0.42 * bright, 0.45 * bright, 0.56 * bright)
	draw_colored_polygon(edge, stone.darkened(0.5).lerp(Color.WHITE, flash))
	draw_colored_polygon(face, stone.lerp(Color.WHITE, flash))
	draw_colored_polygon(top, stone.lightened(0.2).lerp(Color.WHITE, flash))
	if looks % 2 == 0:
		var moss := middle + Vector2(-size.x * 0.22, -size.y * 0.36).rotated(turn)
		for i in 3:
			draw_circle(moss + Vector2(i * size.x * 0.12, (i % 2) * 3.0), size.y * 0.1, Color(0.3, 0.56, 0.42).lerp(Color.WHITE, flash))
