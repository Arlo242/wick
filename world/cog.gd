extends Node2D
## A big turning cog with plates around its edge that Wick can ride.
## Its position is the middle of the cog.

@export var radius := 170.0
@export var plates := 4
@export var plate_size := Vector2(130, 18)
## Seconds for one full turn. Make it negative to turn the other way.
@export var seconds_per_turn := 9.0

var angle := 0.0
var pads: Array[Node2D] = []
var wheel: Node2D


func _ready() -> void:
	wheel = Node2D.new()
	wheel.draw.connect(_draw_wheel)
	add_child(wheel)
	for i in plates:
		var pad := AnimatableBody2D.new()
		pad.set_script(preload("res://world/moving_pad.gd"))
		pad.size = plate_size
		pads.append(pad)
		add_child(pad)
	_place_pads()


func _physics_process(delta: float) -> void:
	angle = fposmod(angle + TAU * delta / seconds_per_turn, TAU)
	_place_pads()


## The plates go round with the cog but always stay level.
func _place_pads() -> void:
	wheel.rotation = angle
	for i in pads.size():
		pads[i].position = Vector2.from_angle(angle + TAU * i / pads.size()) * radius


func _draw_wheel() -> void:
	var metal := Color(0.44, 0.36, 0.38)
	var edge := Color(0.66, 0.52, 0.44)
	var rim := radius - 18.0
	var teeth := int(radius / 11.0)
	for i in teeth:
		var out := Vector2.from_angle(TAU * i / teeth)
		var side := out.orthogonal()
		wheel.draw_colored_polygon(PackedVector2Array([out * (rim - 4) - side * 13, out * (rim + 15) - side * 8,
			out * (rim + 15) + side * 8, out * (rim - 4) + side * 13]), metal)
	wheel.draw_arc(Vector2.ZERO, rim - 13.0, 0, TAU, 64, metal, 28.0)
	wheel.draw_arc(Vector2.ZERO, rim - 26.0, 0, TAU, 64, edge, 3.0)
	wheel.draw_arc(Vector2.ZERO, rim - 2.0, 0, TAU, 64, edge, 2.0)
	# An arm out to each plate
	for i in plates:
		var arm := Vector2.from_angle(TAU * i / plates)
		wheel.draw_line(arm * 20.0, arm * radius, metal.darkened(0.25), 20.0)
		wheel.draw_line(arm * 20.0, arm * radius, edge, 3.0)
		wheel.draw_circle(arm * radius, 11.0, edge)
	wheel.draw_circle(Vector2.ZERO, 40.0, metal.lightened(0.08))
	wheel.draw_arc(Vector2.ZERO, 38.0, 0, TAU, 32, edge, 4.0)
	for i in 6:
		wheel.draw_circle(Vector2.from_angle(TAU * i / 6.0) * 26.0, 4.0, Color(0.2, 0.16, 0.2))
	wheel.draw_circle(Vector2.ZERO, 12.0, Color(0.98, 0.76, 0.42))
