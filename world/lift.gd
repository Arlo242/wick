extends Node2D
## A metal lift that goes to a place and back again.
## Its position is the middle of the plate's top, where it starts.

## Where it goes, counted from where it starts.
@export var travel := Vector2(0, -300)
@export var plate_size := Vector2(160, 18)
## Seconds to get there.
@export var seconds := 3.0
## Seconds it waits at each end.
@export var wait := 1.0

var time := 0.0
var pad: AnimatableBody2D


func _ready() -> void:
	z_index = -1
	pad = AnimatableBody2D.new()
	pad.set_script(preload("res://world/moving_pad.gd"))
	pad.size = plate_size
	pad.z_index = 2  # in front of the floor when it stops level with it
	add_child(pad)


func _physics_process(delta: float) -> void:
	time = fmod(time + delta, (seconds + wait) * 2.0)
	var way := clampf((time - wait) / seconds, 0.0, 1.0)
	if time > seconds + wait * 2.0:
		way = 1.0 - (time - seconds - wait * 2.0) / seconds
	# Starts and stops gently
	pad.position = travel * smoothstep(0.0, 1.0, way)


## The rail it runs on.
func _draw() -> void:
	var down := Vector2(0, plate_size.y / 2.0)
	draw_line(down, travel + down, Color(0.2, 0.18, 0.25), 12.0)
	draw_line(down, travel + down, Color(0.42, 0.36, 0.4), 3.0)
	for i in int(travel.length() / 34.0) + 1:
		draw_circle(down + travel.normalized() * i * 34.0, 3.5, Color(0.55, 0.45, 0.42))
	for stop in [Vector2.ZERO, travel]:
		draw_circle(stop + down, 13.0, Color(0.42, 0.36, 0.4))
		draw_circle(stop + down, 5.0, Color(0.98, 0.76, 0.42))
