@tool
extends StaticBody2D
## Hit this with the match (or a Flare) and it sings. Every crystal bridge in
## the room with the same tune wakes up for a few seconds.
## Its position is the middle of its foot.

const COLORS: Array[Color] = [Color(1.0, 0.45, 0.8), Color(0.35, 0.9, 1.0), Color(1.0, 0.8, 0.35)]

## Which bridges it wakes: 0 is pink, 1 is blue, 2 is gold. It can have two.
@export var tunes: Array[int] = [0]:
	set(value):
		tunes = value
		queue_redraw()
## Floating crystals bob in the air, so Wick can hit them from a bridge.
@export var floating := false

var dead := false
var harmless := true   # so touching it doesn't hurt Wick
var ring := 0.0   # 1 right after it was hit, then fades
var time := 0.0


func _ready() -> void:
	collision_layer = 4
	collision_mask = 0
	var shape_node := CollisionShape2D.new()
	shape_node.shape = RectangleShape2D.new()
	shape_node.shape.size = Vector2(38, 64)
	shape_node.position = Vector2(0, -34)
	add_child(shape_node)
	var self_lit := CanvasItemMaterial.new()
	self_lit.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	material = self_lit
	time = position.x


func take_hit(_damage: int, _direction: Vector2) -> void:
	ring = 1.0
	for tune in tunes:
		Sfx.play("chime" + str(tune))
		get_tree().call_group("crystal_bridges", "wake", tune)


func _process(delta: float) -> void:
	time += delta
	ring = maxf(ring - delta * 1.4, 0.0)
	queue_redraw()


func _draw() -> void:
	var lift := Vector2(sin(time * 60.0) * 3.0 * ring, sin(time * 2.0) * 4.0 - 4.0 if floating else 2.0)
	var main := COLORS[tunes[0]]
	var other := COLORS[tunes[-1]]
	var middle := lift + Vector2(0, -34)
	draw_circle(middle, 44.0 + sin(time * 2.5) * 4.0, Color(main, 0.09 + ring * 0.12))
	if ring > 0.0:
		for tune in tunes.size():
			draw_arc(middle, 30.0 + (1.0 - ring) * 120.0 + tune * 16.0, 0, TAU, 40, Color(COLORS[tunes[tune]], ring * 0.8), 4.0)
	if not floating:
		for side in [-1.0, 1.0]:
			var small: Color = main if side < 0.0 else other
			_shard(lift + Vector2(side * 14.0, 0), Vector2(side * 12.0, -32), 7.0, small.darkened(0.2), small.darkened(0.45))
	# One big crystal with a lit side and a dark side
	var top := lift + Vector2(0, -72)
	var foot := lift + Vector2(0, 2 if floating else 0)
	draw_colored_polygon(PackedVector2Array([top, lift + Vector2(-15, -50), lift + Vector2(-11, -14), foot]), main.lerp(Color.WHITE, 0.15 + ring * 0.6))
	draw_colored_polygon(PackedVector2Array([top, foot, lift + Vector2(11, -14), lift + Vector2(15, -50)]), other.darkened(0.28).lerp(Color.WHITE, ring * 0.6))
	draw_line(top, lift + Vector2(-4, -46), Color(1, 1, 1, 0.75), 2.0)
	draw_line(lift + Vector2(-15, -50), lift + Vector2(-4, -46), Color(1, 1, 1, 0.45), 1.5)
	draw_line(lift + Vector2(-4, -46), foot, Color(1, 1, 1, 0.35), 1.5)


func _shard(foot: Vector2, up: Vector2, half: float, light: Color, dark: Color) -> void:
	var side := Vector2(half, 0)
	draw_colored_polygon(PackedVector2Array([foot - side, foot - side * 0.9 + up * 0.7, foot + up, foot]), light)
	draw_colored_polygon(PackedVector2Array([foot, foot + up, foot + side * 0.9 + up * 0.7, foot + side]), dark)
