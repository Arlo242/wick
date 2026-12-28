extends Area2D
## The goal. Strike it with the match to light it.

@export_multiline var message := "A lantern is lit."
## Turn this on for the last lantern in the game.
@export var is_the_end := false

var lit := false
var time := 0.0


func _ready() -> void:
	var main := get_tree().get_first_node_in_group("main")
	if main and main.is_finished("lantern"):
		lit = true
		$Glow.energy = 0.9
		get_parent().brighten.call_deferred(true)


func take_hit(_damage: int, _direction: Vector2) -> void:
	if lit:
		return
	lit = true
	Sfx.play("lantern")
	create_tween().tween_property($Glow, "energy", 0.9, 1.2)
	get_parent().brighten()
	get_tree().call_group("main", "lantern_lit", message, is_the_end)


func _process(delta: float) -> void:
	time += delta
	queue_redraw()


func _draw() -> void:
	var iron := Color(0.36, 0.36, 0.5)
	var glass := Color(1.0, 0.75, 0.35) if lit else Color(0.13, 0.15, 0.25)
	draw_rect(Rect2(-44, -14, 88, 14), iron)
	draw_rect(Rect2(-32, -126, 64, 112), glass)
	if lit:
		var sway := sin(time * 5.0) * 5.0
		draw_colored_polygon(PackedVector2Array([Vector2(-18, -34), Vector2(0, -20),
			Vector2(18, -34), Vector2(9, -66), Vector2(sway, -104), Vector2(-10, -66)]), Color(1.0, 0.97, 0.8))
	else:
		draw_line(Vector2(0, -14), Vector2(0, -40), iron, 4.0)
	for x in [-32.0, -11.0, 11.0, 32.0]:
		draw_line(Vector2(x, -126), Vector2(x, -14), iron, 5.0)
	draw_colored_polygon(PackedVector2Array([Vector2(-46, -124), Vector2(46, -124),
		Vector2(18, -152), Vector2(-18, -152)]), iron)
	draw_arc(Vector2(0, -162), 12.0, 0, TAU, 20, iron, 4.0)
