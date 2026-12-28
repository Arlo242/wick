extends Area2D
## A Wax Heart. Picking it up gives Wick one more flame for the whole game.
## The number is in player/gear.gd, under "wax_heart".

const Gear := preload("res://player/gear.gd")

var time := 0.0


func _ready() -> void:
	collision_layer = 8
	collision_mask = 2
	var shape_node := CollisionShape2D.new()
	shape_node.shape = RectangleShape2D.new()
	shape_node.shape.size = Vector2(56, 90)
	shape_node.position = Vector2(0, -45)
	add_child(shape_node)
	body_entered.connect(_on_body_entered)
	var player := get_tree().get_first_node_in_group("player")
	if player and player.gear.has("wax_heart"):
		queue_free()


func _on_body_entered(player: Node2D) -> void:
	for item in Gear.ITEMS:
		if item.id == "wax_heart":
			player.get_gear(item)
	player.refill()
	Sfx.play("lantern")
	get_tree().call_group("main", "add_shake", 6.0)
	get_tree().call_group("main", "finish", "heart")
	get_tree().call_group("hud", "show_message", "You found a Wax Heart!\nYou have one more flame from now on.")
	queue_free()


func _process(delta: float) -> void:
	time += delta
	queue_redraw()


func _draw() -> void:
	var middle := Vector2(0, -52 + sin(time * 2.0) * 6.0)
	var beat := 1.0 + maxf(sin(time * 5.0), 0.0) * 0.1
	for i in 10:
		var way := Vector2.from_angle(time * 0.5 + i * TAU / 10.0)
		draw_line(middle + way * 34.0, middle + way * (44.0 + sin(time * 3.0 + i) * 6.0), Color(1.0, 0.75, 0.5, 0.8), 3.0)
	draw_circle(middle, 40.0, Color(1.0, 0.6, 0.4, 0.12))
	for layer in [[25.0, Color(0.8, 0.2, 0.25)], [21.0, Color(1.0, 0.42, 0.38)]]:
		var heart := PackedVector2Array()
		for i in 28:
			var a := TAU * i / 28.0
			var x := pow(sin(a), 3.0)
			var y := -(13.0 * cos(a) - 5.0 * cos(2.0 * a) - 2.0 * cos(3.0 * a) - cos(4.0 * a)) / 16.0
			heart.append(middle + Vector2(x, y) * layer[0] * beat)
		draw_colored_polygon(heart, layer[1])
	draw_circle(middle + Vector2(-9, -9), 5.0, Color(1.0, 0.85, 0.75))
	# A small flame on top
	draw_circle(middle + Vector2(0, -24), 5.0, Color(1.0, 0.6, 0.2))
	draw_colored_polygon(PackedVector2Array([middle + Vector2(-5, -25), middle + Vector2(sin(time * 7.0) * 2.0, -40), middle + Vector2(5, -25)]), Color(1.0, 0.8, 0.35))
