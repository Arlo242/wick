extends "res://enemies/old_puddle.gd"
## The Thunder Golem on the mountain. It moves and punches like the Golem of
## Stone, but it also has two tricks of its own:
##   call   - lifts its fists and calls lightning down. Watch the ground: each
##            bolt lights up the spot first, so keep moving
##   charge - crouches in a cloud of sparks, then rushes across the room

const Bolt := preload("res://enemies/bolt.gd")

@export var charge_speed := 760.0

var bolts_left := 0


func _ready() -> void:
	stone_color = Color(0.29, 0.27, 0.42)
	calm_color = Color(1.0, 0.9, 0.35)
	angry_color = Color(0.75, 0.5, 1.0)
	wave_color = Color(1.0, 0.85, 0.3)
	super()


func _good_attacks(distance: float) -> Array:
	if distance < 210.0:
		return ["punch", "punch", "pound", "call"]
	return ["call", "charge", "pound"] if not _is_angry() else ["call", "charge", "leap", "roar"]


func _other_attack(attack: String, hurry: float) -> void:
	if attack == "call":
		bolts_left = 5 if _is_angry() else 3
		_start("call", 0.6 * hurry)
	elif attack == "charge":
		Sfx.play("zap")
		_start("spark", 0.75 * hurry)


func _other_state(player: Node2D, delta: float, hurry: float, time_up: bool) -> void:
	match state:
		"call":
			velocity.x = 0.0
			if time_up:
				_call_bolt(player.global_position.x)
				bolts_left -= 1
				if bolts_left > 0:
					_start("call", 0.5 * hurry)
				else:
					_start("call_out", 1.1 * hurry)
		"spark":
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
			velocity.x = move_toward(velocity.x, 0.0, 900.0 * delta)


## Its roar brings lightning instead of rocks.
func _shake_things_loose() -> void:
	var player := get_tree().get_first_node_in_group("player")
	for x in [-260.0, 0.0, 260.0]:
		_call_bolt(player.global_position.x + x)


func _call_bolt(x: float) -> void:
	var bolt := Node2D.new()
	bolt.set_script(Bolt)
	bolt.position = Vector2(clampf(x, 80.0, 1420.0), position.y)
	bolt.color = angry_color if _is_angry() else calm_color
	get_parent().add_child(bolt)


func _other_pose(front: Vector2, back: Vector2) -> Dictionary:
	match state:
		"call", "call_out":
			return {"front": Vector2(facing * 44.0, -172), "back": Vector2(-facing * 44.0, -172), "lean": sin(time * 30.0) * 2.0, "crouch": 0.0, "quick": 9.0}
		"spark":
			return {"front": Vector2(facing * 40.0, -20), "back": Vector2(-facing * 84.0, -50), "lean": facing * 14.0 + sin(time * 45.0) * 3.0, "crouch": 1.0, "quick": 9.0}
		"charge":
			return {"front": Vector2(facing * 84.0, -84), "back": Vector2(facing * 60.0, -40), "lean": facing * 34.0, "crouch": 0.6, "quick": 16.0}
	return {}


func _draw() -> void:
	super()
	if crumble > 0.1 or state in ["asleep", "stunned"]:
		return
	# Little sparks jump around it, and more of them before an attack
	var spark_color := angry_color if _is_angry() else calm_color
	var many := 7 if state in ["call", "spark", "charge", "roar"] else 2
	var dice := RandomNumberGenerator.new()
	dice.seed = int(time * 14.0)
	for i in many:
		var from := Vector2(dice.randf_range(-80, 80), dice.randf_range(-150, -10))
		var line := PackedVector2Array([from])
		for j in 3:
			from += Vector2(dice.randf_range(-20, 20), dice.randf_range(-18, 18))
			line.append(from)
		draw_polyline(line, spark_color.lightened(0.4), 2.0)
