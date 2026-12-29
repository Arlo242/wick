extends Node2D
## Fire that bursts out of the ground. The spot glows and smokes first.

const BURNING := 0.45
const WIDE := 32.0
const TALL := 210.0

var warning := 0.6
var time := 0.0
var lit := false


func _ready() -> void:
	z_index = 4


func _physics_process(delta: float) -> void:
	time += delta
	if time < warning:
		return
	if not lit:
		lit = true
		Sfx.play("flare")
	if time > warning + BURNING:
		queue_free()
		return
	var player := get_tree().get_first_node_in_group("player")
	if player and absf(player.global_position.x - global_position.x) < WIDE \
			and player.global_position.y > global_position.y - TALL and time < warning + BURNING * 0.7:
		player.hurt_from(global_position.x)


func _process(_delta: float) -> void:
	queue_redraw()


func _draw() -> void:
	var soon := clampf(time / warning, 0.0, 1.0)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2(1.0, 0.25))
	draw_circle(Vector2.ZERO, WIDE * (0.6 + soon * 0.6), Color(1.0, 0.45, 0.1, 0.35 + soon * 0.5))
	draw_circle(Vector2.ZERO, WIDE * soon * 0.7, Color(1.0, 0.9, 0.5, soon))
	draw_set_transform(Vector2.ZERO)
	if not lit:
		for i in 4:
			var rise := fmod(time * 2.0 + i * 0.25, 1.0)
			draw_circle(Vector2(sin(i * 4.0 + time * 6.0) * 18.0, -rise * 46.0), 3.5 * (1.0 - rise), Color(1.0, 0.7, 0.25, soon))
		return
	var t := (time - warning) / BURNING
	var tall := TALL * minf(t * 5.0, 1.0) * (1.0 - maxf(t - 0.6, 0.0) * 1.6)
	for layer in [[1.15, Color(0.95, 0.28, 0.08, 0.8)], [0.8, Color(1.0, 0.55, 0.15, 0.95)], [0.42, Color(1.0, 0.92, 0.55)]]:
		var wide: float = WIDE * layer[0]
		var shape := PackedVector2Array([Vector2(-wide, 0)])
		for i in 6:
			shape.append(Vector2(-wide * (1.0 - i / 6.5) * 0.9 + sin(time * 26.0 + i) * 2.0, -tall * layer[0] * (i + 1) / 7.0))
		shape.append(Vector2(sin(time * 26.0 + 6.0) * 2.0, -tall * layer[0]))
		for i in range(5, -1, -1):
			shape.append(Vector2(wide * (1.0 - i / 6.5) * 0.9 + sin(time * 26.0 + i) * 2.0, -tall * layer[0] * (i + 1) / 7.0))
		shape.append(Vector2(wide, 0))
		if tall > 20.0:
			draw_colored_polygon(shape, layer[1])
