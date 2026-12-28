extends Area2D
## Touch this to learn how to jump again in the air. It waits, unseen, until
## the moth nest in this room has been beaten.

var time := 0.0


func _ready() -> void:
	add_to_group("gates")  # the nest tells this group when it is beaten
	body_entered.connect(_on_body_entered)
	var player := get_tree().get_first_node_in_group("player")
	if player and player.can_double_jump:
		queue_free()
		return
	var main := get_tree().get_first_node_in_group("main")
	if main and not main.is_finished("nest"):
		hide()
		set_deferred("monitoring", false)


func open_for(what: String) -> void:
	if what == "nest" and not visible:
		# Let the empty nest fade away first
		var tween := create_tween()
		tween.tween_interval(1.4)
		tween.tween_callback(func() -> void:
			show()
			monitoring = true)


func _on_body_entered(player: Node2D) -> void:
	player.can_double_jump = true
	Sfx.play("lantern")
	get_tree().call_group("main", "add_shake", 5.0)
	get_tree().call_group("hud", "show_message", "Wick learned to double jump!\nPress jump again in the air")
	queue_free()


func _process(delta: float) -> void:
	time += delta
	queue_redraw()


## A glowing flame with moth wings.
func _draw() -> void:
	var middle := Vector2(0, -56 + sin(time * 2.0) * 7.0)
	var flap := 0.7 + sin(time * 6.0) * 0.3
	draw_rect(Rect2(-26, -14, 52, 14), Color(0.66, 0.6, 0.78))
	for side in [-1.0, 1.0]:
		var wing := PackedVector2Array([middle, middle + Vector2(side * 24, -30 * flap), middle + Vector2(side * 46, -20 * flap),
			middle + Vector2(side * 34, 2), middle + Vector2(side * 24, 18 * flap)])
		draw_colored_polygon(wing, Color(0.82, 0.72, 0.98, 0.9))
		draw_polyline(wing, Color(1.0, 0.95, 1.0), 2.0)
		draw_circle(middle + Vector2(side * 28, -13 * flap), 5.0, Color(1.0, 0.7, 0.35))
	draw_circle(middle, 13.0 + sin(time * 5.0) * 1.5, Color(1.0, 0.78, 0.3))
	draw_circle(middle, 6.0, Color(1.0, 0.97, 0.8))
