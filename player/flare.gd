extends Node2D
## Wick's spell: a ball of fire that flies straight, burns through every
## enemy in its way, and melts ice. It stops at walls.

## Outside, inside and glow color of each kind.
const COLORS := {
	"plain": [Color(1.0, 0.45, 0.12), Color(1.0, 0.76, 0.25), Color(1.0, 0.6, 0.25)],
	"blue": [Color(0.12, 0.45, 1.0), Color(0.45, 0.85, 1.0), Color(0.35, 0.65, 1.0)],
	"fox": [Color(0.55, 0.25, 1.0), Color(0.85, 0.6, 1.0), Color(0.75, 0.45, 1.0)],
}

var direction := 1.0
var damage := 3
var size := 1.0
var kind := "plain"  # "plain", or "blue" and then "fox", which Rowan teaches
var speed := 720.0
var time_left := 1.1
var time := 0.0
var bursting := false
var already_hit: Array = []


func _ready() -> void:
	z_index = 6
	var self_lit := CanvasItemMaterial.new()
	self_lit.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	material = self_lit
	var glow := PointLight2D.new()
	glow.set_script(preload("res://world/glow.gd"))
	glow.radius = 260.0 * size
	glow.color = COLORS[kind][2]
	add_child(glow)


func _physics_process(delta: float) -> void:
	time += delta
	if bursting:
		return
	time_left -= delta
	if time_left <= 0.0:
		_burst()
		return
	var space := get_world_2d().direct_space_state
	var step := Vector2(direction * speed * delta, 0)

	var ray := PhysicsRayQueryParameters2D.create(global_position, global_position + step + Vector2(direction * 14.0, 0), 1)
	ray.hit_from_inside = true
	var wall := space.intersect_ray(ray)
	if not wall.is_empty():
		if wall.collider.has_method("melt"):
			wall.collider.melt()
		_burst()
		return
	position += step

	var ball := CircleShape2D.new()
	ball.radius = 24.0 * size
	var search := PhysicsShapeQueryParameters2D.new()
	search.shape = ball
	search.transform = Transform2D(0.0, global_position)
	search.collision_mask = 4  # the "enemies" layer
	search.collide_with_areas = true
	for found in space.intersect_shape(search):
		var target: Node = found.collider
		if target in already_hit or not target.has_method("take_hit"):
			continue
		already_hit.append(target)
		if kind == "fox" and "curl_left" in target:
			target.curl_left = 0.0
		target.take_hit(damage, Vector2(direction, 0))
		get_tree().call_group("main", "add_shake", 4.0)


func _burst() -> void:
	bursting = true
	Sfx.play("splat")
	var tween := create_tween().set_parallel()
	tween.tween_property(self, "scale", Vector2(2.2, 2.2), 0.18)
	tween.tween_property(self, "modulate:a", 0.0, 0.18)
	tween.chain().tween_callback(queue_free)


func _process(_delta: float) -> void:
	queue_redraw()


func _draw() -> void:
	var outside: Color = COLORS[kind][0]
	var inside: Color = COLORS[kind][1]
	draw_set_transform(Vector2.ZERO, 0.0, Vector2(direction, 1.0) * size)
	# A tail of smaller and smaller flames behind a bright ball
	for i in range(6, 0, -1):
		var spot := Vector2(-i * 12.0, sin(time * 30.0 + i * 1.3) * 5.0)
		draw_circle(spot, 17.0 - i * 2.2, Color(outside, 0.75 - i * 0.1))
	if kind == "fox":
		# Two pointed ears, like a fox's head made of flame
		for side in [-1.0, 1.0]:
			draw_colored_polygon(PackedVector2Array([Vector2(-14, side * 9), Vector2(2, side * 17), Vector2(-22, side * 30)]), outside)
	draw_circle(Vector2.ZERO, 20.0, outside)
	draw_circle(Vector2(3, 0), 14.0, inside)
	draw_circle(Vector2(6, 0), 7.0, Color(1.0, 0.97, 0.9))
