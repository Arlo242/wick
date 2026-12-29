extends Node2D
## A brass hook. With the Wick Rope, Wick can swing from it. Hold R.
## Put them about 300 pixels apart, and 230 to 300 above the ground.

## How long the chain is that it hangs from.
@export var chain := 60.0

var time := 0.0


func _ready() -> void:
	add_to_group("hooks")
	z_index = 3
	time = position.x


func _process(delta: float) -> void:
	time += delta
	queue_redraw()


func _draw() -> void:
	for i in int(chain / 11.0):
		draw_arc(Vector2(0, -20 - i * 11.0), 5.0, 0.0, TAU, 9, Color(0.42, 0.38, 0.45), 2.5)
	var brass := Color(0.92, 0.7, 0.34)
	draw_arc(Vector2.ZERO, 14.0, 0.0, TAU, 24, Color(0.13, 0.09, 0.12), 9.0)
	draw_arc(Vector2.ZERO, 14.0, 0.0, TAU, 24, brass, 5.0)
	draw_arc(Vector2.ZERO, 14.0, 3.5, 5.0, 10, brass.lightened(0.5), 2.5)
	var player := get_tree().get_first_node_in_group("player")
	if player == null:
		return
	if player.next_hook == self:
		draw_arc(Vector2.ZERO, 24.0 + sin(time * 6.0) * 2.0, 0.0, TAU, 28, Color(1.0, 0.86, 0.5, 0.8), 2.5)
	if player.hook == self:
		var hand: Vector2 = to_local(player.global_position + Vector2(0, -42))
		draw_line(Vector2.ZERO, hand, Color(0.13, 0.09, 0.12), 6.0)
		draw_line(Vector2.ZERO, hand, Color(0.97, 0.9, 0.72), 3.5)
		for i in int(hand.length() / 12.0):
			var spot := hand.normalized() * (i * 12.0 + 6.0)
			draw_line(spot + Vector2(-2, -1), spot + Vector2(2, 1), Color(0.72, 0.6, 0.45), 1.5)
