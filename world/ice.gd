@tool
extends StaticBody2D
## A wall of ice. Only the Flare spell can melt it.
## Its position is the top-left corner.

@export var size := Vector2(40, 200):
	set(value):
		size = value
		queue_redraw()

var melting := false


func _ready() -> void:
	var shape_node := CollisionShape2D.new()
	shape_node.shape = RectangleShape2D.new()
	shape_node.shape.size = size
	shape_node.position = size / 2.0
	add_child(shape_node)
	if Engine.is_editor_hint():
		return
	var main := get_tree().get_first_node_in_group("main")
	if main and main.is_finished(name):
		queue_free()


func melt() -> void:
	if melting:
		return
	melting = true
	collision_layer = 0
	Sfx.play("splash")
	get_tree().call_group("main", "add_shake", 6.0)
	get_tree().call_group("main", "finish", String(name))
	var tween := create_tween().set_parallel()
	tween.tween_property(self, "scale:y", 0.02, 0.5)
	tween.tween_property(self, "position:y", position.y + size.y, 0.5)
	tween.tween_property(self, "modulate:a", 0.2, 0.5)
	tween.chain().tween_callback(queue_free)


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.55, 0.82, 0.98))
	draw_rect(Rect2(0, 0, size.x * 0.28, size.y), Color(0.82, 0.96, 1.0))
	draw_rect(Rect2(size.x * 0.8, 0, size.x * 0.2, size.y), Color(0.38, 0.62, 0.86))
	var y := 14.0
	var side := 0.2
	while y < size.y - 40.0:
		draw_line(Vector2(size.x * side, y), Vector2(size.x * (1.0 - side), y + 26.0), Color(0.95, 1.0, 1.0), 2.5)
		draw_line(Vector2(size.x * 0.5, y + 13.0), Vector2(size.x * side, y + 32.0), Color(0.95, 1.0, 1.0), 1.5)
		y += 44.0
		side = 1.0 - side
