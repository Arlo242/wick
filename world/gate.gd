@tool
extends StaticBody2D
## A wall of wax that melts away when something in this room is finished.
## Its position is the top-left corner.

@export var size := Vector2(40, 180):
	set(value):
		size = value
		queue_redraw()
## What it waits for: "lantern", "boss" or "keeper".
@export var waits_for := "lantern"
## Turn on for a gate that only appears when a boss fight begins.
@export var starts_open := false

var shape_node: CollisionShape2D


func _ready() -> void:
	shape_node = CollisionShape2D.new()
	shape_node.shape = RectangleShape2D.new()
	shape_node.shape.size = size
	shape_node.position = size / 2.0
	add_child(shape_node)
	if Engine.is_editor_hint():
		return
	add_to_group("gates")
	var main := get_tree().get_first_node_in_group("main")
	if main and main.is_finished(waits_for):
		if waits_for != "boss":
			queue_free()
			return
		starts_open = true  # stays hidden, unless Wick wakes the boss again
	if starts_open:
		hide()
		shape_node.disabled = true


## The boss calls this when it wakes up.
func close_up() -> void:
	if starts_open:
		show()
		shape_node.set_deferred("disabled", false)


func open_for(what: String) -> void:
	if what != waits_for:
		return
	var tween := create_tween().set_parallel()
	tween.tween_property(self, "scale:y", 0.02, 1.4).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
	tween.tween_property(self, "position:y", position.y + size.y, 1.4).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
	tween.chain().tween_callback(queue_free)


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.8, 0.71, 0.6))
	draw_rect(Rect2(0, 0, size.x * 0.3, size.y), Color(0.62, 0.53, 0.5))
	for i in 4:
		var x := size.x * (0.2 + i * 0.22)
		var long := size.y * (0.35 + fmod(i * 0.37, 0.5))
		draw_line(Vector2(x, 0), Vector2(x, long), Color(0.93, 0.85, 0.72), 6.0)
		draw_circle(Vector2(x, long), 4.5, Color(0.93, 0.85, 0.72))
