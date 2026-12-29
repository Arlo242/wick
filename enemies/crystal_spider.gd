extends CharacterBody2D
## A spider made entirely of crystal. It crawls over floors, walls and ceilings, and
## goes around corners. When Wick comes close its eyes turn red. Then it
## pounces if it is on the ground, or shoots if it is on a wall or ceiling.
## Wick can hit the shots back.
## Hit one off a wall and it lands on its back, and can't hurt Wick for a bit.

@export_enum("floor", "left wall", "right wall", "ceiling") var clings_to := "floor"
@export var health := 3
@export var embers_per_hit := 1
## Wax beads dropped when beaten. The smith takes these as money.
@export var beads := 5
@export var speed := 80.0
## How far it wanders from where it starts, in both directions.
@export var patrol := 120.0
@export var sees_from := 340.0
@export var seconds_between_pounces := 1.8
@export var seconds_between_shots := 2.2
@export var shot_speed := 330.0

const Shot := preload("res://enemies/crystal_shot.gd")
const GRAVITY := 1900.0
const AWAY := {"floor": Vector2.UP, "left wall": Vector2.RIGHT, "right wall": Vector2.LEFT, "ceiling": Vector2.DOWN}

var dead := false
var harmless := false       # true while it lies on its back
var state := "crawl"        # crawl, crouch, aim, fall, rest, dazed
var state_left := 0.0
var away := Vector2.UP      # points away from the surface it is on
var facing := -1.0          # 1 is clockwise around whatever it crawls on
var wandered := 0.0
var attack_wait := 0.8
var nothing_below := 0     # for how many steps in a row
var was_hit := false        # it is falling because Wick hit it
var home := Vector2.ZERO
var slide := Vector2.ZERO   # makes going around a corner look smooth
var flash := 0.0
var time := 0.0
var steps := 0.0
var squash := 0.0


func _ready() -> void:
	add_to_group("zappable")
	add_to_group("crystal_spiders")
	time = position.x
	home = position
	away = AWAY[clings_to]
	rotation = away.angle() + PI / 2.0


func _physics_process(delta: float) -> void:
	if dead:
		return
	state_left -= delta
	attack_wait -= delta
	var player := get_tree().get_first_node_in_group("player")
	match state:
		"crawl":
			_crawl(player, delta)
		"crouch":
			if state_left <= 0.0:
				_pounce(player)
		"aim":
			if state_left <= 0.0:
				_shoot(player)
		"fall":
			_fall(delta)
		"rest", "dazed":
			if state_left <= 0.0:
				harmless = false
				state = "crawl"
	rotation = lerp_angle(rotation, away.angle() + PI / 2.0, 1.0 - exp(-14.0 * delta))


func _start(new_state: String, seconds: float) -> void:
	state = new_state
	state_left = seconds


func _crawl(player: Node2D, delta: float) -> void:
	var on_floor := away.y < -0.5
	var way: Vector2 = player.global_position + Vector2(0, -25) - global_position if player else Vector2(9999, 0)
	var sees: bool = way.length() < (sees_from if on_floor else sees_from * 1.35) and not player.frozen and not player.dead and _can_see(player)
	if sees and attack_wait <= 0.0 and (not on_floor or _can_pounce(way)):
		_start("crouch" if on_floor else "aim", 0.5 if on_floor else 0.6)
		Sfx.play("chime2")
		return
	var chasing := sees and on_floor and absf(way.y) < 120.0
	if chasing:
		if absf(way.x) < 70.0:
			return  # close enough: it waits for its next pounce
		facing = signf(way.x)
	elif wandered * facing > patrol:
		facing = -facing
	var along := away.rotated(PI / 2.0) * facing
	# A wall in front: climb onto it
	var wall := _ray(global_position + away * 14.0, along * 26.0)
	if wall:
		if chasing:
			return
		_turn_onto(wall)
	else:
		var ahead := _ray(global_position + away * 10.0 + along * 16.0, -away * 24.0)
		if ahead:
			nothing_below = 0
			global_position += along * speed * delta
			var under := _ray(global_position + away * 10.0, -away * 24.0)
			if under:
				global_position = under.position
		else:
			# The surface ends here: go around the edge
			var side := _ray(global_position - away * 8.0 + along * 22.0, -along * 44.0)
			if chasing:
				return
			if side:
				_turn_onto(side)
			else:
				# What it stood on is gone. It waits a moment to be sure, because
				# the walls aren't there yet when a room has only just loaded
				nothing_below += 1
				if nothing_below > 5:
					_let_go(Vector2.ZERO)
				return
	wandered += facing * speed * delta
	steps += speed * delta * 0.16


func _turn_onto(hit: Dictionary) -> void:
	var before := global_position
	away = hit.normal
	global_position = hit.position + away.rotated(PI / 2.0) * facing * 14.0
	slide += before - global_position


## It only jumps where there is ground to land on.
func _can_pounce(way: Vector2) -> bool:
	return not _ray(global_position + way + Vector2(0, -10), Vector2(0, 330)).is_empty()


