@tool
extends StaticBody2D
## A thin wax ledge that melts soon after Wick lands on it, then grows back.
## Its position is the top-left corner.

@export var size := Vector2(110, 24):
	set(value):
		size = value
		queue_redraw()
@export var seconds_to_melt := 0.7
@export var seconds_to_return := 2.5

var melt_left := -1.0    # counts down once Wick has stood on it
var return_left := 0.0
var time := 0.0
var shape_node: CollisionShape2D


func _ready() -> void:
	shape_node = CollisionShape2D.new()
	shape_node.shape = RectangleShape2D.new()
	shape_node.shape.size = size
	shape_node.position = size / 2.0
	add_child(shape_node)


func _physics_process(delta: float) -> void:
	if Engine.is_editor_hint():
		return
	if return_left > 0.0:
		return_left -= delta
		if return_left <= 0.0:
			shape_node.disabled = false
			melt_left = -1.0
	elif melt_left > 0.0:
		melt_left -= delta
		if melt_left <= 0.0:
			shape_node.disabled = true
			return_left = seconds_to_return
			Sfx.play("fizzle")
	elif _is_stood_on():
		melt_left = seconds_to_melt
		Sfx.play("clink")


func _is_stood_on() -> bool:
	var player := get_tree().get_first_node_in_group("player")
	if player == null or not player.is_on_floor():
		return false
	var spot: Vector2 = player.global_position - global_position
	return absf(spot.y) < 4.0 and spot.x > -18.0 and spot.x < size.x + 18.0


## Wick asks this, so water never puts him back on a ledge that melts.
func is_safe() -> bool:
	return false


func _process(delta: float) -> void:
	time += delta
	queue_redraw()


func _draw() -> void:
	if return_left > 0.0:
		# A faint outline shows where it will grow back
		var back := 1.0 - return_left / seconds_to_return
		draw_rect(Rect2(size.x * (0.5 - back * 0.5), 0, size.x * back, 5), Color(1.0, 0.8, 0.55, 0.35))
		return
	var gone := 0.0 if melt_left < 0.0 else 1.0 - melt_left / seconds_to_melt
	var shake := sin(time * 70.0) * 2.5 * gone
	var wax := Color(0.95, 0.72, 0.45).lerp(Color(1.0, 0.45, 0.2), gone)
	draw_rect(Rect2(shake, gone * 6.0, size.x, size.y - gone * 12.0), wax)
	draw_rect(Rect2(shake, gone * 6.0, size.x, 4), wax.lightened(0.45))
	var x := 9.0
	var i := 0
	while x < size.x - 5.0:
		var long := 7.0 + fmod(i * 7.3, 12.0) + gone * 24.0
		draw_line(Vector2(x + shake, size.y - 8.0), Vector2(x + shake, size.y - 8.0 + long), wax, 8.0)
		draw_circle(Vector2(x + shake, size.y - 8.0 + long), 4.0, wax)
		x += 17.0
		i += 1
