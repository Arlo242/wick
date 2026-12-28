@tool
extends Area2D
## A laser. Touching the beam costs one flame. It blinks before it comes on.
## Its position is where the beam starts.

## Where the beam ends, counted from where it starts.
@export var beam := Vector2(0, 200):
	set(value):
		beam = value
		queue_redraw()
@export var on_seconds := 1.2
## Set this to 0 for a beam that never goes off by itself.
@export var off_seconds := 1.5
## Starts this many seconds late, so lasers in a row can take turns.
@export var delay := 0.0
## The name of a switch in this room that turns it off for good. Until then
## the beam is solid, so nobody can run through it.
@export var waits_for := ""

const WARNING := 0.5

var on := true
var off_for_good := false
var time := 0.0
var shape_node: CollisionShape2D
var wall: StaticBody2D


func _ready() -> void:
	collision_layer = 8
	collision_mask = 2
	z_index = 2
	var self_lit := CanvasItemMaterial.new()
	self_lit.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	material = self_lit
	shape_node = CollisionShape2D.new()
	shape_node.shape = RectangleShape2D.new()
	shape_node.shape.size = Vector2(beam.length(), 8)
	shape_node.position = beam / 2.0
	shape_node.rotation = beam.angle()
	add_child(shape_node)
	if Engine.is_editor_hint() or waits_for == "":
		return
	add_to_group("gates")  # switches tell this group when they are pulled
	var main := get_tree().get_first_node_in_group("main")
	off_for_good = main != null and main.is_finished(waits_for)
	if not off_for_good:
		wall = StaticBody2D.new()
		wall.add_child(shape_node.duplicate())
		add_child(wall)
		shape_node.shape = RectangleShape2D.new()
		shape_node.shape.size = Vector2(beam.length(), 30)  # hurts just before you bump into it


func open_for(what: String) -> void:
	if what == waits_for and not off_for_good:
		off_for_good = true
		wall.queue_free()


## Seconds until the beam comes on. 0 or less means it is on now.
func _seconds_left() -> float:
	if off_seconds <= 0.0:
		return 0.0
	return off_seconds - fposmod(time - delay, on_seconds + off_seconds)


func _physics_process(delta: float) -> void:
	if Engine.is_editor_hint():
		return
	time += delta
	var was_on := on
	on = not off_for_good and _seconds_left() <= 0.0
	if on:
		for body in get_overlapping_bodies():
			body.hurt_from(global_position.x + beam.x / 2.0)
		if not was_on:
			var player := get_tree().get_first_node_in_group("player")
			if player and player.global_position.distance_to(global_position + beam / 2.0) < 380.0:
				Sfx.play("zap")


func _process(_delta: float) -> void:
	queue_redraw()


func _draw() -> void:
	var way := beam.normalized()
	var side := way.orthogonal()
	var red := Color(1.0, 0.22, 0.32)
	if on:
		var pulse := 1.0 + sin(time * 40.0) * 0.12
		draw_line(Vector2.ZERO, beam, Color(red, 0.1), 46.0 * pulse)
		draw_line(Vector2.ZERO, beam, Color(red, 0.25), 24.0 * pulse)
		draw_line(Vector2.ZERO, beam, red, 10.0 * pulse)
		draw_line(Vector2.ZERO, beam, Color(1.0, 0.9, 0.88), 4.0)
		for i in 5:
			var spark := Vector2.from_angle(way.angle() + PI + (i - 2) * 0.55) * (10.0 + fmod(time * 90.0 + i * 13.0, 22.0))
			draw_circle(beam + spark, 2.2, Color(1.0, 0.75, 0.5))
	elif not off_for_good and _seconds_left() < WARNING and fmod(time, 0.12) < 0.07:
		draw_line(Vector2.ZERO, beam, Color(red, 0.7), 2.0)
	# The machine it comes out of, with a lamp that shows if it is working
	var body := PackedVector2Array([side * 20 - way * 14, side * 20 + way * 6, side * 9 + way * 20,
		-side * 9 + way * 20, -side * 20 + way * 6, -side * 20 - way * 14])
	draw_colored_polygon(body, Color(0.3, 0.27, 0.36))
	draw_polyline(body, Color(0.6, 0.5, 0.52), 2.0)
	draw_circle(way * 2.0, 6.0, Color(0.35, 0.85, 0.5) if off_for_good else red if on else red.darkened(0.6))
	draw_line(beam + side * 16, beam - side * 16, Color(0.6, 0.5, 0.52), 6.0)
