extends "res://enemies/old_puddle.gd"
## The Ice Golem. Its own tricks:
##   call   - lifts its fists and shakes icicles off the roof. Snow trickles
##            down where one is about to fall
##   charge - crouches, then slides across the ice

@export var icicles := 4


func _ready() -> void:
	stone_color = Color(0.42, 0.6, 0.78)
	calm_color = Color(0.75, 0.97, 1.0)
	angry_color = Color(0.45, 0.55, 1.0)
	wave_color = Color(0.7, 0.92, 1.0)
	super()


func _good_attacks(distance: float) -> Array:
	if distance < 210.0:
		return ["punch", "punch", "pound", "call"]
	return ["call", "charge", "pound"] if not _is_angry() else ["call", "charge", "charge", "leap"]


func _other_attack(attack: String, hurry: float) -> void:
	if attack == "call":
		_start("call", 0.6 * hurry)
	elif attack == "charge":
		_brace(hurry)


func _other_state(_player: Node2D, delta: float, hurry: float, time_up: bool) -> void:
	velocity.x = move_toward(velocity.x, 0.0, 900.0 * delta)
	if state == "call" and time_up:
		_shake_things_loose()
		_start("call_out", 1.0 * hurry)


func _shake_things_loose() -> void:
	Sfx.play("clink")
	get_tree().call_group("main", "add_shake", 8.0)
	var player := get_tree().get_first_node_in_group("player")
	for i in icicles + (2 if _is_angry() else 0):
		# The first one aims at Wick, the rest land around him
		var side := (i + 1) / 2 * 150.0 * (1.0 if i % 2 == 0 else -1.0)
		var x: float = player.global_position.x + side + randf_range(-20.0, 20.0)
		if x > 90.0 and x < 1470.0:
			_throw(Vector2(x, 130.0) - position, Vector2.ZERO, "rock", 0.65 + i * 0.16)
			get_parent().get_child(-1).look = "icicle"


func _draw() -> void:
	super()
	if crumble > 0.1:
		return
	# Icicles hang from its shoulders, and cold air drifts off it
	for x in [-58.0, -46.0, -34.0, 34.0, 46.0, 58.0]:
		var top := Vector2(x + lean * 0.8, -96.0 + absf(x) * 0.18)
		draw_colored_polygon(PackedVector2Array([top + Vector2(-5, 0), top + Vector2(5, 0), top + Vector2(0, 20.0 + fmod(absf(x) * 7.0, 13.0))]), Color(0.85, 0.97, 1.0, 0.95))
	for i in 7:
		var drift := fmod(time * 0.45 + i / 7.0, 1.0)
		draw_circle(Vector2(sin(i * 5.0) * 70.0 + drift * 24.0, -100.0 + i * 13.0 + drift * 30.0), 3.0, Color(1, 1, 1, 0.75 * sin(drift * PI)))
