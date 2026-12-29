extends Node2D
## A bolt of lightning. The spot on the ground glows first, then it strikes.

const WARNING := 0.7
const STRIKE := 0.22
const WIDE := 34.0          # how close to the middle it hurts
const TALL := 640.0

var color := Color(1.0, 0.9, 0.35)
var time := 0.0
var struck := false


func _ready() -> void:
	z_index = 5


func _physics_process(delta: float) -> void:
	time += delta
	if time < WARNING:
		return
	if not struck:
		struck = true
		Sfx.play("zap")
		Sfx.play("thud")
		get_tree().call_group("main", "add_shake", 5.0)
	if time > WARNING + STRIKE:
		queue_free()
		return
	var player := get_tree().get_first_node_in_group("player")
	if player and absf(player.global_position.x - global_position.x) < WIDE and player.global_position.y > global_position.y - TALL:
		player.hurt_from(global_position.x)


func _process(_delta: float) -> void:
	queue_redraw()


func _draw() -> void:
	if not struck:
		var soon := time / WARNING
		draw_rect(Rect2(-WIDE, -TALL, WIDE * 2, TALL), Color(color, 0.04 + 0.08 * soon))
		draw_set_transform(Vector2.ZERO, 0.0, Vector2(1.0, 0.28))
		draw_circle(Vector2.ZERO, WIDE * 1.2, Color(color, 0.25 + 0.3 * soon))
		draw_arc(Vector2.ZERO, WIDE * (2.4 - soon * 1.3), 0.0, TAU, 28, color, 4.0)
		draw_set_transform(Vector2.ZERO)
		return
	var fade := 1.0 - (time - WARNING) / STRIKE
	var dice := RandomNumberGenerator.new()
	dice.seed = int(time * 30.0)
	for thick in [[22.0, Color(color, 0.35 * fade)], [9.0, Color(color.lightened(0.3), fade)], [3.5, Color(1, 1, 1, fade)]]:
		dice.seed = int(time * 30.0)
		var line := PackedVector2Array()
		for i in 13:
			line.append(Vector2(dice.randf_range(-20, 20) if i < 12 else 0.0, -TALL + TALL * i / 12.0))
		draw_polyline(line, thick[1], thick[0])
	draw_circle(Vector2.ZERO, 30.0 * fade, Color(1, 1, 1, 0.8 * fade))
