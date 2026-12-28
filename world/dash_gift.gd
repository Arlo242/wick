extends Area2D
## Touch this to learn how to dash.

var time := 0.0


func _ready() -> void:
	body_entered.connect(_on_body_entered)
	var player := get_tree().get_first_node_in_group("player")
	if player and player.can_dash:
		queue_free()


func _on_body_entered(player: Node2D) -> void:
	player.can_dash = true
	Sfx.play("lantern")
	get_tree().call_group("main", "add_shake", 5.0)
	get_tree().call_group("hud", "show_message", "Wick learned to dash!\nPress V, K or the right mouse button")
	queue_free()


func _process(delta: float) -> void:
	time += delta
	queue_redraw()


func _draw() -> void:
	var middle := Vector2(0, -52 + sin(time * 2.0) * 6.0)
	draw_rect(Rect2(-26, -14, 52, 14), Color(0.55, 0.53, 0.66))
	for i in 3:
		var turn := time * 2.5 + i * TAU / 3.0
		draw_arc(middle, 24.0, turn, turn + 1.4, 12, Color(1.0, 0.6, 0.2), 5.0)
	draw_circle(middle, 12.0 + sin(time * 5.0) * 1.5, Color(1.0, 0.78, 0.3))
	draw_circle(middle, 6.0, Color(1.0, 0.97, 0.8))
