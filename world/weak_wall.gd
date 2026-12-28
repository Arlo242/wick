@tool
extends StaticBody2D
## A cracked wall with a secret behind it. A few hits with the match (or a
## Flare) bring it down, and it stays down for the rest of the game.
## Its position is the top-left corner.
##
## Until then, everything in the "cover" box looks like solid rock, so nobody
## can see the secret room, on the screen or on the map.

@export var size := Vector2(60, 190):
	set(value):
		size = value
		queue_redraw()
@export var hits := 3
## The box that hides the secret, in the same numbers as positions in the room.
@export var cover_from := Vector2.ZERO
@export var cover_size := Vector2(400, 300)
## Turn on if Wick can walk on top of the hidden box.
@export var cover_waxy_top := false
## Which side Wick comes from: -1 is the left, 1 is the right.
@export var cracks_on := -1

var dead := false
var harmless := true     # so touching it doesn't hurt Wick
var cover: Node2D
var shake := 0.0
var time := 0.0


func _ready() -> void:
	collision_layer = 5  # solid like the ground, and the match can hit it
	collision_mask = 0
	var shape_node := CollisionShape2D.new()
	shape_node.shape = RectangleShape2D.new()
	shape_node.shape.size = size
	shape_node.position = size / 2.0
	add_child(shape_node)
	# The light behind the cracks shines, even in a dark room
	var self_lit := CanvasItemMaterial.new()
	self_lit.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	material = self_lit
	if Engine.is_editor_hint():
		return
	var main := get_tree().get_first_node_in_group("main")
	if main and main.is_finished(name):
		queue_free()
		return
	z_index = 6  # in front of the secret and whoever lives there
	cover = StaticBody2D.new()
	cover.set_script(preload("res://world/block.gd"))
	cover.size = cover_size
	cover.waxy_top = cover_waxy_top
	cover.collision_layer = 0
	cover.position = cover_from - position
	cover.show_behind_parent = true
	add_child(cover)
	_show_secret.call_deferred(false)


## Candles would shine through the rock, so what is inside stays hidden too.
func _show_secret(on: bool) -> void:
	var inside := Rect2(cover_from, cover_size).grow(-20.0)
	for thing in get_parent().get_children():
		if thing is Node2D and thing != self and not "size" in thing and inside.has_point(thing.position):
			thing.visible = on


func take_hit(_damage: int, direction: Vector2) -> void:
	if dead:
		return
	hits -= 1
	shake = 1.0
	Sfx.play("thud")
	_throw_dust(8, direction)
	if hits <= 0:
		_fall_down(direction)


func _fall_down(direction: Vector2) -> void:
	dead = true
	set_deferred("collision_layer", 0)
	Sfx.play("splat")
	_show_secret(true)
	_throw_dust(26, direction)
	get_tree().call_group("main", "add_shake", 10.0)
	get_tree().call_group("main", "finish", String(name))
	var tween := create_tween()
	tween.tween_property(self, "modulate:a", 0.0, 0.7)
	tween.tween_interval(0.6)  # the dust is still falling
	tween.tween_callback(queue_free)


func _throw_dust(amount: int, direction: Vector2) -> void:
	var dust := CPUParticles2D.new()
	dust.position = position + Vector2(0.0 if cracks_on < 0 else size.x, size.y * 0.6)
	dust.z_index = 7
	dust.amount = amount
	dust.lifetime = 0.8
	dust.one_shot = true
	dust.explosiveness = 1.0
	dust.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	dust.emission_rect_extents = Vector2(6, size.y * 0.35)
	dust.direction = Vector2(-direction.x, -0.6)
	dust.spread = 50.0
	dust.gravity = Vector2(0, 900)
	dust.initial_velocity_min = 60.0
	dust.initial_velocity_max = 240.0
	dust.scale_amount_min = 3.0
	dust.scale_amount_max = 8.0
	dust.color = Color(0.36, 0.37, 0.52)
	get_parent().add_child(dust)
	dust.emitting = true
	dust.finished.connect(dust.queue_free)


func _process(delta: float) -> void:
	time += delta
	shake = maxf(shake - delta * 5.0, 0.0)
	queue_redraw()


func _draw() -> void:
	if Engine.is_editor_hint():
		draw_rect(Rect2(Vector2.ZERO, size), Color(0.3, 0.3, 0.45, 0.6))
		draw_rect(Rect2(cover_from - position, cover_size), Color(1, 0.8, 0.4, 0.6), false, 3.0)
	# Thin cracks with a little candlelight behind them. They grow with each hit.
	var edge := 0.0 if cracks_on < 0 else size.x
	var into := -float(cracks_on)
	var wobble := Vector2(sin(time * 70.0) * 4.0 * shake, 0)
	var glow := 0.75 + 0.15 * sin(time * 2.3) + 0.06 * sin(time * 7.1) + (3 - hits) * 0.2
	for crack in [
		[Vector2(2, 0.42), Vector2(15, 0.47), Vector2(12, 0.55), Vector2(27, 0.61), Vector2(22, 0.7)],
		[Vector2(15, 0.47), Vector2(30, 0.41), Vector2(37, 0.33)],
		[Vector2(27, 0.61), Vector2(43, 0.64)],
		[Vector2(2, 0.8), Vector2(12, 0.76), Vector2(22, 0.7)]]:
		var line := PackedVector2Array()
		for point: Vector2 in crack:
			line.append(wobble + Vector2(edge + into * point.x, size.y * point.y))
		draw_polyline(line, Color(0.05, 0.04, 0.09, 0.9), 4.0)
		draw_polyline(line, Color(1.0, 0.72, 0.35, glow), 2.2 + (3 - hits) * 0.8)
