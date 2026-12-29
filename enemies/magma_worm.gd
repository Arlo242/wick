extends CharacterBody2D
## The Magma Worm, a boss that lives under the lava. It bubbles, then:
##   spit - rises out of a pool and spits fireballs
##   bite - rears up, then slams its head down where Wick stands, and gets
##          stuck there for a moment. Hit it then!
##   arc  - leaps from one pool to another over the middle. Below half health
##          it leaps back again, and drops fireballs on the way
## Enough hits stun it, and its head drops to the ground.

const Paint := preload("res://enemies/paint.gd")
const Splash := preload("res://enemies/splash.gd")
const PARTS := 14

@export var max_health := 60
@export var embers_per_hit := 1
@export var beads := 50
@export var boss_name := "Magma Worm"
## The middles of the lava pools, from left to right.
@export var pools: PackedFloat32Array = [555.0, 1005.0]
@export var ground_y := 660.0
@export var lava_y := 760.0
@export var room_width := 1560.0
@export var hits_to_stun := 15
@export var stun_seconds := 2.4
## The fight starts when Wick has come this far into the room.
@export var wakes_at_x := 300.0

var health := 60
var dead := false
var harmless := true
var state := "asleep"
var state_left := 0.0
var last_attack := ""
var pool := 0               # which pool it comes out of
var target := Vector2.ZERO  # where the bite lands
var arc_time := 0.0
var arcs_left := 0
var spits_left := 0
var stun_damage := 0
var jaw := 0.0
var facing := -1.0
var flash := 0.0
var time := 0.0
var parts: Array[Vector2] = []
var shapes: Array[CollisionShape2D] = []


func _ready() -> void:
	add_to_group("zappable")
	z_index = -1  # behind the lava and the ground
	health = max_health
	var main := get_tree().get_first_node_in_group("main")
	if main and main.is_finished("boss"):
		queue_free()
		return
	position = Vector2(pools[0], lava_y + 190.0)
	for i in PARTS:
		var shape_node := CollisionShape2D.new()
		shape_node.shape = CircleShape2D.new()
		shape_node.shape.radius = _width(i) - 5.0
		add_child(shape_node)
		shapes.append(shape_node)
		parts.append(position)
	_change("asleep", 0.0)


func _angry() -> bool:
	return health <= max_health * 0.5


func _change(to: String, seconds: float) -> void:
	state = to
	state_left = seconds
	harmless = state in ["asleep", "under", "stuck", "stunned", "sink"]
	collision_layer = 0 if state in ["asleep", "under"] or dead else 4


func _physics_process(delta: float) -> void:
	var player := get_tree().get_first_node_in_group("player")
	if player == null or dead or parts.is_empty():
		return
	state_left -= delta
	var done := state_left <= 0.0
	var hurry := 0.72 if _angry() else 1.0
	var wick: Vector2 = player.global_position
	var up := Vector2(pools[pool], ground_y - 190.0)
	var down := Vector2(pools[pool], lava_y + 190.0)
	match state:
		"asleep":
			if wick.x > wakes_at_x and not player.frozen:
				_start_fight()
		"under":
			position = down
			if int(time * 60.0) % 6 == 0:
				get_tree().call_group("main", "add_shake", 1.2)
			if done:
				Sfx.play("splash")
				if last_attack == "arc":
					arc_time = 0.0
					_change("arc", 99.0)
				else:
					_change("rise", 0.42)
		"rise":
			position = position.lerp(up, 1.0 - exp(-11.0 * delta))
			_look_at(wick)
			if done and last_attack == "bite":
				target = Vector2(_reach(wick.x), ground_y - 24.0)
				Sfx.play("breath")
				_change("rear", 0.6 * hurry)
			elif done:
				spits_left = 5 if _angry() else 3
				_change("spit", 0.45 * hurry)
		"spit":
			_look_at(wick)
			position = position.lerp(up + Vector2(-facing * 14.0, sin(time * 5.0) * 8.0), 1.0 - exp(-8.0 * delta))
			if done and spits_left > 0:
				spits_left -= 1
				_spit(wick)
				_change("spit", 0.36 * hurry)
			elif done:
				_change("rest", 1.1 * hurry)
		"rear":
			# Follows Wick until just before it strikes
			if state_left > 0.2:
				target.x = _reach(wick.x)
				_look_at(target)
			position = position.lerp(up + Vector2(-facing * 70.0, -50.0), 1.0 - exp(-8.0 * delta))
			if done:
				Sfx.play("swing")
				_change("strike", 0.16)
		"strike":
			position = position.move_toward(target, 3200.0 * delta)
			if position.distance_to(target) < 4.0:
				Sfx.play("thud")
				get_tree().call_group("main", "add_shake", 11.0)
				_change("stuck", 1.25 * hurry)
		"stuck", "stunned":
			var low := Vector2(_reach(position.x), ground_y - 24.0)
			position = position.lerp(low, 1.0 - exp(-9.0 * delta))
			if done:
				_change("sink", 0.5)
		"rest":
			position = position.lerp(up + Vector2(0, 20.0 + sin(time * 3.0) * 8.0), 1.0 - exp(-6.0 * delta))
			if done:
				_change("sink", 0.5)
		"sink":
			position = position.lerp(down, 1.0 - exp(-7.0 * delta))
			if done:
				_go_under(player)
		"arc":
			var before := arc_time
			arc_time += delta / (1.15 if _angry() else 1.35)
			position = _on_arc(arc_time)
			facing = signf(pools[1 - pool] - pools[pool])
			if _angry():
				for moment in [0.35, 0.5, 0.65]:
					if before < moment and arc_time >= moment:
						_throw(position, Vector2(randf_range(-160.0, 160.0), -120.0))
			if before < 0.86 and arc_time >= 0.86:
				Sfx.play("splash")
			if arc_time > 1.75:
				pool = 1 - pool
				if arcs_left > 0:
					arcs_left -= 1
					arc_time = 0.0
					Sfx.play("splash")
				else:
					_go_under(player)
	_place_parts(player)


