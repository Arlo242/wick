extends Node2D
## Every room uses this. room_size tells the camera where to stop.

@export var title := "New room"
@export var room_size := Vector2(1280, 720)


func brighten() -> void:
	create_tween().tween_property($Darkness, "color", Color(0.95, 0.88, 0.85), 2.0)
