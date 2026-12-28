extends Node2D
## A spark that pops out of an enemy and flies to Wick. Just for show:
## the ember is already counted when the hit lands.

var player: Node2D
var time := 0.0
var drift := Vector2(randf_range(-160, 160), randf_range(-260, -140))


func _ready() -> void:
	z_index = 6
	var glow_free := CanvasItemMaterial.new()
	glow_free.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	material = glow_free


func _process(delta: float) -> void:
	time += delta
	var home := player.global_position + Vector2(0, -34)
	drift = drift.move_toward(Vector2.ZERO, 500.0 * delta)
	global_position += drift * delta
	global_position = global_position.move_toward(home, time * 1500.0 * delta)
	if global_position.distance_to(home) < 10.0 or time > 1.5:
		queue_free()
	queue_redraw()


func _draw() -> void:
	draw_circle(Vector2.ZERO, 8.0, Color(1.0, 0.4, 0.1, 0.35))
	draw_circle(Vector2.ZERO, 5.0, Color(1.0, 0.6, 0.2))
	draw_circle(Vector2.ZERO, 2.5, Color(1.0, 0.95, 0.7))
