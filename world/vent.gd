extends Node2D
## A crack in the ground that shoots fire now and then. It glows first.

const FireBurst := preload("res://enemies/fire_burst.gd")

@export var every := 2.6
## Wait this long before the first one, so a row of vents can take turns.
@export var starts_after := 0.0

var time_left := 1.0


func _ready() -> void:
	time_left = 0.6 + starts_after


func _physics_process(delta: float) -> void:
	time_left -= delta
	if time_left > 0.0:
		return
	time_left += every
	var player := get_tree().get_first_node_in_group("player")
	if player and absf(player.global_position.x - global_position.x) < 900.0:
		var fire := Node2D.new()
		fire.set_script(FireBurst)
		fire.warning = 0.8
		fire.position = position
		get_parent().add_child(fire)


func _draw() -> void:
	draw_colored_polygon(PackedVector2Array([Vector2(-34, 1), Vector2(-20, -8), Vector2(20, -8), Vector2(34, 1)]), Color(0.2, 0.12, 0.16))
	draw_line(Vector2(-16, -7), Vector2(16, -7), Color(1.0, 0.45, 0.12), 5.0)
	draw_line(Vector2(-9, -7), Vector2(9, -7), Color(1.0, 0.85, 0.4), 2.5)
