@tool
extends "res://world/weak_wall.gd"
## A cracked floor with a secret under it. The match can't break it: only a
## Magma Slam can. It stays broken for the rest of the game.
## Its position is the top-left corner. Put the "cover" box right under it, as
## wide as the floor.


func _ready() -> void:
	super()
	collision_layer = 1  # only solid, so swings don't touch it
	add_to_group("weak_floors")


## Is this spot, like Wick's feet, right on top of the floor?
func is_under(feet: Vector2) -> bool:
	return not dead and absf(feet.y - position.y) < 12.0 and feet.x > position.x - 13.0 and feet.x < position.x + size.x + 13.0


func slam_hit() -> void:
	hits = 0
	shake = 1.0
	_fall_down(Vector2.DOWN)


func _throw_dust(amount: int, _direction: Vector2) -> void:
	var dust := CPUParticles2D.new()
	dust.position = position + size / 2.0
	dust.z_index = 7
	dust.amount = amount
	dust.lifetime = 0.9
	dust.one_shot = true
	dust.explosiveness = 1.0
	dust.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	dust.emission_rect_extents = size / 2.0
	dust.direction = Vector2(0, -1)
	dust.spread = 60.0
	dust.gravity = Vector2(0, 1100)
	dust.initial_velocity_min = 80.0
	dust.initial_velocity_max = 340.0
	dust.scale_amount_min = 4.0
	dust.scale_amount_max = 10.0
	dust.color = Color(0.42, 0.36, 0.44)
	get_parent().add_child(dust)
	dust.emitting = true
	dust.finished.connect(dust.queue_free)


func _draw() -> void:
	if Engine.is_editor_hint():
		draw_rect(Rect2(Vector2.ZERO, size), Color(0.3, 0.3, 0.45, 0.6))
		draw_rect(Rect2(cover_from - position, cover_size), Color(1, 0.8, 0.4, 0.6), false, 3.0)
	# Cracks spread from the middle of the floor, glowing faintly from below
	var middle := Vector2(size.x / 2.0, 6)
	var glow := 0.6 + 0.15 * sin(time * 2.1) + 0.06 * sin(time * 6.3)
	for crack in [
		[Vector2(0, 0), Vector2(-22, 9), Vector2(-46, 5), Vector2(-74, 16), Vector2(-92, 12)],
		[Vector2(0, 0), Vector2(18, 11), Vector2(44, 6), Vector2(70, 18), Vector2(90, 11)],
		[Vector2(-22, 9), Vector2(-16, 24), Vector2(-28, 38)],
		[Vector2(18, 11), Vector2(12, 27), Vector2(24, 44)],
		[Vector2(44, 6), Vector2(56, 24)], [Vector2(-46, 5), Vector2(-58, 26)]]:
		var line := PackedVector2Array()
		for point: Vector2 in crack:
			line.append(middle + point)
		draw_polyline(line, Color(0.05, 0.03, 0.07, 0.95), 5.0)
		draw_polyline(line, Color(1.0, 0.55, 0.2, glow), 2.0)
