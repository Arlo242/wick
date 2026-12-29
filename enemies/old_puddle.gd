extends CharacterBody2D
## Golem of Stone, the boss, held together by cave water.
## (The Thunder Golem in thunder_golem.gd is built on top of this.)
##
## It wakes with a roar, and roars again when it is down to half health. From
## then on its heart burns red, it is faster, and roars shake the roof loose.
## It stomps closer, then picks an attack that suits how far away Wick is:
##   punch  - pulls one fist back, then steps in and swings (close)
##   pound  - lifts both fists and slams the ground, making waves (middle)
##   throw  - digs up a boulder and hurls it (far)
##   leap   - jumps at Wick, but only once it is below half health
## The other golems can also punch several times in a row, and leap twice.
## Enough hits stun it: it drops to its knees and can't hurt Wick for a while.
## Once beaten, it is a pile of rocks when Wick comes back. Pressing E there
## puts it together again for another fight.

@export var max_health := 24
@export var embers_per_hit := 1
## Wax beads dropped when beaten. The smith takes these as money.
@export var beads := 25
@export var walk_speed := 120.0
@export var charge_speed := 760.0
@export var boss_name := "Golem of Stone"
## How long it waits before its next attack. Lower is harder.
@export var pause_between := 0.9
## How much time things take when it is angry. 0.75 means a quarter less.
@export var angry_hurry := 0.75
## Turn on for a golem that punches again and again, and leaps twice when angry.
## The Golem of Stone is the first boss, so it doesn't.
@export var combos := false
## The fight starts when Wick comes this close.
@export var wakes_from := 620.0

@export_group("Stun")
## How much damage it takes before it is stunned.
@export var hits_to_stun := 7
@export var stun_seconds := 2.6

# The colors, so another golem can look different
var stone_color := Color(0.33, 0.35, 0.45)
var calm_color := Color(0.4, 0.88, 1.0)
var angry_color := Color(1.0, 0.3, 0.2)
var wave_color := Color(0.3, 0.7, 0.92)

var health := 24
var dead := false
var harmless := false       # true while stunned, so touching it is safe
var state := "asleep"
var state_left := 0.0
var last_attack := ""
var has_raged := false      # it only loses its temper once
var jaw := 0.0              # how far its mouth is open
var stun_damage := 0
var punches_left := 0       # more punches to come in this attack
var leaped_twice := false
var facing := -1.0
var flash := 0.0
var time := 0.0
var steps := 0.0            # counts up as it walks, to move the legs
var near_pile := false      # Wick is close enough to wake the pile of rocks
var crumble := 0.0          # 0 = in one piece, 1 = a pile of rocks

# The pose it is in now. Each moves smoothly towards where it should be.
var crouch := 0.0
var lean := 0.0
var droop := 0.0
var fists := {-1.0: Vector2(-64, -36), 1.0: Vector2(64, -36)}


func _ready() -> void:
	add_to_group("zappable")
	health = max_health
	var main := get_tree().get_first_node_in_group("main")
	if main and main.is_finished("boss"):
		state = "pile"
		crumble = 1.0
		collision_layer = 0  # just rocks: nothing to hit, and nothing that hurts


