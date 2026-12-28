extends Area2D
## The spell the Golem of Stone leaves behind. It appears when the boss is beaten.

var time := 0.0


func _ready() -> void:
	body_entered.connect(_on_body_entered)
	add_to_group("gates")  # so it hears when the boss is finished
	var player := get_tree().get_first_node_in_group("player")
	if player and player.can_cast:
		queue_free()
		return
	var main := get_tree().get_first_node_in_group("main")
	if main and not main.is_finished("boss"):
		hide()
		monitoring = false


func open_for(what: String) -> void:
	if what != "boss":
		return
	modulate.a = 0.0
	show()
	var tween := create_tween()
	tween.tween_property(self, "modulate:a", 1.0, 0.8).set_delay(1.2)
	tween.tween_callback(func() -> void: monitoring = true)


func _on_body_entered(player: Node2D) -> void:
	player.can_cast = true
	Sfx.play("lantern")
	get_tree().call_group("main", "add_shake", 6.0)
	get_tree().call_group("hud", "show_message", "The Golem of Stone left a spell behind: Flare!\nPress E, L or B to throw fire (uses 3 embers)")
	queue_free()


func _process(delta: float) -> void:
	time += delta
	queue_redraw()


func _draw() -> void:
	var middle := Vector2(0, -50 + sin(time * 2.0) * 6.0)
	for i in 8:
		var way := Vector2.from_angle(time * 0.8 + i * TAU / 8.0)
		draw_line(middle + way * 26.0, middle + way * (36.0 + sin(time * 4.0 + i) * 5.0), Color(1.0, 0.7, 0.3), 3.0)
	draw_circle(middle, 20.0 + sin(time * 5.0) * 1.5, Color(1.0, 0.42, 0.12))
	draw_circle(middle, 13.0, Color(1.0, 0.76, 0.25))
	draw_circle(middle, 6.0, Color(1.0, 0.97, 0.8))
