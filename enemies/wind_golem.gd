extends "res://enemies/old_puddle.gd"
## The Wind Golem. It is light, so it is fast and loves to leap. Its own tricks:
##   blow - blows a gale that pushes Wick away. Run against it!
##   call - spins up a tornado that rolls across the room. Jump over it

const Tornado := preload("res://enemies/tornado.gd")

@export var push := 235.0       # Wick runs at 330, so he can still win
@export var tornado_speed := 260.0


func _ready() -> void:
	stone_color = Color(0.44, 0.55, 0.5)
	calm_color = Color(0.72, 1.0, 0.85)
	angry_color = Color(1.0, 0.85, 0.45)
	wave_color = Color(0.75, 1.0, 0.88)
	super()


func _good_attacks(distance: float) -> Array:
	if distance < 210.0:
		return ["punch", "blow", "leap", "pound"]
	return ["blow", "call", "leap"] if not _is_angry() else ["blow", "call", "call", "leap"]


func _other_attack(attack: String, hurry: float) -> void:
	if attack == "blow":
		Sfx.play("breath")
		_start("blow", 1.7)
	elif attack == "call":
		_start("call", 0.65 * hurry)


func _other_state(player: Node2D, delta: float, hurry: float, time_up: bool) -> void:
	velocity.x = move_toward(velocity.x, 0.0, 900.0 * delta)
	if state == "blow":
		var breathing_in := state_left > 1.35
		var ahead := signf(player.global_position.x - global_position.x) == facing
		if not breathing_in and ahead and not player.frozen and not player.dead and player.dash_left <= 0.0:
			player.move_and_collide(Vector2(facing * push * delta, 0))
		if fmod(state_left, 0.3) < delta:
			Sfx.play("breath")
		if time_up:
			_spin(facing)
			_start("rest", 0.8 * hurry)
	elif state == "call" and time_up:
		_spin(1.0)
		_spin(-1.0)
		_start("call_out", 1.1 * hurry)


## Its roar sends out tornadoes instead of rocks.
func _shake_things_loose() -> void:
	_spin(1.0)
	_spin(-1.0)


func _spin(side: float) -> void:
	Sfx.play("swing")
	var tornado := Node2D.new()
	tornado.set_script(Tornado)
	tornado.position = position + Vector2(side * 95.0, 0)
	tornado.speed = side * tornado_speed
	get_parent().add_child(tornado)


func _draw() -> void:
	super()
	if crumble > 0.1 or state in ["asleep", "stunned"]:
		return
	# Rings of wind circle around it
	var color := angry_color if _is_angry() else calm_color
	for i in 4:
		var y := -24.0 - i * 34.0
		draw_set_transform(Vector2(lean * i * 0.3, y), 0.0, Vector2(1.0, 0.22))
		var turn := time * (4.0 + i) + i * 1.7
		draw_arc(Vector2.ZERO, 74.0 + sin(time * 2.0 + i) * 9.0, turn, turn + 2.3, 18, Color(color, 0.6), 7.0)
		draw_arc(Vector2.ZERO, 84.0, turn + PI, turn + PI + 1.5, 14, Color(1, 1, 1, 0.4), 5.0)
	draw_set_transform(Vector2.ZERO)
	if state == "blow" and state_left < 1.35:
		for i in 14:
			var go := fmod(time * 1.9 + i * 0.37, 1.0)
			var from := Vector2(facing * (70.0 + go * 640.0), -14.0 - fmod(i * 41.0, 120.0) + sin(time * 5.0 + i) * 6.0)
			draw_line(from, from + Vector2(facing * 58.0, 0), Color(color, 0.6 * sin(go * PI)), 3.0)
