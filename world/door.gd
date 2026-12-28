@tool
extends Area2D
## Walk into this to go to another room.

@export_file("*.tscn") var goes_to := ""
## The name of the Marker2D to arrive at in the other room.
@export var arrive_at := ""
@export var size := Vector2(40, 180)


func _ready() -> void:
	collision_layer = 8
	collision_mask = 2
	var shape_node := CollisionShape2D.new()
	shape_node.shape = RectangleShape2D.new()
	shape_node.shape.size = size
	shape_node.position = size / 2.0
	add_child(shape_node)
	if not Engine.is_editor_hint():
		body_entered.connect(_on_body_entered)


func _on_body_entered(_body: Node2D) -> void:
	get_tree().call_group("main", "change_room", goes_to, arrive_at)