func _physics_process(delta: float) -> void:
	var player := get_tree().get_first_node_in_group("player")
	if dead or player == null:
		return
	velocity.y += 2200.0 * delta
	state_left -= delta
	var to_player: float = player.global_position.x - global_position.x
	var time_up := state_left <= 0.0
	# Below half health, everything takes less time
	var hurry := angry_hurry if _is_angry() else 1.0
	near_pile = state == "pile" and absf(to_player) < 110.0 and not player.frozen
	match state:
		"pile":
			if near_pile and player.wants_to_talk():
				_wake_again()
		"asleep":
			velocity.x = 0.0
			if absf(to_player) < wakes_from and not player.frozen:
				_start_fight()
		"walk":
			_walk(to_player, delta, hurry)
			if time_up and _is_angry() and not has_raged:
				has_raged = true
				_roar(1.3)
			elif time_up:
				_choose_attack(absf(to_player), hurry)

		"roar":
			velocity.x = 0.0
			get_tree().call_group("main", "add_shake", 3.5)
			if time_up:
				_start("walk", 0.5 * hurry)

		"punch_back":
			velocity.x = move_toward(velocity.x, -facing * 40.0, 600.0 * delta)
			if time_up:
				velocity.x = facing * 520.0
				Sfx.play("swing")
				_start("punch_out", 0.24)
		"punch_out":
			velocity.x = move_toward(velocity.x, 0.0, 1500.0 * delta)
			_hurt_near_fist(player)
			if time_up and punches_left > 0 and absf(to_player) < 330.0:
				# Turns to Wick and swings the other fist
				punches_left -= 1
				facing = signf(to_player) if to_player != 0.0 else facing
				_start("punch_back", 0.42 * hurry)
			elif time_up:
				_start("rest", 0.75 * hurry)

		"pound_up":
			velocity.x = 0.0
			if time_up:
				_slam()
				_start("pound_down", 0.85 * hurry)

		"dig":
			velocity.x = 0.0
			if time_up:
				Sfx.play("land")
				_start("lift", 0.5 * hurry)
		"lift":
			velocity.x = 0.0
			if time_up:
				_throw_rock(player)
				_start("throw_out", 0.6 * hurry)

		"crouch":
			velocity.x = 0.0
			if time_up:
				velocity = Vector2(clampf(to_player / 0.8, -560.0, 560.0), -880.0)
				Sfx.play("jump")
				_start("leap", 0.1)
		"leap":
			if time_up and is_on_floor():
				_slam()
				if combos and _is_angry() and not leaped_twice:
					leaped_twice = true
					_start("crouch", 0.5 * hurry)
				else:
					_start("pound_down", 1.0 * hurry)

		"stunned":
			velocity.x = move_toward(velocity.x, 0.0, 900.0 * delta)
			if time_up:
				_start("rest", 0.6)
				_show_health()
		"rest", "pound_down", "throw_out", "call_out":
			velocity.x = move_toward(velocity.x, 0.0, 1800.0 * delta)
			if time_up:
				harmless = false  # after a stun, Wick gets a moment to back away
				_start("walk", pause_between * hurry)
		"brace":
			velocity.x = 0.0
			if time_up:
				facing = signf(player.global_position.x - global_position.x)
				Sfx.play("roar")
				_start("charge", 1.1)
		"charge":
			velocity.x = facing * charge_speed
			get_tree().call_group("main", "add_shake", 2.5)
			if is_on_wall() and state_left < 1.0:
				# Runs into the wall: a good moment to hit it
				Sfx.play("thud")
				get_tree().call_group("main", "add_shake", 10.0)
				velocity.x = -facing * 150.0
				_start("rest", 1.5 * hurry)
			elif time_up:
				_start("rest", 0.9 * hurry)
		_:
			_other_state(player, delta, hurry, time_up)
	move_and_slide()


## Crouches down, then rushes across the room. Only some golems do this.
func _brace(hurry: float) -> void:
	Sfx.play("thud")
	_start("brace", 0.75 * hurry)


## For attacks that only another golem has.
func _other_state(_player: Node2D, _delta: float, _hurry: float, _time_up: bool) -> void:
	pass


## A roar can't hurt, but once it is angry it brings rocks down from the roof.
func _roar(seconds: float) -> void:
	_start("roar", seconds)
	Sfx.play("roar")
	if _is_angry():
		_shake_things_loose()


func _shake_things_loose() -> void:
	var player := get_tree().get_first_node_in_group("player")
	for i in 5:
		var x: float = player.global_position.x + [0.0, -190.0, 190.0, -380.0, 380.0][i] + randf_range(-30.0, 30.0)
		if x < 90.0 or x > 1330.0:
			continue
		_throw(Vector2(x, 100.0) - position, Vector2.ZERO, "rock", 0.7 + i * 0.12)


func _start_fight() -> void:
	get_tree().call_group("hud", "show_boss", boss_name, 1.0)
	Music.play("boss")
	get_tree().call_group("gates", "close_up")
	get_tree().call_group("hud", "show_title", boss_name)
	_roar(1.5)


## The rocks roll back together. It can't hurt or be hurt until it stands.
func _wake_again() -> void:
	_start("waking", 2.0)
	Sfx.play("thud")
	get_tree().call_group("main", "add_shake", 8.0)
	var tween := create_tween()
	tween.tween_property(self, "crumble", 0.0, 1.6).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN_OUT)
	tween.tween_interval(0.4)
	tween.tween_callback(func() -> void:
		collision_layer = 4
		_start_fight())


