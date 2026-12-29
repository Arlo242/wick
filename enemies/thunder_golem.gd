extends "res://enemies/old_puddle.gd"
## The Thunder Golem on the mountain. It moves and punches like the Golem of
## Stone, but it also has two tricks of its own:
##   call   - lifts its fists and calls lightning down. Watch the ground: each
##            bolt lights up the spot first, so keep moving
##   charge - crouches in a cloud of sparks, then rushes across the room

const Bolt := preload("res://enemies/bolt.gd")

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
		_brace(hurry)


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


func _draw() -> void:
	super()
	if crumble > 0.1 or state in ["asleep", "stunned"]:
		return
	# Little sparks jump around it, and more of them before an attack
	var spark_color := angry_color if _is_angry() else calm_color
	var many := 7 if state in ["call", "brace", "charge", "roar"] else 2
	var dice := RandomNumberGenerator.new()
	dice.seed = int(time * 14.0)
	for i in many:
		var from := Vector2(dice.randf_range(-80, 80), dice.randf_range(-150, -10))
		var line := PackedVector2Array([from])
		for j in 3:
			from += Vector2(dice.randf_range(-20, 20), dice.randf_range(-18, 18))
			line.append(from)
		draw_polyline(line, spark_color.lightened(0.4), 2.0)
