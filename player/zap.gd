extends Node2D
## The flash of lightning from the Storm Staff. It only shows; player.gd does the damage.

const SECONDS := 0.28

var path := PackedVector2Array()
var time := 0.0


func _ready() -> void:
	z_index = 6
	global_position = Vector2.ZERO


func _process(delta: float) -> void:
	time += delta
	if time > SECONDS:
		queue_free()
	queue_redraw()


func _draw() -> void:
	var fade := 1.0 - time / SECONDS
	var dice := RandomNumberGenerator.new()
	dice.seed = int(time * 30.0)
	var line := PackedVector2Array([path[0]])
	for i in range(1, path.size()):
		var steps := maxi(int(path[i - 1].distance_to(path[i]) / 22.0), 2)
		for j in range(1, steps):
			line.append(path[i - 1].lerp(path[i], float(j) / steps) + Vector2(dice.randf_range(-11, 11), dice.randf_range(-11, 11)))
		line.append(path[i])
	draw_polyline(line, Color(0.7, 0.5, 1.0, 0.35 * fade), 14.0)
	draw_polyline(line, Color(1.0, 0.92, 0.5, fade), 5.0)
	draw_polyline(line, Color(1, 1, 1, fade), 2.0)
	for i in range(1, path.size()):
		draw_circle(path[i], 24.0 * fade, Color(1.0, 0.95, 0.7, 0.5 * fade))