## Heavy steps: it pushes off with each foot, then nearly stops.
func _walk(to_player: float, delta: float, hurry: float) -> void:
	if to_player != 0.0:
		facing = signf(to_player)
	if absf(to_player) < 135.0 * scale.x:
		# Keeps a little distance, so Wick is never squeezed into a corner
		velocity.x = move_toward(velocity.x, 0.0, 900.0 * delta)
		return
	var before := steps
	steps += delta * 6.5 / hurry
	velocity.x = facing * walk_speed / hurry * (0.35 + absf(sin(steps)) * 0.95)
	if int(before / PI) != int(steps / PI):
		Sfx.play("land")
		get_tree().call_group("main", "add_shake", 2.5)


func _choose_attack(distance: float, hurry: float) -> void:
	var choices := _good_attacks(distance)
	# Not the same attack twice in a row
	choices = choices.filter(func(attack: String) -> bool: return attack != last_attack)
	last_attack = choices.pick_random()
	match last_attack:
		"punch":
			punches_left = (2 if _is_angry() else 1) if combos else 0
			_start("punch_back", 0.55 * hurry)
		"pound":
			_start("pound_up", 0.7 * hurry)
		"throw":
			_start("dig", 0.45 * hurry)
		"leap":
			leaped_twice = false
			_start("crouch", 0.6 * hurry)
		"roar":
			_roar(0.9)
		_:
			_other_attack(last_attack, hurry)


func _good_attacks(distance: float) -> Array:
	var choices: Array = []
	if distance < 210.0:
		choices = ["punch", "punch", "pound"]
	elif distance < 430.0:
		choices = ["pound", "throw"]
	else:
		choices = ["throw", "throw", "pound"]
	if _is_angry():
		choices.append_array(["leap", "roar"])
	return choices


func _other_attack(_attack: String, _hurry: float) -> void:
	pass


func _start(new_state: String, seconds: float) -> void:
	state = new_state
	state_left = seconds


func _is_angry() -> bool:
	return health <= max_health / 2.0


func _hurt_near_fist(player: Node2D) -> void:
	var gap: Vector2 = (player.global_position + Vector2(0, -25) - global_position - fists[facing] * scale.x).abs()
	if gap.x < 34.0 * scale.x and gap.y < 46.0 * scale.x:
		player.hurt_from(global_position.x)


func _slam() -> void:
	Sfx.play("thud")
	get_tree().call_group("main", "add_shake", 9.0)
	for side in [-1.0, 1.0]:
		_throw(Vector2(side * 80.0 * scale.x, 0), Vector2(side * 380.0, 0), "wave")


func _throw_rock(player: Node2D) -> void:
	Sfx.play("swing")
	var from := Vector2(facing * 20.0, -150) * scale.x
	# Works out the arc that lands on Wick after one second
	var way: Vector2 = player.global_position + Vector2(0, -25) - global_position - from
	_throw(from, Vector2(clampf(way.x, -900.0, 900.0), way.y - 550.0), "rock")


func _throw(from: Vector2, speed: Vector2, kind: String, hang := 0.0) -> void:
	var splash := Node2D.new()
	splash.set_script(preload("res://enemies/splash.gd"))
	splash.position = position + from
	splash.velocity = speed
	splash.kind = kind
	splash.hang = hang
	splash.color = wave_color
	splash.z_index = 4
	get_parent().add_child(splash)


func take_hit(damage: int, direction: Vector2) -> void:
	if dead:
		return
	health -= damage
	flash = 1.0
	lean += direction.x * 7.0
	Sfx.play("hit")
	$Splash.restart()
	if health <= 0:
		_fall_apart()
		return
	if state != "stunned" and state != "asleep":
		stun_damage += damage
		if stun_damage >= hits_to_stun:
			stun_damage = 0
			harmless = true
			velocity = Vector2(direction.x * 160.0, minf(velocity.y, 0.0))
			Sfx.play("thud")
			get_tree().call_group("main", "add_shake", 10.0)
			get_tree().call_group("main", "hit_pause", 0.12)
			_start("stunned", stun_seconds)
	_show_health()


func _show_health() -> void:
	var words := boss_name + " is stunned!" if state == "stunned" else boss_name
	get_tree().call_group("hud", "show_boss", words, maxf(float(health) / max_health, 0.0))


