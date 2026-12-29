extends Node2D
## Tiny bits drifting through the air: dust, snow, sparks or glowing spores.
## room.gd adds it to every room. It only fills the part you can see.

## For each theme: color, how fast it drifts, and size.
const KINDS := {
	"moss": [Color(1.0, 0.9, 0.7, 0.35), Vector2(8, 5), 1.6],
	"glow": [Color(0.4, 1.0, 0.9, 0.6), Vector2(5, -9), 2.0],
	"coral": [Color(0.7, 0.9, 1.0, 0.4), Vector2(3, -20), 2.4],
	"stone": [Color(0.8, 0.85, 1.0, 0.3), Vector2(7, 9), 1.6],
	"village": [Color(1.0, 0.82, 0.5, 0.5), Vector2(6, -7), 1.8],
	"frost": [Color(0.95, 0.98, 1.0, 0.75), Vector2(-20, 46), 2.2],
	"spirit": [Color(0.8, 0.55, 1.0, 0.6), Vector2(6, -11), 2.1],
	"ember": [Color(1.0, 0.6, 0.25, 0.7), Vector2(10, -38), 1.8],
	"crystal": [Color(0.8, 0.85, 1.0, 0.6), Vector2(4, -6), 1.9],
	"garden": [Color(1.0, 0.95, 0.55, 0.65), Vector2(9, -7), 2.0],
	"mountain": [Color(0.95, 0.98, 1.0, 0.8), Vector2(-46, 58), 2.3],
	"library": [Color(1.0, 0.88, 0.62, 0.5), Vector2(5, 7), 1.7],
	"drowned": [Color(0.7, 0.95, 1.0, 0.45), Vector2(3, -26), 2.3],
	"volcano": [Color(1.0, 0.55, 0.18, 0.85), Vector2(14, -62), 2.2],
	"embertown": [Color(1.0, 0.72, 0.35, 0.6), Vector2(8, -24), 1.9],
	"silk": [Color(0.92, 0.85, 1.0, 0.4), Vector2(9, 7), 1.7],
}
const HOW_MANY := 42
const AREA := Vector2(1400, 840)

var theme := "moss"
var time := 0.0


func _ready() -> void:
	z_index = 7
	var self_lit := CanvasItemMaterial.new()
	self_lit.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	material = self_lit


func _process(delta: float) -> void:
	time += delta
	queue_redraw()


func _draw() -> void:
	var camera := get_viewport().get_camera_2d()
	if camera == null:
		return
	var corner := camera.get_screen_center_position() - AREA / 2.0
	var color: Color = KINDS[theme][0]
	var drift: Vector2 = KINDS[theme][1]
	for i in HOW_MANY:
		var close := 0.5 + fmod(i * 0.37, 1.0)
		var spot := Vector2(i * 397.0, i * 211.0) + drift * time * close + Vector2(sin(time * 0.7 + i) * 14.0, cos(time * 0.5 + i * 2.0) * 9.0)
		spot = (spot - corner * close).posmodv(AREA) + corner
		draw_circle(spot, KINDS[theme][2] * close, Color(color, color.a * (0.6 + 0.4 * sin(time * 1.7 + i * 1.3))))
