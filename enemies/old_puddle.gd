extends CharacterBody2D
## Old Puddle, the boss. It crawls, squashes down as a warning, then either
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
var squash := 0.0   # 1 = flat as a pancake, -1 = stretched tall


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
		tween.tween_property(self, "scale", Vector2(1.9, 0.05), 0.9).set_trans(Tween.TRANS_BACK)
		tween.tween_property(self, "modulate:a", 0.0, 0.8)
		tween.tween_callback(queue_free)


func _process(delta: float) -> void:
	time += delta
	flash = maxf(flash - delta * 7.0, 0.0)
	queue_redraw()


func _draw() -> void:
	var wobble := sin(time * 4.0) * 3.0
	var wide := 78.0 + squash * 20.0 + wobble
	var tall := 108.0 - squash * 34.0 - wobble
	var angry := health <= max_health / 2.0
	var body := PackedVector2Array()
	for i in 33:
		var a := PI + PI * i / 32.0
		body.append(Vector2(cos(a) * wide, sin(a) * tall + sin(a * 9.0 + time * 5.0) * 2.0))
	draw_colored_polygon(body, (Color(0.3, 0.28, 0.62) if angry else Color(0.13, 0.38, 0.58)).lerp(Color.WHITE, flash))
	draw_polyline(body, Color(0.55, 0.92, 1.0), 4.0)
	# A crown of dead candle stubs, from the lights it has put out
	for i in 5:
		var x := (i - 2) * 19.0
		var y := -tall * sqrt(maxf(1.0 - pow(x / wide, 2.0), 0.0)) + 5.0
		var stub := 15.0 + fmod(i * 7.0, 11.0)
		draw_rect(Rect2(x - 6, y - stub, 12, stub), Color(0.72, 0.65, 0.6))
		draw_line(Vector2(x, y - stub), Vector2(x + 2, y - stub - 7), Color(0.1, 0.08, 0.1), 2.0)
	# Bubbles, eyes and mouth
	for i in 4:
		var rise := fmod(time * 0.35 + i * 0.27, 1.0)
		draw_arc(Vector2(-42 + i * 27, -tall * 0.55 * rise - 8), 4.0 + i, 0, TAU, 14, Color(0.6, 0.9, 1.0, 0.45 * (1.0 - rise)), 2.0)
	for x in [-6.0, 32.0]:
		var eye := Vector2(facing * x, -tall * 0.58)
		if state == "asleep":
			draw_arc(eye, 9.0, 0.2, PI - 0.2, 10, Color(0.85, 1.0, 1.0), 3.0)
			continue
		draw_circle(eye, 12.0, Color(1.0, 0.85, 0.75) if angry else Color(0.9, 1.0, 1.0))
		draw_circle(eye + Vector2(facing * 4, 2), 5.5, Color(0.05, 0.08, 0.18))
	draw_arc(Vector2(facing * 14, -tall * 0.24), 15.0, PI + 0.3, TAU - 0.3, 12, Color(0.04, 0.1, 0.2), 5.0)