func _fall_apart() -> void:
	dead = true
	get_tree().call_group("main", "enemy_beaten", self)
	collision_layer = 0
	Sfx.play("splat")
	get_tree().call_group("hud", "show_boss", boss_name, 0.0)
	Music.play(get_parent().theme)
	get_tree().call_group("main", "add_shake", 14.0)
	get_tree().call_group("main", "finish", "boss")
	var tween := create_tween()
	tween.tween_property(self, "crumble", 1.0, 0.9).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
	tween.tween_property(self, "modulate:a", 0.0, 0.9).set_delay(0.5)
	tween.tween_callback(queue_free)


func _process(delta: float) -> void:
	time += delta
	flash = maxf(flash - delta * 7.0, 0.0)
	if not dead:
		_move_body(delta)
	queue_redraw()


## Decides where the body and fists should be in each state, then eases them
## there. Winding up is slow and striking is fast, which gives it weight.
func _move_body(delta: float) -> void:
	var want_crouch := 0.0
	var want_lean := 0.0
	var want_droop := 0.0
	var front := Vector2(facing * 64.0, -36)   # the fist nearest Wick
	var back := Vector2(-facing * 64.0, -36)
	var quick := 9.0
	match state:
		"walk":
			var swing := sin(steps) * 15.0 if absf(velocity.x) > 5.0 else 0.0
			front += Vector2(swing, -absf(swing) * 0.4)
			back += Vector2(swing, -absf(swing) * 0.4)
			want_lean = facing * 5.0
		"punch_back":
			front = Vector2(-facing * 34.0, -78)
			back = Vector2(facing * 58.0, -52)
			want_lean = -facing * 17.0
			want_crouch = 0.35
			quick = 7.0
		"punch_out":
			front = Vector2(facing * 142.0, -44)
			back = Vector2(-facing * 70.0, -60)
			want_lean = facing * 26.0
			want_crouch = 0.3
			quick = 30.0
		"pound_up":
			front = Vector2(facing * 34.0, -168)
			back = Vector2(-facing * 34.0, -168)
			want_lean = -facing * 8.0
			quick = 7.0
		"pound_down":
			front = Vector2(facing * 68.0, -16)
			back = Vector2(-facing * 68.0, -16)
			want_crouch = 1.0
			want_droop = 5.0
			quick = 26.0 if state_left > 0.4 else 6.0
		"dig":
			front = Vector2(facing * 72.0, -12)
			back = Vector2(facing * 34.0, -12)
			want_crouch = 1.0
			want_lean = facing * 18.0
			want_droop = 6.0
		"lift":
			front = Vector2(facing * 36.0, -152)
			back = Vector2(-facing * 14.0, -152)
			want_lean = -facing * 13.0
			quick = 8.0
		"throw_out":
			front = Vector2(facing * 98.0, -74)
			back = Vector2(facing * 66.0, -54)
			want_lean = facing * 20.0
			want_crouch = 0.3
			quick = 20.0
		"crouch":
			front = Vector2(facing * 66.0, -16)
			back = Vector2(-facing * 66.0, -16)
			want_crouch = 1.0
			quick = 7.0
		"leap":
			front = Vector2(facing * 48.0, -160)
			back = Vector2(-facing * 48.0, -160)
			quick = 12.0
		"stunned":
			front = Vector2(facing * 58.0, -15)
			back = Vector2(-facing * 66.0, -15)
			want_crouch = 1.25
			want_droop = 17.0
			want_lean = facing * 9.0 + sin(time * 3.0) * 4.0
		"roar":
			front = Vector2(facing * 92.0, -96)
			back = Vector2(-facing * 92.0, -96)
			want_lean = -facing * 9.0
			want_droop = -9.0
			quick = 8.0
		"rest":
			front.y += 6.0
			back.y += 6.0
			want_crouch = 0.25
			quick = 5.0
	var other := _other_pose(front, back)
	if not other.is_empty():
		front = other.front
		back = other.back
		want_lean = other.lean
		want_crouch = other.crouch
		quick = other.quick
	var want_jaw := 0.0
	if state == "roar":
		want_jaw = 1.0 + sin(time * 40.0) * 0.12
	elif state in ["punch_out", "pound_up", "leap", "call", "charge", "blow"]:
		want_jaw = 0.55
	jaw = lerpf(jaw, want_jaw, 1.0 - exp(-14.0 * delta))
	var ease_by := 1.0 - exp(-quick * delta)
	fists[facing] = fists[facing].lerp(front, ease_by)
	fists[-facing] = fists[-facing].lerp(back, ease_by)
	crouch = lerpf(crouch, want_crouch, ease_by)
	lean = lerpf(lean, want_lean, ease_by)
	droop = lerpf(droop, want_droop, 1.0 - exp(-8.0 * delta))


