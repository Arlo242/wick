extends Node2D
## The embers you have collected. Each full group can heal one flame,
## and glows brighter when it is ready to use.

var embers := 0
var max_embers := 9
var per_heal := 3


func _draw() -> void:
	for i in max_embers:
		var group := int(i / float(per_heal))
		var spot := Vector2(i * 17.0 + group * 12.0, 0)
		var ready_to_use := embers >= (group + 1) * per_heal
		if i >= embers:
			draw_circle(spot, 5.0, Color(0.25, 0.26, 0.38))
			draw_circle(spot, 3.0, Color(0.1, 0.1, 0.17))
		elif ready_to_use:
			draw_circle(spot, 8.0, Color(1.0, 0.5, 0.15, 0.35))
			draw_circle(spot, 5.5, Color(1.0, 0.78, 0.3))
			draw_circle(spot, 2.5, Color(1.0, 0.97, 0.8))
		else:
			draw_circle(spot, 5.0, Color(0.85, 0.36, 0.14))
