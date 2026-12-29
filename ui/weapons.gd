extends Node2D
## The main and side weapon Wick packed, in the corner of the screen. The big one is
## in his hand.

const GearArt := preload("res://player/gear_art.gd")

var time := 0.0


func _process(delta: float) -> void:
	time += delta
	queue_redraw()


func _draw() -> void:
	var player := get_tree().get_first_node_in_group("player")
	if player == null:
		return
	var other: String = player.slots["main" if player.hand == "side" else "side"][0]
	if other != "":
		draw_set_transform(Vector2(46, 8), 0.0, Vector2(0.5, 0.5))
		draw_circle(Vector2.ZERO, 30.0, Color(0.07, 0.05, 0.1, 0.5))
		GearArt.draw_icon(self, other, Vector2.ZERO, time)
		draw_set_transform(Vector2.ZERO)
		draw_string(ThemeDB.fallback_font, Vector2(66, 14), "Q", HORIZONTAL_ALIGNMENT_LEFT, -1, 15, Color(1, 0.93, 0.8, 0.7))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2(0.75, 0.75))
	draw_circle(Vector2.ZERO, 32.0, Color(0.07, 0.05, 0.1, 0.7))
	draw_arc(Vector2.ZERO, 32.0, 0.0, TAU, 32, Color(1, 0.76, 0.4, 0.6), 2.0)
	GearArt.draw_icon(self, player.weapon(), Vector2.ZERO, time)
	draw_set_transform(Vector2.ZERO)