## Poses for the moves that only some golems have.
func _other_pose(_front: Vector2, _back: Vector2) -> Dictionary:
	match state:
		"call", "call_out":
			return {"front": Vector2(facing * 44.0, -172), "back": Vector2(-facing * 44.0, -172), "lean": sin(time * 30.0) * 2.0, "crouch": 0.0, "quick": 9.0}
		"brace":
			return {"front": Vector2(facing * 40.0, -20), "back": Vector2(-facing * 84.0, -50), "lean": facing * 14.0 + sin(time * 45.0) * 3.0, "crouch": 1.0, "quick": 9.0}
		"charge":
			return {"front": Vector2(facing * 84.0, -84), "back": Vector2(facing * 60.0, -40), "lean": facing * 34.0, "crouch": 0.6, "quick": 16.0}
		"blow":
			return {"front": Vector2(facing * 96.0, -88 + sin(time * 24.0) * 10.0), "back": Vector2(facing * 70.0, -60 - sin(time * 24.0) * 10.0), "lean": facing * 12.0, "crouch": 0.2, "quick": 12.0}
	return {}


func _draw() -> void:
	var stunned := state == "stunned"
	var water := angry_color if _is_angry() else calm_color
	if state == "asleep" or stunned:
		water = water.darkened(0.5)
	var breath := sin(time * (6.0 if stunned else 2.5)) * 1.5
	var walking := state == "walk" and absf(velocity.x) > 5.0
	var chest := Vector2(lean * 0.8, -64.0 + crouch * 20.0 + breath)
	if walking:
		chest.y -= absf(sin(steps)) * 5.0

	# Legs, stepping one at a time
	for side in [-1.0, 1.0]:
		var step := sin(steps + (PI if side > 0.0 else 0.0)) if walking else 0.0
		var foot := Vector2(side * (27.0 + crouch * 9.0) + step * 9.0 * facing, -15.0 - maxf(cos(steps + (PI if side > 0.0 else 0.0)), 0.0) * (11.0 if walking else 0.0))
		_rock(foot, Vector2(38, 32), 3 + int(side), 0.82)

	if crumble < 0.1:
		_spikes(chest)

	# The far arm goes behind the body
	_arm(-facing, chest, water)

	# Water running through the joints, seen between the rocks
	if crumble < 0.1:
		draw_circle(chest + Vector2(-lean * 0.3, 26), 20.0, water.darkened(0.25))
	_rock(chest, Vector2(92, 64), 10, 1.0)

	# Glowing cracks around a bright heart
	if crumble < 0.1:
		var heart := chest + Vector2(facing * 6.0, 2)
		for crack in [[Vector2(-30, -16), Vector2(-15, -8)], [Vector2(28, -20), Vector2(14, -7)],
				[Vector2(-26, 20), Vector2(-12, 9)], [Vector2(24, 22), Vector2(10, 12)]]:
			draw_polyline(PackedVector2Array([heart, heart + crack[1], heart + crack[0]]), water, 3.0)
		var beat := 9.0 + sin(time * (9.0 if _is_angry() else 5.0)) * 1.5
		draw_circle(heart, beat + 4.0, Color(water, 0.35))
		draw_circle(heart, beat, water)
		draw_circle(heart, beat * 0.45, Color.WHITE)

	_head(chest + Vector2(facing * 9.0 + lean * 0.35, -43.0 + crouch * 5.0 + droop), water)

	# The boulder it is lifting
	if state == "lift" or (state == "dig" and state_left < 0.15):
		_rock((fists[1.0] + fists[-1.0]) * 0.5 + Vector2(0, -22), Vector2(48, 44), 60, 0.95)

	_arm(facing, chest, water)

	if near_pile:
		var font := ThemeDB.fallback_font
		draw_string_outline(font, Vector2(-150, -105), "Press E to fight the golem again", HORIZONTAL_ALIGNMENT_CENTER, 300, 18, 6, Color(0.1, 0.06, 0.1))
		draw_string(font, Vector2(-150, -105), "Press E to fight the golem again", HORIZONTAL_ALIGNMENT_CENTER, 300, 18, Color(1, 0.95, 0.82))

	if stunned and not dead:
		# Drops of water circle its head
		for i in 4:
			var turn := time * 4.5 + i * TAU / 4.0
			draw_circle(chest + Vector2(facing * 12.0 + cos(turn) * 44.0, -78 + droop + sin(turn) * 10.0), 5.0, Color(0.75, 0.97, 1.0))