func _start_fight() -> void:
	get_tree().call_group("gates", "close_up")
	get_tree().call_group("hud", "show_title", boss_name)
	Music.play("boss")
	Sfx.play("roar")
	get_tree().call_group("main", "add_shake", 10.0)
	_show_health()
	last_attack = "spit"
	pool = 1
	_change("under", 1.6)


func _go_under(player: Node2D) -> void:
	var choices := ["bite", "bite", "spit", "arc"]
	if last_attack != "bite":
		choices = ["bite", "bite", "spit", "arc"].filter(func(one: String) -> bool: return one != last_attack)
	last_attack = choices.pick_random()
	arcs_left = 1 if _angry() else 0
	# It bites from the pool closest to Wick, and spits from the other one
	var near := 0 if absf(player.global_position.x - pools[0]) < absf(player.global_position.x - pools[1]) else 1
	pool = near if last_attack == "bite" else 1 - near if last_attack == "spit" else randi() % 2
	position = Vector2(pools[pool], lava_y + 190.0)
	_change("under", 0.75 if _angry() else 1.05)


## How far its head can go. It never strikes down into the lava.
func _reach(x: float) -> float:
	x = clampf(x, maxf(pools[pool] - 430.0, 70.0), minf(pools[pool] + 430.0, room_width - 70.0))
	for middle in pools:
		if absf(x - middle) < 125.0:
			x = middle + (125.0 if x > middle or x == middle and facing > 0.0 else -125.0)
	return x


func _look_at(spot: Vector2) -> void:
	if absf(spot.x - position.x) > 8.0:
		facing = signf(spot.x - position.x)


## A jump from one pool to the other. 0 is the start and 1 is the landing,
## and before and after that it is under the lava.
func _on_arc(t: float) -> Vector2:
	var high := ground_y - 300.0
	return Vector2(lerpf(pools[pool], pools[1 - pool], t), lava_y - 4.0 * t * (1.0 - t) * (lava_y - high))


func _place_parts(player: Node2D) -> void:
	var foot := Vector2(pools[pool], lava_y + 60.0)
	for i in PARTS:
		if state == "arc":
			parts[i] = _on_arc(arc_time - i * 0.048)
		else:
			# The neck bends up out of the pool and over to the head
			var t := 1.0 - i / float(PARTS - 1)
			var bend := Vector2(lerpf(foot.x, position.x, 0.2), minf(position.y - 90.0, ground_y - 150.0))
			if state in ["sink", "under", "asleep"]:
				bend = foot.lerp(position, 0.5)
			parts[i] = foot.lerp(bend, t).lerp(bend.lerp(position, t), t)
		shapes[i].position = parts[i] - position
		shapes[i].set_deferred("disabled", parts[i].y > lava_y + 10.0 or state == "strike" and i > 3)
	if harmless or player.safe_left > 0.0:
		return
	# Fast parts could slip past between two frames, so check by distance too
	# A bite only hurts near its head, so Wick can duck under the neck
	for i in 4 if state == "strike" else PARTS:
		if parts[i].distance_to(player.global_position + Vector2(0, -25)) < _width(i) + 9.0:
			player.hurt_from(parts[i].x)
			return


