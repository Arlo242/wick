@tool
extends StaticBody2D
## A bridge of light that Wick can only stand on while it is awake. Hit a
## singing crystal with the same tune to wake it.
## Its position is the top-left corner.

const COLORS: Array[Color] = [Color(1.0, 0.45, 0.8), Color(0.35, 0.9, 1.0), Color(1.0, 0.8, 0.35)]

@export var size := Vector2(200, 24):
	set(value):
		size = value
		queue_redraw()
## 0 is pink, 1 is blue, 2 is gold.
@export_range(0, 2) var tune := 0:
	set(value):
		tune = value
		queue_redraw()
@export var seconds_awake := 5.0

var awake_left := 0.0
var grown := 0.0   # how much of it you can see, from 0 to 1
var time := 0.0
var shape_node: CollisionShape2D


func _ready() -> void:
	add_to_group("crystal_bridges")
	shape_node = CollisionShape2D.new()
	shape_node.shape = RectangleShape2D.new()
	shape_node.shape.size = size
	shape_node.position = size / 2.0
	shape_node.disabled = not Engine.is_editor_hint()
	add_child(shape_node)
	var self_lit := CanvasItemMaterial.new()
	self_lit.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	material = self_lit


## Singing crystals call this for every bridge in the room.
func wake(which: int) -> void:
	if which != tune:
		return
	awake_left = seconds_awake
	shape_node.set_deferred("disabled", false)


func _physics_process(delta: float) -> void:
	if awake_left <= 0.0:
		return
	awake_left -= delta
	if awake_left <= 0.0:
		shape_node.disabled = true
		Sfx.play("fizzle")


## Wick asks this, so water never puts him back on a bridge that is gone.
func is_safe() -> bool:
	return false


func _process(delta: float) -> void:
	time += delta
	grown = move_toward(grown, 1.0 if awake_left > 0.0 else 0.0, delta * 6.0)
	queue_redraw()


func _draw() -> void:
	var color := COLORS[tune]
	# A sleeping bridge is only a faint row of dashes
	var x := 0.0
	while x < size.x - 8.0:
		draw_rect(Rect2(x, 0, 12, 3), Color(color, 0.3))
		x += 24.0
	if grown <= 0.0 and not Engine.is_editor_hint():
		return
	# It blinks during the last second, as a warning
	var see := grown if awake_left > 1.2 else grown * (0.65 + 0.35 * sin(time * 24.0))
	if Engine.is_editor_hint():
		see = 1.0
	var pieces := maxi(int(size.x / 34.0), 1)
	var wide := size.x / pieces
	for i in pieces:
		var left := i * wide
		var deep := size.y + fmod(i * 11.3, 16.0)
		var shine := 0.12 * sin(time * 3.0 + i)
		draw_colored_polygon(PackedVector2Array([Vector2(left, 0), Vector2(left + wide, 0), Vector2(left + wide * 0.55, deep * see)]), Color(color.lightened(0.1 + shine), 0.85 * see))
		draw_colored_polygon(PackedVector2Array([Vector2(left + wide * 0.5, 0), Vector2(left + wide, 0), Vector2(left + wide * 0.55, deep * see)]), Color(color.darkened(0.3), 0.6 * see))
	draw_rect(Rect2(0, 0, size.x, 5), Color(color.lightened(0.6), see))