func _head(head: Vector2, water: Color) -> void:
	# A crown of dead candle stubs, from the lights it has put out
	if crumble < 0.1:
		for i in 4:
			var x := (i - 1.5) * 11.0
			var stub := 11.0 + fmod(i * 7.0, 9.0)
			draw_rect(Rect2(head.x + x - 4, head.y - 14 - stub, 8, stub + 4), Color(0.75, 0.68, 0.62))
			draw_line(Vector2(head.x + x, head.y - 14 - stub), Vector2(head.x + x + 2, head.y - 20 - stub), Color(0.1, 0.08, 0.1), 2.0)
	if crumble < 0.1:
		_horns(head)
		_jaw(head, water)
	_rock(head, Vector2(56, 34), 20, 1.12)
	if crumble >= 0.1:
		return
	var brow := head + Vector2(facing * 6.0, -3)
	draw_colored_polygon(PackedVector2Array([brow + Vector2(-22, -8), brow + Vector2(0, -2), brow + Vector2(22, -8),
		brow + Vector2(20, 7), brow + Vector2(-20, 7)]), Color(0.04, 0.03, 0.07))
	for x in [-10.0, 10.0]:
		var eye := brow + Vector2(x, 0.5)
		if state == "asleep":
			draw_line(eye + Vector2(-4, 1.5), eye + Vector2(4, 1.5), water, 2.0)
		elif state == "stunned":
			draw_line(eye + Vector2(-4, -4), eye + Vector2(4, 4), Color.WHITE, 2.0)
			draw_line(eye + Vector2(-4, 4), eye + Vector2(4, -4), Color.WHITE, 2.0)
		else:
			# Narrow burning eyes, slanting down to the middle
			var out := signf(x)
			draw_circle(eye, 9.0, Color(water, 0.22))
			draw_colored_polygon(PackedVector2Array([eye + Vector2(out * 8, -5), eye + Vector2(out * 6, 3.5), eye + Vector2(-out * 6, 3.5)]), water)
			draw_circle(eye + Vector2(facing + out, 0.8), 1.8, Color.WHITE)
			if _is_angry():
				# Fire trails up from the eyes
				for i in 3:
					var rise := fmod(time * 1.8 + i / 3.0, 1.0)
					draw_circle(eye + Vector2(out * (7.0 + rise * 7.0) - lean * rise * 0.5, -5.0 - rise * 20.0), 3.2 * (1.0 - rise), Color(water, 0.8 - rise * 0.7))


## Two big horns that curl up.
func _horns(head: Vector2) -> void:
	for side in [-1.0, 1.0]:
		var root := head + Vector2(side * 22.0, -8)
		var bend := head + Vector2(side * 43.0, -20)
		var tip := head + Vector2(side * 40.0, -47)
		var dark := stone_color.darkened(0.55).lerp(Color.WHITE, flash)
		draw_colored_polygon(PackedVector2Array([root + Vector2(0, -8), bend + Vector2(-side * 5, -7), tip, bend + Vector2(side * 5, 4), root + Vector2(0, 9)]), dark)
		draw_polyline(PackedVector2Array([root + Vector2(0, -6), bend + Vector2(-side * 4, -6), tip]), stone_color.lightened(0.25), 2.0)