func _pounce(player: Node2D) -> void:
	attack_wait = seconds_between_pounces
	if player == null:
		_start("rest", 0.3)
		return
	var way: Vector2 = player.global_position + Vector2(0, -10) - global_position
	Sfx.play("jump")
	var flight := 0.55
	_let_go(Vector2(clampf(way.x / flight, -430.0, 430.0), clampf(way.y / flight - GRAVITY * flight * 0.5, -620.0, 200.0)))


func _shoot(player: Node2D) -> void:
	attack_wait = seconds_between_shots
	_start("rest", 0.4)
	if player == null:
		return
	var shot := Area2D.new()
	shot.set_script(Shot)
	shot.position = position + away * 24.0
	shot.velocity = (player.position + Vector2(0, -25) - shot.position).normalized() * shot_speed
	get_parent().add_child(shot)
	squash = 1.0
	Sfx.play("zap")


func _let_go(push: Vector2) -> void:
	# Starts a little off the surface, so it doesn't get stuck on it
	global_position += away * (30.0 if away.y > -0.5 else 2.0)
	velocity = push
	if push.x != 0.0:
		facing = signf(push.x)
	away = Vector2.UP
	_start("fall", 0.0)


func _fall(delta: float) -> void:
	velocity.y = minf(velocity.y + GRAVITY * delta, 900.0)
	move_and_slide()
	if is_on_floor():
		Sfx.play("clink")
		squash = 1.0
		velocity = Vector2.ZERO
		wandered = 0.0
		harmless = was_hit
		_start("dazed" if was_hit else "rest", 1.1 if was_hit else 0.6)
		was_hit = false
	elif global_position.y > get_parent().room_size.y + 80.0:
		if was_hit:
			_break_apart()
		else:
			global_position = home
			away = AWAY[clings_to]
			wandered = 0.0
			_start("crawl", 0.0)


func take_hit(damage: int, direction: Vector2) -> void:
	if dead:
		return
	health -= damage
	flash = 1.0
	Sfx.play("hit")
	if health <= 0:
		_break_apart()
		return
	if state == "dazed":
		return
	was_hit = away.y > -0.5 or state == "fall"  # knocked off a wall or out of the air
	attack_wait = maxf(attack_wait, 0.7)
	_let_go(Vector2(direction.x * 210.0, -150.0 if away.y < -0.5 else 0.0))


func _break_apart() -> void:
	dead = true
	collision_layer = 0
	get_tree().call_group("main", "enemy_beaten", self)
	Sfx.play("splat")
	Sfx.play("chime1")
	var tween := create_tween().set_parallel()
	tween.tween_property(self, "scale", Vector2(1.6, 0.15), 0.2)
	tween.tween_property(self, "modulate:a", 0.0, 0.45)
	tween.chain().tween_callback(queue_free)


func _ray(from: Vector2, way: Vector2) -> Dictionary:
	return get_world_2d().direct_space_state.intersect_ray(PhysicsRayQueryParameters2D.create(from, from + way, 1))


func _can_see(player: Node2D) -> bool:
	var from := global_position + away * 16.0
	return _ray(from, player.global_position + Vector2(0, -25) - from).is_empty()


func _process(delta: float) -> void:
	time += delta
	flash = maxf(flash - delta * 6.0, 0.0)
	squash = maxf(squash - delta * 6.0, 0.0)
	slide = slide.lerp(Vector2.ZERO, 1.0 - exp(-14.0 * delta))
	queue_redraw()