func _width(i: int) -> float:
	return 40.0 if i == 0 else 33.0 - i * 1.0


func _spit(wick: Vector2) -> void:
	jaw = 1.0
	Sfx.play("flare")
	var from := position + Vector2(facing * 34.0, 0)
	# An arc that lands near Wick after one second
	var way := wick + Vector2(randf_range(-110.0, 110.0), -10.0) - from
	_throw(from, Vector2(way.x, way.y - 550.0))


func _throw(from: Vector2, speed: Vector2) -> void:
	var ball := Node2D.new()
	ball.set_script(Splash)
	ball.kind = "rock"
	ball.look = "fireball"
	ball.velocity = speed
	ball.position = from
	get_parent().add_child(ball)


func take_hit(damage: int, _direction: Vector2) -> void:
	if dead or state in ["asleep", "under"]:
		return
	health -= damage
	flash = 1.0
	Sfx.play("hit")
	_show_health()
	if health <= 0:
		_beaten()
		return
	if state in ["stunned", "arc", "sink"]:
		return
	stun_damage += damage
	if stun_damage >= hits_to_stun:
		stun_damage = 0
		Sfx.play("thud")
		get_tree().call_group("main", "add_shake", 10.0)
		get_tree().call_group("main", "hit_pause", 0.12)
		_change("stunned", stun_seconds)


func _show_health() -> void:
	get_tree().call_group("hud", "show_boss", boss_name, maxf(float(health) / max_health, 0.0))


func _beaten() -> void:
	dead = true
	collision_layer = 0
	Sfx.play("splat")
	Sfx.play("roar")
	get_tree().call_group("main", "enemy_beaten", self)
	get_tree().call_group("main", "add_shake", 14.0)
	Music.play(get_parent().theme)
	get_tree().call_group("main", "finish", "boss")
	var tween := create_tween().set_parallel()
	tween.tween_property(self, "modulate", Color(0.35, 0.3, 0.33, 0.0), 1.8).set_ease(Tween.EASE_IN)
	tween.tween_method(func(fall: float) -> void:
		for i in PARTS:
			parts[i].y += fall, 0.0, 7.0, 1.8)
	tween.chain().tween_callback(queue_free)


func _process(delta: float) -> void:
	time += delta
	flash = maxf(flash - delta * 6.0, 0.0)
	var wide := 0.75 if state in ["rear", "strike", "arc"] else 0.15
	jaw = move_toward(jaw, wide, delta * 5.0)
	queue_redraw()


func _draw() -> void:
	if parts.is_empty() or state == "asleep":
		return
	# Bubbles tell which pool it comes out of
	if state == "under":
		for i in 7:
			var pop := fmod(time * 2.2 + i * 0.37, 1.0)
			var at := Vector2(pools[pool] + sin(i * 2.4) * 55.0, lava_y + 4.0 - pop * 60.0) - position
			draw_circle(at, 9.0 * (1.0 - pop) + 2.0, Color(1.0, 0.78, 0.3, 1.0 - pop))
		return
	var hot := Color(1.0, 0.86, 0.4) if _angry() else Color(1.0, 0.55, 0.16)
	var rock := Color(0.27, 0.14, 0.17).lerp(Color.WHITE, flash * 0.7)
	for i in range(PARTS - 1, 0, -1):
		var at := parts[i] - position
		var wide := _width(i)
		var along := (parts[i - 1] - parts[i]).normalized()
		var side := along.orthogonal()
		var back := side if side.y < 0.0 else -side
		# Molten flesh shows between two plates of rock
		Paint.ball(self, at + along * 9.0, Vector2(wide - 3.0, wide - 3.0), hot)
		# Little legs, like a centipede has
		for way in [-1.0, 1.0]:
			var root: Vector2 = at + side * way * (wide - 6.0)
			Paint.spike(self, root, root + side * way * 13.0 - along * (6.0 + 5.0 * sin(time * 9.0 + i * 0.9)), 3.6, rock.lightened(0.08), 0.25 * way)
		Paint.spike(self, at + back * (wide - 7.0), at + back * (wide + 17.0) - along * 12.0, 7.0, rock.lightened(0.12), 0.12)
		Paint.stone(self, at, Vector2(wide * 1.7, wide * 2.12), along.angle(), 400 + i, rock)
		# Cracks that glow and fade
		var glow := Color(hot, 0.5 + 0.4 * sin(time * 4.0 + i))
		draw_polyline(PackedVector2Array([at - side * wide * 0.7 - along * 4.0, at - side * wide * 0.3 + along * 3.0, at - side * wide * 0.05 - along * 4.0, at + side * wide * 0.35 + along * 4.0, at + side * wide * 0.65]), glow, 2.2, true)
		draw_line(at - side * wide * 0.05 - along * 4.0, at - side * wide * 0.2 - along * 13.0, glow, 1.6, true)
	_draw_head(hot, rock)