## A jaw full of stone teeth, with the glow inside showing when it opens.
func _jaw(head: Vector2, water: Color) -> void:
	var open := jaw * 17.0
	var middle := head + Vector2(facing * 5.0, 13)
	if open > 1.5:
		draw_rect(Rect2(middle.x - 17, middle.y - 4, 34, open + 6), Color(0.05, 0.02, 0.05))
		draw_circle(middle + Vector2(0, open * 0.45), minf(open * 0.7, 11.0), Color(water, 0.75))
	_rock(middle + Vector2(0, open + 7), Vector2(44, 17), 21, 0.8)
	for i in 5:
		var x := (i - 2) * 7.5
		var low := middle + Vector2(x, open + 2)
		draw_colored_polygon(PackedVector2Array([low + Vector2(-3.4, 1), low + Vector2(0, -8), low + Vector2(3.4, 1)]), Color(0.82, 0.8, 0.76))


## Jagged spikes of rock on its back and shoulders.
func _spikes(chest: Vector2) -> void:
	for spike in [[-50.0, -20.0, -80.0, -60.0], [-32.0, -26.0, -46.0, -76.0], [32.0, -26.0, 46.0, -76.0], [50.0, -20.0, 80.0, -60.0]]:
		var root := chest + Vector2(spike[0], spike[1])
		var tip := chest + Vector2(spike[2], spike[3])
		var side := (tip - root).normalized().orthogonal() * 12.0
		draw_colored_polygon(PackedVector2Array([root + side, tip, root - side]), stone_color.darkened(0.5).lerp(Color.WHITE, flash))
		draw_colored_polygon(PackedVector2Array([root + side * 0.6, tip.lerp(root, 0.1), root - side * 0.1]), stone_color.lightened(0.08).lerp(Color.WHITE, flash))


## An arm bends at the elbow between the shoulder and wherever the fist is.
func _arm(side: float, chest: Vector2, water: Color) -> void:
	var shoulder := chest + Vector2(side * 48.0, -18)
	var fist: Vector2 = fists[side]
	var elbow := shoulder.lerp(fist, 0.5) + Vector2(side * 8.0, 5.0)
	if crumble < 0.1:
		draw_polyline(PackedVector2Array([shoulder, elbow, fist]), water.darkened(0.25), 12.0)
	_rock(elbow, Vector2(27, 26), 30 + int(side), 0.88)
	_rock(shoulder, Vector2(40, 34), 40 + int(side), 1.06)
	_rock(fist, Vector2(46, 41), 50 + int(side), 1.0)
	if crumble < 0.1:
		# Claws of sharp stone
		for i in 3:
			var root := fist + Vector2(side * 10.0 + (i - 1) * 11.0, 13)
			draw_colored_polygon(PackedVector2Array([root + Vector2(-5, 0), root + Vector2(side * 3.0, 15), root + Vector2(5, 0)]), stone_color.darkened(0.45).lerp(Color.WHITE, flash))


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
	var stone := Color(stone_color.r * bright, stone_color.g * bright, stone_color.b * bright)
	draw_colored_polygon(edge, stone.darkened(0.5).lerp(Color.WHITE, flash))
	draw_colored_polygon(face, stone.lerp(Color.WHITE, flash))
	draw_colored_polygon(top, stone.lightened(0.2).lerp(Color.WHITE, flash))
	# Chips, a crack and a shiny edge on every stone
	for i in 3:
		var chip := middle + Vector2(dice.randf_range(-0.3, 0.3) * size.x, dice.randf_range(-0.05, 0.32) * size.y).rotated(turn)
		draw_circle(chip, size.y * 0.045, stone.darkened(0.3).lerp(Color.WHITE, flash))
	var crack := PackedVector2Array()
	for i in 4:
		crack.append(middle + Vector2((0.1 + i * 0.09) * size.x, (-0.22 + i * 0.14 + (i % 2) * 0.06) * size.y).rotated(turn))
	draw_polyline(crack, stone.darkened(0.55), 1.8)
	draw_polyline(PackedVector2Array([top[6], top[7], top[8]]), stone.lightened(0.5), 1.8)
	if looks % 2 == 0:
		var moss := middle + Vector2(-size.x * 0.22, -size.y * 0.36).rotated(turn)
		for i in 3:
			var tuft := moss + Vector2(i * size.x * 0.12, (i % 2) * 3.0)
			draw_circle(tuft, size.y * 0.1, Color(0.22, 0.42, 0.33).lerp(Color.WHITE, flash))
			draw_line(tuft, tuft + Vector2(0, size.y * (0.16 + i * 0.05)), Color(0.24, 0.46, 0.36), 2.0)
			draw_circle(tuft - Vector2(1, 2), size.y * 0.05, Color(0.5, 0.75, 0.52))