func _draw() -> void:
	var offset := slide.rotated(-rotation)
	var angry := state in ["crouch", "aim"]
	var crouch := 9.0 if angry else squash * 9.0
	var shiver := sin(time * 60.0) * 1.5 if angry else 0.0
	var on_back := state == "dazed"
	# Drawn facing right, then flipped. On its back, it is turned upside down
	draw_set_transform(offset + Vector2(shiver, -26.0 if on_back else 0.0), 0.0, Vector2(facing, -1.0 if on_back else 1.0))
	var ice := Color(0.2, 0.62, 0.86).lerp(Color.WHITE, flash)
	var violet := Color(0.42, 0.27, 0.8).lerp(Color.WHITE, flash)
	var pink := Color(0.88, 0.32, 0.7).lerp(Color.WHITE, flash)
	if state == "aim":
		# The next shot grows above its back
		var grown := 1.0 - clampf(state_left / 0.6, 0.0, 1.0)
		draw_circle(Vector2(0, -34), 5.0 + grown * 11.0, Color(ice, 0.25))
		draw_circle(Vector2(0, -34), 2.0 + grown * 5.0, Color(0.85, 1.0, 1.0))
	var body := Vector2(0, -18 + crouch + sin(time * 3.0) * 0.8)
	var flying := state == "fall"
	# A soft shine all around it
	draw_circle(body, 30.0, Color(ice, 0.07 + 0.03 * sin(time * 2.0)))
	# Four legs on the far side, then the body, then four on the near side
	for near in [false, true]:
		for i in 4:
			var spread := -1.5 + i
			var step := sin(steps + i * PI * 0.5 + (PI if near else 0.0) * 0.5) * 5.0
			if on_back:
				step = sin(time * 22.0 + i * 1.7) * 5.0
			var hip := body + Vector2(spread * 6.0 + 3.0, 3.0)
			var foot := Vector2(spread * 23.0 + step + (3.0 if near else -3.0), -maxf(sin(steps + i * PI * 0.5), 0.0) * 3.0)
			if flying:
				foot = Vector2(spread * 13.0, -3.0 - absf(spread) * 5.0)
			var knee := Vector2(lerpf(hip.x, foot.x, 0.72), body.y - 13.0 + absf(spread) * 2.0 + crouch * 0.3)
			var color := violet if near else violet.darkened(0.5)
			_shard(hip, knee, 2.4, color, false)
			_shard(knee + (knee - foot).normalized() * 4.0, foot, 2.8, ice if near else ice.darkened(0.55), false)
		if near:
			continue
		# Spikes growing out of its back
		for spike in [[-27.0, -8.0, 5.5, violet.darkened(0.2)], [-20.0, -23.0, 6.0, ice.darkened(0.25)], [-6.0, -25.0, 5.5, pink], [-13.0, -21.0, 7.0, ice]]:
			_shard(body + Vector2(-9, 3), body + Vector2(spike[0], spike[1]), spike[2], spike[3])
		_gem(body + Vector2(-9, 1), Vector2(13, 11), 7, 0.3, violet)
		_gem(body + Vector2(6, 1), Vector2(9, 8), 6, 0.0, ice.darkened(0.12))
	# A cut gem for a head, with four eyes and two little fangs
	var head := body + Vector2(14, 1)
	for x in [2.0, 7.0]:
		_shard(head + Vector2(x, 4), head + Vector2(x + 1, 13), 2.2, pink)
	_gem(head, Vector2(9.5, 8.5), 6, 0.5, ice)
	var eyes := Color(1.0, 0.2, 0.28) if angry or flying and not was_hit else Color(1, 1, 1)
	for eye in [[4.5, -1.5, 2.8], [-1.5, -2.5, 2.3], [2.0, -6.5, 1.6], [6.5, -5.5, 1.6]]:
		var spot: Vector2 = head + Vector2(eye[0], eye[1])
		if on_back:
			draw_line(spot + Vector2(-2, -2), spot + Vector2(2, 2), Color(0.1, 0.1, 0.3), 1.5)
			draw_line(spot + Vector2(-2, 2), spot + Vector2(2, -2), Color(0.1, 0.1, 0.3), 1.5)
		else:
			draw_circle(spot, eye[2] + 1.3, Color(0.1, 0.1, 0.3))
			draw_circle(spot, eye[2], eyes)
	# A twinkle that comes and goes
	var twinkle := maxf(sin(time * 1.7), 0.0) ** 8 * 7.0
	if twinkle > 0.5:
		var at := body + Vector2(-13, -6)
		draw_line(at - Vector2(twinkle, 0), at + Vector2(twinkle, 0), Color.WHITE, 1.5)
		draw_line(at - Vector2(0, twinkle), at + Vector2(0, twinkle), Color.WHITE, 1.5)
	draw_set_transform(Vector2.ZERO)


## A long, pointed crystal with a light side and a dark side.
func _shard(from: Vector2, to: Vector2, wide: float, color: Color, shiny := true) -> void:
	var side := (to - from).normalized().orthogonal() * wide
	if side.y > 0.0:
		side = -side  # the light side is always on top
	var middle := from.lerp(to, 0.35)
	draw_colored_polygon(PackedVector2Array([from, middle + side, to]), color.lightened(0.35))
	draw_colored_polygon(PackedVector2Array([from, middle - side, to]), color.darkened(0.25))
	if shiny:
		draw_line(from, to, color.lightened(0.5), 1.0)


## A cut gem: flat faces around a small one in the middle, brighter near the top.
func _gem(middle: Vector2, size: Vector2, sides: int, turn: float, color: Color) -> void:
	var rim := PackedVector2Array()
	var table := PackedVector2Array()
	for i in sides:
		var way := Vector2.from_angle(turn + TAU * i / sides)
		rim.append(middle + way * size)
		table.append(middle + way * size * 0.48 + Vector2(-0.5, -1.5))
	for i in sides:
		var next := (i + 1) % sides
		var up := -((rim[i] + rim[next]) * 0.5 - middle).normalized().dot(Vector2(0.35, 0.94))
		var face := color.lightened(up * 0.5) if up > 0.0 else color.darkened(-up * 0.5)
		draw_colored_polygon(PackedVector2Array([rim[i], rim[next], table[next], table[i]]), face)
		draw_line(rim[i], table[i], color.lightened(0.3), 0.8)
	draw_colored_polygon(table, color.lightened(0.3))
	rim.append(rim[0])
	table.append(table[0])
	draw_polyline(rim, color.darkened(0.45), 1.5)
	draw_polyline(table, color.lightened(0.5), 0.8)
