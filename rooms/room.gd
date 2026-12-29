extends Node2D
## Every room uses this. room_size tells the camera where to stop.

@export var title := "New room"
@export var room_size := Vector2(1280, 720)
## What grows here and drifts in the air. See world/decor.gd.
@export_enum("moss", "glow", "coral", "stone", "village", "frost", "spirit", "ember", "silk", "crystal", "garden", "mountain", "library", "drowned", "volcano", "embertown") var theme := "moss"


func _ready() -> void:
	for script in [preload("res://world/decor.gd"), preload("res://world/motes.gd")]:
		var extra := Node2D.new()
		extra.set_script(script)
		extra.theme = theme
		add_child(extra)


func brighten(at_once := false) -> void:
	if at_once:
		$Darkness.color = Color(0.95, 0.88, 0.85)
		return
	create_tween().tween_property($Darkness, "color", Color(0.95, 0.88, 0.85), 2.0)
