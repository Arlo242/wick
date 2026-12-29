extends "res://enemies/old_puddle.gd"
## The Fire Golem. Its own tricks:
##   pound - fire bursts out of the ground, moving away from its fists. Stand
##           between two glowing spots
##   call  - throws three fireballs up, and they rain down around Wick

const Burst := preload("res://enemies/fire_burst.gd")


func _ready() -> void:
	stone_color = Color(0.3, 0.2, 0.22)
	calm_color = Color(1.0, 0.55, 0.15)
	angry_color = Color(1.0, 0.85, 0.35)
	wave_color = Color(1.0, 0.5, 0.15)
	super()


func _good_attacks(distance: float) -> Array:
	if distance < 210.0:
		return ["punch", "punch", "pound", "call"]
	return ["call", "pound", "charge"] if not _is_angry() else ["call", "pound", "charge", "leap", "roar"]


func _other_attack(attack: String, hurry: float) -> void:
	if attack == "call":
		_start("call", 0.6 * hurry)
	elif attack == "charge":
		_brace(hurry)


func _other_state(player: Node2D, delta: float, hurry: float, time_up: bool) -> void:
	velocity.x = move_toward(velocity.x, 0.0, 900.0 * delta)
	if state == "call" and time_up:
		Sfx.play("flare")
		for i in 3:
			# Up and over, landing on Wick and on both sides of him
			var from := Vector2(0, -190) * scale.x
			var gap: float = player.global_position.x + (i - 1) * 170.0 - global_position.x
			var seconds := 1.25 + i * 0.12
			var up: float = (-from.y - 550.0 * seconds * seconds) / seconds
			_throw(from, Vector2(gap / seconds, up), "rock")
			get_parent().get_child(-1).look = "fireball"
		_start("call_out", 1.2 * hurry)


## Fists on the ground: a row of fire bursts runs out to both sides.
func _slam() -> void:
	Sfx.play("thud")
	get_tree().call_group("main", "add_shake", 9.0)
	for side in [-1.0, 1.0]:
		for i in 6 if _is_angry() else 4:
			_burst(global_position.x + side * (120.0 + i * 135.0), 0.4 + i * 0.16)


## Its roar makes the ground burst under Wick instead of dropping rocks.
func _shake_things_loose() -> void:
	var player := get_tree().get_first_node_in_group("player")
	for i in 5:
		_burst(player.global_position.x + (i - 2) * 160.0, 0.75)


func _burst(x: float, wait: float) -> void:
	if x < 70.0 or x > 1490.0:
		return
	var burst := Node2D.new()
	burst.set_script(Burst)
	burst.position = Vector2(x, position.y)
	burst.warning = wait
	get_parent().add_child(burst)


func _draw() -> void:
	super()
	if crumble > 0.1 or state == "asleep":
		return
	# Flames lick up from its back and shoulders
	for i in 9:
		var x := -62.0 + i * 15.5
		var tall := 24.0 + sin(time * 11.0 + i * 2.1) * 8.0 + (14.0 if _is_angry() else 0.0)
		var foot := Vector2(x + lean * 0.9, -104.0 - 14.0 * cos(x / 40.0))
		var tip := foot + Vector2(sin(time * 7.0 + i) * 5.0, -tall)
		draw_colored_polygon(PackedVector2Array([foot + Vector2(-8, 0), tip, foot + Vector2(8, 0)]), Color(1.0, 0.42, 0.1, 0.9))
		draw_colored_polygon(PackedVector2Array([foot + Vector2(-4, 0), foot.lerp(tip, 0.6), foot + Vector2(4, 0)]), Color(1.0, 0.85, 0.35, 0.95))