func _draw_head(hot: Color, rock: Color) -> void:
	var way := Vector2(facing, 0.0)
	if state == "arc":
		way = (parts[0] - parts[1]).normalized()
	elif state in ["strike", "stuck", "stunned"]:
		way = Vector2(facing, 0.9).normalized()
	var turn := way.angle() if facing > 0.0 else way.angle() - PI
	draw_set_transform(Vector2.ZERO, turn, Vector2(facing, 1.0))
	# Jaws open around a glowing throat full of teeth
	var gape := 0.12 + jaw * 0.55
	Paint.ball(self, Vector2(6, 2), Vector2(31, 31), hot)
	Paint.ball(self, Vector2(14, 2), Vector2(16, 7.0 + jaw * 14.0), Color(0.35, 0.05, 0.03))
	for i in 4:
		Paint.spike(self, Vector2(-30 + i * 12, -30), Vector2(-54 + i * 15, -64 + i * 6), 7.5 - i, rock.lightened(0.14), -0.18)
	for up in [1.0, -1.0]:
		var lip := Vector2.from_angle(up * gape)
		var out: Vector2 = -lip.orthogonal() * up
		var stone := rock if up < 0.0 else rock.darkened(0.2)
		# Two rows of teeth behind the jaw
		for i in 7:
			var root: Vector2 = lip * (15.0 + i * 6.6)
			Paint.spike(self, root, root - out * (15.0 if i % 2 else 9.0) - lip * 2.0, 3.2, Color(1.0, 0.9, 0.7), 0.1 * up)
		var plate := PackedVector2Array([Vector2(-36, up * 14), Vector2(-31, up * 30), Vector2(-16, up * 39), Vector2(12, up * 37) + lip * 6.0, lip * 44.0 + out * 17.0, lip * 64.0 + out * 6.0, lip * 61.0 - out * 3.0, lip * 34.0 - out, lip * 12.0, Vector2(-20, up * 3)])
		Paint.solid(self, plate, Vector2(-4, up * 21) + lip * 10.0, stone)
		plate.append(plate[0])
		draw_polyline(plate, rock.darkened(0.6), 1.8, true)
		# Rough stone on top, split by glowing cracks
		for i in 4:
			var at: Vector2 = Vector2(-22, up * 23).lerp(lip * 50.0 + out * 8.0, i / 3.2)
			Paint.stone(self, at, Vector2(24 - i * 3.0, 21 - i * 3.4), up * gape, 420 + i, stone.lightened(0.06))
			draw_line(at + Vector2(11 - i, -5), at + Vector2(9 - i, 6), Color(hot, 0.55 + 0.35 * sin(time * 5.0 + i)), 1.8, true)
	# An eye that glows
	if state == "stunned":
		for i in 3:
			var spot := Vector2(-4, -70) + Vector2(cos(time * 5.0 + i * TAU / 3.0) * 34.0, sin(time * 5.0 + i * TAU / 3.0) * 9.0)
			draw_circle(spot, 5.0, Color(1.0, 0.95, 0.6))
		draw_line(Vector2(4, -26), Vector2(18, -18), hot, 3.5)
		draw_line(Vector2(18, -26), Vector2(4, -18), hot, 3.5)
	else:
		draw_circle(Vector2(13, -22), 15.0, Color(hot, 0.16))
		Paint.eye(self, Vector2(13, -22), 8.0, Vector2(0.6, 0.3), Color(0.85, 0.16, 0.04), hot.lightened(0.35))
		Paint.tube(self, Paint.bend(Vector2(-2, -31), Vector2(12, -36), Vector2(28, -23), 6), [1.5, 3.6, 5.0, 5.4, 4.6, 3.0, 1.0], rock.darkened(0.15))
	draw_set_transform(Vector2.ZERO)
