extends Node2D
## A cocoon that lets enemies out in waves. Every child of this node is one
## wave, with its enemies inside. When they are all beaten, "nest" is finished
## and any gate or prize that waits for "nest" appears.

## The nest wakes up when Wick is this close, left or right.
@export var wakes_within := 420.0
@export var beads := 20

var waves: Array[Node] = []
var fighting: Array[Node] = []
var awake := false
var time := 0.0
var shake := 0.0


func _ready() -> void:
	var main := get_tree().get_first_node_in_group("main")
	var done: bool = main != null and main.is_finished("nest")
	for wave in get_children():
		remove_child(wave)
		if done:
			wave.queue_free()
		else:
			waves.append(wave)
	if done:
		queue_free()


func _exit_tree() -> void:
	for wave in waves:
		wave.queue_free()
	waves.clear()


func _physics_process(_delta: float) -> void:
	var player := get_tree().get_first_node_in_group("player")
	if player == null or player.dead or player.frozen:
		return
	if not awake:
		awake = absf(player.global_position.x - global_position.x) < wakes_within
		if awake:
			Music.play("boss")
		return
	for enemy in fighting:
		if is_instance_valid(enemy) and not enemy.dead:
			return
	fighting.clear()
	if waves.is_empty():
		_finish(player)
	else:
		_let_out(waves.pop_front())


func _let_out(wave: Node) -> void:
	shake = 1.0
	Sfx.play("thud")
	get_tree().call_group("main", "add_shake", 7.0)
	for enemy in wave.get_children():
		wave.remove_child(enemy)
		enemy.owner = null
		if "sees_from" in enemy:
			enemy.sees_from = 5000.0  # nobody stays hiding up by the ceiling
		get_parent().add_child(enemy)
		fighting.append(enemy)
	wave.queue_free()


func _finish(player: Node2D) -> void:
	set_physics_process(false)
	Sfx.play("lantern")
	Music.play(get_parent().theme)
	player.add_beads(beads)
	get_tree().call_group("main", "finish", "nest")
	get_tree().call_group("hud", "show_message", "The nest is quiet now, and left something behind.")
	var tween := create_tween()
	tween.tween_property(self, "modulate:a", 0.0, 1.2)
	tween.tween_callback(queue_free)


func _process(delta: float) -> void:
	time += delta
	shake = move_toward(shake, 0.0, delta * 1.5)
	queue_redraw()


func _draw() -> void:
	var sway := sin(time * 1.5) * 4.0 + sin(time * 45.0) * 9.0 * shake
	var beat := 1.0 + sin(time * 4.0) * 0.03 + shake * 0.15
	draw_line(Vector2.ZERO, Vector2(sway, 60), Color(0.75, 0.7, 0.85), 6.0)
	# Silk wrapped round and round
	for i in 9:
		var t := i / 8.0
		var wide := (18.0 + sin(t * PI) * 44.0) * beat
		var y := 55.0 + t * 130.0
		draw_line(Vector2(sway - wide, y + 6.0), Vector2(sway + wide, y - 6.0), Color(0.66, 0.6, 0.78) if i % 2 else Color(0.8, 0.75, 0.9), 20.0)
	# Eyes glowing inside
	if awake:
		for eye in [Vector2(-18, 105), Vector2(14, 118), Vector2(-4, 140)]:
			draw_circle(eye + Vector2(sway, 0), 5.0, Color(1.0, 0.75, 0.35))
