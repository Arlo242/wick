@tool
extends Area2D
## A lever. Hit it with the match and it turns off every laser, and opens
## every gate, that waits for its name. Two levers can share a name.

@export var switch_name := "switch"

var pulled := false
var lean := -0.6


func _ready() -> void:
	collision_layer = 4
	collision_mask = 0
	var shape_node := CollisionShape2D.new()
	shape_node.shape = RectangleShape2D.new()
	shape_node.shape.size = Vector2(50, 70)
	shape_node.position = Vector2(0, -35)
	add_child(shape_node)
	if Engine.is_editor_hint():
		return
	add_to_group("gates")
	var main := get_tree().get_first_node_in_group("main")
	if main and main.is_finished(switch_name):
		pulled = true
		lean = 0.6


func take_hit(_damage: int, _direction: Vector2) -> void:
	if pulled:
		return
	Sfx.play("thud")
	Sfx.play("clink")
	get_tree().call_group("main", "add_shake", 6.0)
	get_tree().call_group("main", "finish", switch_name)


## The other lever with the same name moves too.
func open_for(what: String) -> void:
	if what == switch_name and not pulled:
		pulled = true
		create_tween().tween_property(self, "lean", 0.6, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func _process(_delta: float) -> void:
	queue_redraw()


func _draw() -> void:
	var top := Vector2(0, -12) + Vector2.UP.rotated(lean) * 52.0
	draw_line(Vector2(0, -12), top, Color(0.62, 0.55, 0.6), 7.0)
	draw_circle(top, 10.0, Color(0.4, 0.95, 0.55) if pulled else Color(1.0, 0.3, 0.38))
	draw_circle(top + Vector2(-3, -3), 3.0, Color(1, 1, 1, 0.6))
	draw_colored_polygon(PackedVector2Array([Vector2(-30, 0), Vector2(-20, -20), Vector2(20, -20), Vector2(30, 0)]), Color(0.36, 0.32, 0.42))
	draw_line(Vector2(-20, -20), Vector2(20, -20), Color(0.7, 0.58, 0.55), 3.0)
