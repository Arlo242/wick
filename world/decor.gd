extends Node2D
## Fills a room with small details: plants, stones, crystals and things that
## hang from the ceiling. room.gd adds it to every room by itself, and the
## room's "theme" decides what grows there. None of it can be touched.

## For each theme: what stands on the ground, what hangs down, and two colors.
const THEMES := {
	"moss": [["grass", "grass", "mushroom", "stones", "fern"], ["vine", "vine", "spike", "roots"], Color(0.36, 0.56, 0.42), Color(0.95, 0.62, 0.4)],
	"glow": [["mushroom", "mushroom", "grass", "stones", "crystal"], ["vine", "spike", "roots"], Color(0.2, 0.42, 0.45), Color(0.35, 0.95, 0.85)],
	"coral": [["coral", "coral", "seaweed", "stones", "shell"], ["roots", "vine", "spike"], Color(0.5, 0.32, 0.56), Color(1.0, 0.55, 0.72)],
	"stone": [["stones", "stones", "stub", "crystal"], ["spike", "spike", "chain"], Color(0.4, 0.43, 0.52), Color(0.4, 0.88, 1.0)],
	"village": [["flower", "flower", "grass", "stub", "mushroom"], ["vine", "roots", "chain"], Color(0.46, 0.55, 0.4), Color(1.0, 0.72, 0.5)],
	"frost": [["crystal", "crystal", "snow", "snow", "stones"], ["icicle", "icicle", "icicle", "spike"], Color(0.74, 0.86, 0.97), Color(0.55, 0.88, 1.0)],
	"spirit": [["fern", "fern", "flower", "grass", "mushroom"], ["vine", "vine", "roots"], Color(0.42, 0.4, 0.62), Color(0.78, 0.5, 1.0)],
	"ember": [["coals", "stones", "crystal", "stub"], ["spike", "roots", "chain"], Color(0.5, 0.3, 0.26), Color(1.0, 0.52, 0.2)],
	"crystal": [["geode", "geode", "crystal", "stones", "crystal"], ["shards", "shards", "shards", "spike"], Color(0.45, 0.4, 0.7), Color(0.6, 0.8, 1.0)],
	"garden": [["flower", "flower", "fern", "grass", "grass", "mushroom"], ["vine", "vine", "vine", "roots"], Color(0.42, 0.66, 0.38), Color(1.0, 0.6, 0.72)],
	"mountain": [["pine", "snow", "snow", "stones", "scrap", "pine"], ["icicle", "icicle", "chain", "spike"], Color(0.8, 0.88, 0.98), Color(0.6, 0.85, 1.0)],
	"library": [["books", "books", "books", "inkpot", "scrolls", "stub"], ["papers", "papers", "chain", "web"], Color(0.62, 0.55, 0.5), Color(1.0, 0.78, 0.42)],
	"drowned": [["seaweed", "seaweed", "coral", "shell", "ruin", "stones"], ["roots", "chain", "vine"], Color(0.28, 0.5, 0.5), Color(0.55, 0.95, 0.9)],
	"volcano": [["coals", "coals", "stones", "stub", "coals"], ["spike", "spike", "spike", "chain"], Color(0.42, 0.24, 0.24), Color(1.0, 0.45, 0.14)],
	"embertown": [["coals", "stub", "flower", "stones", "coals", "mushroom"], ["chain", "chain", "spike", "roots"], Color(0.5, 0.34, 0.28), Color(1.0, 0.62, 0.25)],
	"silk": [["web", "cocoon", "stones", "stub", "flower"], ["web", "silk", "silk", "spike"], Color(0.66, 0.6, 0.76), Color(0.9, 0.72, 1.0)],
}

var theme := "moss"
var things: Array = []   # [kind, spot, size, seed]
var dice := RandomNumberGenerator.new()


func _ready() -> void:
	z_index = -1
	_scatter()
	# Drawn in strips, so Godot can skip the strips that are off the screen
	var strips := {}
	for thing in things:
		strips.get_or_add(int(thing[1].x / 400.0), []).append(thing)
	for strip in strips.values():
		_add_strip(strip, false)
		_add_strip(strip, true)


## Glowing strips ignore the darkness, for the parts that shine by themselves.
func _add_strip(strip: Array, glowing: bool) -> void:
	var on := Node2D.new()
	if glowing:
		var self_lit := CanvasItemMaterial.new()
		self_lit.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
		on.material = self_lit
	on.draw.connect(_draw_things.bind(on, strip, glowing))
	add_child(on)


## Looks for free edges on every block and puts something there now and then.
func _scatter() -> void:
	var blocks: Array[Rect2] = []
	var tops: Array[bool] = []
	for block in get_parent().get_children():
		if "waxy_top" in block:
			blocks.append(Rect2(block.position, block.size))
			tops.append(block.waxy_top)
	dice.seed = hash(get_parent().title)
	for i in blocks.size():
		var block := blocks[i]
		if tops[i]:
			_fill_edge(blocks, block, block.position.y, -12.0, THEMES[theme][0], 34.0, 105.0)
		if block.size.x > 90.0:
			_fill_edge(blocks, block, block.end.y, 12.0, THEMES[theme][1], 50.0, 170.0)


func _fill_edge(blocks: Array[Rect2], block: Rect2, y: float, outside: float, kinds: Array, near: float, far: float) -> void:
	var x := block.position.x + dice.randf_range(14, 60)
	while x < block.end.x - 14.0:
		var free: bool = y > 0.0 and y < get_parent().room_size.y - 4.0
		for other in blocks:
			if other.has_point(Vector2(x, y + outside)):
				free = false
		if free:
			things.append([kinds[dice.randi() % kinds.size()], Vector2(x, y), dice.randf_range(0.7, 1.3), dice.randi()])
		x += dice.randf_range(near, far)


func _draw_things(on: CanvasItem, strip: Array, glowing: bool) -> void:
	var main: Color = THEMES[theme][2]
	var accent: Color = THEMES[theme][3]
	for thing in strip:
		dice.seed = thing[3]
		on.draw_set_transform(thing[1], 0.0, Vector2.ONE * thing[2])
		call("_" + thing[0], on, glowing, main, accent)
	on.draw_set_transform(Vector2.ZERO)


# --- Things that stand on the ground. y goes up as it gets smaller. ---

func _grass(on: CanvasItem, glowing: bool, main: Color, _accent: Color) -> void:
	if glowing:
		return
	for i in 7:
		var x := (i - 3) * 4.0 + dice.randf_range(-2, 2)
		var tip := Vector2(x + dice.randf_range(-9, 9), -dice.randf_range(9, 25))
		var shade := main.darkened(dice.randf_range(0.0, 0.4))
		on.draw_polyline(PackedVector2Array([Vector2(x, 2), Vector2(lerpf(x, tip.x, 0.35), tip.y * 0.6), tip]), shade, 2.5)


func _fern(on: CanvasItem, glowing: bool, main: Color, accent: Color) -> void:
	for side in [-1.0, -0.4, 0.5, 1.0]:
		var last := Vector2.ZERO
		for i in 7:
			var t := (i + 1) / 7.0
			var spot := Vector2(side * 26.0 * t, -34.0 * sin(t * 2.0) * (1.1 - absf(side) * 0.3))
			if glowing:
				if i == 6:
					on.draw_circle(spot, 2.0, accent)
			else:
				on.draw_line(last, spot, main.darkened(0.25), 2.0)
				for leaf in [-1.0, 1.0]:
					on.draw_line(spot, spot + Vector2(side * 3.0, leaf * (8.0 - i)), main.lightened(i * 0.03), 2.0)
			last = spot


func _mushroom(on: CanvasItem, glowing: bool, main: Color, accent: Color) -> void:
	for i in dice.randi_range(1, 3):
		var x := i * 13.0 - 10.0
		var tall := dice.randf_range(8, 24)
		var wide := tall * 0.55 + 4.0
		var cap := PackedVector2Array()
		for step in 11:
			var a := PI + PI * step / 10.0
			cap.append(Vector2(x + cos(a) * wide, -tall + sin(a) * wide * 0.8))
		if glowing:
			if theme in ["glow", "spirit"]:
				on.draw_colored_polygon(cap, Color(accent, 0.75))
				on.draw_circle(Vector2(x, -tall), wide * 1.7, Color(accent, 0.08))
			for spot in 3:
				on.draw_circle(Vector2(x + (spot - 1) * wide * 0.5, -tall - wide * (0.5 if spot == 1 else 0.3)), 1.6, accent.lightened(0.5))
		else:
			on.draw_line(Vector2(x, 2), Vector2(x, -tall), Color(0.76, 0.7, 0.66), 4.0)
			on.draw_line(Vector2(x - 1.5, 2), Vector2(x - 1.5, -tall), Color(0.55, 0.5, 0.5), 1.5)
			on.draw_colored_polygon(cap, accent.lerp(main, 0.45))
			on.draw_line(Vector2(x - wide, -tall), Vector2(x + wide, -tall), main.darkened(0.4), 2.0)


func _flower(on: CanvasItem, glowing: bool, main: Color, accent: Color) -> void:
	for i in dice.randi_range(1, 3):
		var top := Vector2(i * 11.0 - 16.0, -dice.randf_range(12, 27))
		if glowing:
			on.draw_circle(top, 2.0, Color(1.0, 0.92, 0.6))
			continue
		on.draw_polyline(PackedVector2Array([Vector2(top.x * 0.6, 2), Vector2(top.x * 0.9, top.y * 0.5), top]), main.darkened(0.2), 2.0)
		on.draw_circle(Vector2(top.x * 0.8 + 4, top.y * 0.4), 3.0, main)
		for petal in 5:
			on.draw_circle(top + Vector2.from_angle(petal * TAU / 5.0) * 4.0, 3.0, accent)


func _stones(on: CanvasItem, glowing: bool, _main: Color, _accent: Color) -> void:
	if glowing:
		return
	for i in 3:
		var size := dice.randf_range(4, 11)
		var x := (i - 1) * 13.0 + dice.randf_range(-3, 3)
		var rock := PackedVector2Array([Vector2(x - size, 2), Vector2(x - size * 0.8, -size * 0.6), Vector2(x - size * 0.1, -size),
			Vector2(x + size * 0.8, -size * 0.55), Vector2(x + size, 2)])
		on.draw_colored_polygon(rock, Color(0.27, 0.28, 0.41))
		on.draw_polyline(PackedVector2Array([rock[1], rock[2], rock[3]]), Color(0.46, 0.47, 0.6), 2.0)


func _crystal(on: CanvasItem, glowing: bool, _main: Color, accent: Color) -> void:
	for i in 4:
		var lean := (i - 1.5) * 0.33 + dice.randf_range(-0.1, 0.1)
		var up := Vector2(sin(lean), -cos(lean)) * dice.randf_range(14, 34)
		var side := up.orthogonal().normalized() * dice.randf_range(3, 5)
		var foot := Vector2((i - 1.5) * 6.0, 2)
		if glowing:
			on.draw_line(foot + up * 0.15, foot + up * 0.92, Color(accent.lightened(0.5), 0.8), 1.5)
			continue
		on.draw_colored_polygon(PackedVector2Array([foot - side, foot - side + up * 0.75, foot + up, foot + side + up * 0.7, foot + side]), accent.darkened(0.25))
		on.draw_colored_polygon(PackedVector2Array([foot, foot + up, foot + side + up * 0.7, foot + side]), accent.darkened(0.5))


## A cluster of big crystals in mixed colors.
func _geode(on: CanvasItem, glowing: bool, _main: Color, _accent: Color) -> void:
	_grow_crystals(on, glowing, -1.0, 5, 26.0, 62.0)


## The same crystals, growing down from the ceiling.
func _shards(on: CanvasItem, glowing: bool, _main: Color, _accent: Color) -> void:
	_grow_crystals(on, glowing, 1.0, 4, 24.0, 84.0)


func _grow_crystals(on: CanvasItem, glowing: bool, down: float, count: int, short: float, tall: float) -> void:
	var color := Color.from_hsv(dice.randf_range(0.5, 0.92), 0.55, 0.9)
	for i in count:
		var lean := (i - (count - 1) / 2.0) * 0.3 + dice.randf_range(-0.1, 0.1)
		var up := Vector2(sin(lean), cos(lean) * down) * dice.randf_range(short, tall)
		var side := Vector2(dice.randf_range(4, 8), 0)
		var foot := Vector2((i - (count - 1) / 2.0) * 9.0, -down * 3.0)
		if glowing:
			on.draw_line(foot + up * 0.2 - side * 0.4, foot + up * 0.8 - side * 0.3, Color(color.lightened(0.6), 0.7), 1.5)
			continue
		on.draw_colored_polygon(PackedVector2Array([foot - side, foot - side + up * 0.75, foot + up, foot]), color.darkened(0.15))
		on.draw_colored_polygon(PackedVector2Array([foot, foot + up, foot + side + up * 0.7, foot + side]), color.darkened(0.45))


func _books(on: CanvasItem, glowing: bool, _main: Color, accent: Color) -> void:
	# An untidy pile, and sometimes one more leaning on it
	var y := 0.0
	for i in dice.randi_range(2, 6):
		var color := Color.from_hsv([0.98, 0.58, 0.36, 0.08, 0.75][dice.randi() % 5], 0.45, dice.randf_range(0.34, 0.56))
		var wide := dice.randf_range(34, 50)
		var thick := dice.randf_range(6, 11)
		var x := dice.randf_range(-5, 5) - wide / 2.0
		if not glowing:
			on.draw_rect(Rect2(x, y - thick, wide, thick), color)
			on.draw_rect(Rect2(x + wide - 5, y - thick + 1.5, 4, thick - 3), Color(0.82, 0.76, 0.64))
			on.draw_line(Vector2(x, y - thick), Vector2(x + wide, y - thick), color.lightened(0.25), 1.5)
			on.draw_line(Vector2(x + 7, y - thick), Vector2(x + 7, y), accent.darkened(0.25), 2.0)
		y -= thick


func _inkpot(on: CanvasItem, glowing: bool, _main: Color, _accent: Color) -> void:
	if glowing:
		return
	on.draw_colored_polygon(PackedVector2Array([Vector2(-14, 0), Vector2(-14, -12), Vector2(-6, -19), Vector2(6, -19), Vector2(14, -12), Vector2(14, 0)]), Color(0.24, 0.2, 0.42))
	on.draw_rect(Rect2(-8, -24, 16, 6), Color(0.5, 0.45, 0.66))
	on.draw_line(Vector2(-10, -11), Vector2(-10, -3), Color(0.6, 0.55, 0.85), 2.5)
	var tip := Vector2(dice.randf_range(12, 24), -58)
	on.draw_line(Vector2(0, -20), tip, Color(0.8, 0.76, 0.7), 2.0)
	on.draw_colored_polygon(PackedVector2Array([Vector2(3, -30), tip + Vector2(-8, 4), tip, tip + Vector2(3, 12)]), Color(0.86, 0.84, 0.9))


func _scrolls(on: CanvasItem, glowing: bool, _main: Color, _accent: Color) -> void:
	if glowing:
		return
	for spot in [Vector2(-11, -6), Vector2(9, -6), Vector2(-1, -16)]:
		var long := dice.randf_range(12, 17)
		on.draw_line(spot - Vector2(long, 0), spot + Vector2(long, 0), Color(0.82, 0.74, 0.58), 11.0)
		on.draw_line(spot - Vector2(long, 3), spot + Vector2(long, -3), Color(0.94, 0.88, 0.74), 2.5)
		on.draw_circle(spot + Vector2(long, 0), 5.5, Color(0.68, 0.58, 0.45))
		on.draw_arc(spot + Vector2(long, 0), 2.8, 0.0, TAU, 9, Color(0.4, 0.32, 0.28), 1.2)
		on.draw_line(spot + Vector2(-3, -5.5), spot + Vector2(-3, 5.5), Color(0.75, 0.25, 0.3), 3.0)


func _papers(on: CanvasItem, glowing: bool, _main: Color, _accent: Color) -> void:
	# Pages hung up to dry on a string, and forgotten
	if glowing:
		return
	on.draw_arc(Vector2(0, -30), 58.0, 0.62, PI - 0.62, 14, Color(0.4, 0.36, 0.42), 2.0)
	for i in 3:
		var x := (i - 1) * 27.0
		var y := 24.0 - absf(i - 1.0) * 8.0
		var tilt := dice.randf_range(-3, 3)
		var long := dice.randf_range(20, 32)
		on.draw_colored_polygon(PackedVector2Array([Vector2(x - 9, y), Vector2(x + 9, y), Vector2(x + 9 + tilt, y + long), Vector2(x - 9 + tilt, y + long - 3)]), Color(0.72, 0.67, 0.6))
		for line in 3:
			on.draw_line(Vector2(x - 6, y + 6 + line * 5), Vector2(x + 5 - line * 2, y + 6 + line * 5), Color(0.4, 0.36, 0.44), 1.3)
		on.draw_line(Vector2(x, y - 3), Vector2(x, y + 3), Color(0.75, 0.5, 0.35), 3.0)


func _ruin(on: CanvasItem, glowing: bool, _main: Color, _accent: Color) -> void:
	# A broken pillar from the old city
	if glowing:
		return
	var tall := dice.randf_range(34, 96)
	var stone := Color(0.42, 0.5, 0.58)
	on.draw_rect(Rect2(-20, -9, 40, 9), stone.darkened(0.2))
	on.draw_colored_polygon(PackedVector2Array([Vector2(-14, -9), Vector2(-14, -tall), Vector2(-5, -tall - 9), Vector2(3, -tall + 4), Vector2(14, -tall - 3), Vector2(14, -9)]), stone)
	for x in [-8.0, 0.0, 8.0]:
		on.draw_line(Vector2(x, -10), Vector2(x, -tall + 7), stone.darkened(0.28), 2.5)
	on.draw_line(Vector2(-13, -10), Vector2(-13, -tall), stone.lightened(0.25), 2.0)


func _stub(on: CanvasItem, glowing: bool, _main: Color, _accent: Color) -> void:
	# Old candles that went out long ago
	if glowing:
		return
	for i in dice.randi_range(1, 3):
		var x := i * 11.0 - 16.0
		var tall := dice.randf_range(5, 17)
		on.draw_circle(Vector2(x, 0), 7.0, Color(0.5, 0.45, 0.46))
		on.draw_rect(Rect2(x - 4, -tall, 8, tall), Color(0.62, 0.56, 0.54))
		on.draw_rect(Rect2(x - 4, -tall, 2.5, tall), Color(0.45, 0.4, 0.43))
		on.draw_line(Vector2(x, -tall), Vector2(x + 2, -tall - 5), Color(0.12, 0.1, 0.12), 1.5)


func _coral(on: CanvasItem, glowing: bool, main: Color, accent: Color) -> void:
	for i in 5:
		var lean := (i - 2) * 0.42
		var knee := Vector2(sin(lean), -cos(lean)) * dice.randf_range(9, 16)
		var tip := knee + Vector2(sin(lean * 0.4), -1) * dice.randf_range(6, 16)
		if glowing:
			on.draw_circle(tip, 1.8, accent.lightened(0.4))
		else:
			on.draw_polyline(PackedVector2Array([Vector2(0, 3), knee, tip]), accent.lerp(main, 0.5), 5.0)
			on.draw_circle(tip, 3.6, accent.darkened(0.1))


func _seaweed(on: CanvasItem, glowing: bool, main: Color, _accent: Color) -> void:
	if glowing:
		return
	for i in 4:
		var tall := dice.randf_range(18, 42)
		var line := PackedVector2Array()
		for step in 8:
			var t := step / 7.0
			line.append(Vector2((i - 1.5) * 7.0 + sin(t * 6.0 + i) * 4.0, 2.0 - tall * t))
		on.draw_polyline(line, main.darkened(0.1 * i), 4.0)


func _shell(on: CanvasItem, glowing: bool, _main: Color, accent: Color) -> void:
	if glowing:
		return
	var fan := PackedVector2Array([Vector2(0, 2)])
	for i in 9:
		fan.append(Vector2(0, 2) + Vector2.from_angle(PI + PI * i / 8.0) * 11.0)
	on.draw_colored_polygon(fan, accent.lightened(0.35))
	for i in range(1, 8, 2):
		on.draw_line(Vector2(0, 2), fan[i + 1], accent.darkened(0.3), 1.5)


## A little fir tree with snow on it.
func _pine(on: CanvasItem, glowing: bool, main: Color, _accent: Color) -> void:
	if glowing:
		return
	var tall := dice.randf_range(44, 86)
	on.draw_line(Vector2(0, 2), Vector2(0, -tall * 0.4), Color(0.3, 0.22, 0.26), 6.0)
	for i in 4:
		var y := -tall * (0.16 + i * 0.2)
		var half := tall * (0.34 - i * 0.065)
		var tip := Vector2(0, y - tall * 0.3)
		on.draw_colored_polygon(PackedVector2Array([Vector2(-half, y), tip, Vector2(half, y)]), Color(0.16, 0.32, 0.36).lightened(i * 0.04))
		on.draw_colored_polygon(PackedVector2Array([Vector2(-half * 0.6, y - tall * 0.12), tip, Vector2(half * 0.35, y - tall * 0.19)]), main)


## Old cogs lying about, half in the ground.
func _scrap(on: CanvasItem, glowing: bool, _main: Color, _accent: Color) -> void:
	if glowing:
		return
	for i in 2:
		var middle := Vector2(i * 26.0 - 12.0, -3.0 - i * 3.0)
		var size := dice.randf_range(9, 16)
		for tooth in 8:
			var out := Vector2.from_angle(tooth * TAU / 8.0 + i)
			on.draw_line(middle, middle + out * (size + 5.0), Color(0.45, 0.35, 0.36), 6.0)
		on.draw_circle(middle, size, Color(0.45, 0.35, 0.36))
		on.draw_arc(middle, size - 2.0, 0, TAU, 16, Color(0.66, 0.5, 0.42), 2.0)
		on.draw_circle(middle, size * 0.35, Color(0.17, 0.14, 0.2))


func _snow(on: CanvasItem, glowing: bool, main: Color, _accent: Color) -> void:
	if glowing:
		return
	for i in 5:
		on.draw_circle(Vector2((i - 2) * 11.0, 3), 11.0 - absf(i - 2) * 2.5, main)
	on.draw_circle(Vector2(-6, -2), 4.0, Color.WHITE)


func _coals(on: CanvasItem, glowing: bool, _main: Color, accent: Color) -> void:
	for i in 6:
		var spot := Vector2((i - 2.5) * 7.0, dice.randf_range(-5, 0))
		var size := dice.randf_range(4, 7)
		if glowing:
			on.draw_circle(spot, size * 0.45, Color(accent, 0.85))
			on.draw_circle(spot, size * 1.8, Color(accent, 0.07))
		else:
			on.draw_circle(spot, size, Color(0.22, 0.14, 0.16))


func _cocoon(on: CanvasItem, glowing: bool, main: Color, _accent: Color) -> void:
	if glowing:
		return
	for i in 5:
		var t := i / 4.0
		on.draw_line(Vector2(-3 - sin(t * PI) * 7.0, -2 - t * 26.0), Vector2(3 + sin(t * PI) * 7.0, -5 - t * 26.0), main if i % 2 else main.darkened(0.25), 7.0)


# --- Things that hang. y goes down. "web" fits both. ---

func _web(on: CanvasItem, glowing: bool, main: Color, _accent: Color) -> void:
	if glowing:
		return
	var thread := Color(main.lightened(0.3), 0.45)
	var size := dice.randf_range(26, 48)
	for i in 5:
		on.draw_line(Vector2.ZERO, Vector2.from_angle(i * PI / 4.0) * size * Vector2(1, 1), thread, 1.2)
	for ring in 3:
		var line := PackedVector2Array()
		for i in 5:
			line.append(Vector2.from_angle(i * PI / 4.0) * size * (ring + 1) / 3.4)
		on.draw_polyline(line, thread, 1.2)


func _silk(on: CanvasItem, glowing: bool, main: Color, accent: Color) -> void:
	for i in 3:
		var long := dice.randf_range(24, 95)
		var x := (i - 1) * 9.0
		if glowing:
			on.draw_circle(Vector2(x, long), 1.8, Color(accent, 0.8))
		else:
			on.draw_line(Vector2(x, 0), Vector2(x, long), Color(main.lightened(0.2), 0.55), 1.5)


func _vine(on: CanvasItem, glowing: bool, main: Color, accent: Color) -> void:
	var long := dice.randf_range(34, 120)
	var line := PackedVector2Array()
	for i in 9:
		line.append(Vector2(sin(i * 0.9 + long) * 5.0, long * i / 8.0))
	if glowing:
		if theme in ["glow", "spirit"]:
			on.draw_circle(line[8], 3.0, accent)
			on.draw_circle(line[8], 11.0, Color(accent, 0.1))
		return
	on.draw_polyline(line, main.darkened(0.4), 2.5)
	for i in range(1, 9):
		var side := 1.0 if i % 2 else -1.0
		var leaf := line[i]
		on.draw_colored_polygon(PackedVector2Array([leaf, leaf + Vector2(side * 8, -2), leaf + Vector2(side * 12, 5), leaf + Vector2(side * 4, 6)]), main.darkened(0.05 * (i % 4)))


func _roots(on: CanvasItem, glowing: bool, _main: Color, _accent: Color) -> void:
	if glowing:
		return
	for i in 4:
		var long := dice.randf_range(14, 52)
		var lean := dice.randf_range(-12, 12)
		on.draw_polyline(PackedVector2Array([Vector2((i - 1.5) * 8.0, -2), Vector2((i - 1.5) * 9.0 + lean * 0.7, long * 0.5), Vector2((i - 1.5) * 8.0 + lean * 0.4, long)]), Color(0.3, 0.24, 0.3), 3.5 - i * 0.6)


func _spike(on: CanvasItem, glowing: bool, _main: Color, _accent: Color) -> void:
	if glowing:
		return
	for i in 3:
		var long := dice.randf_range(16, 60) * (1.0 if i == 1 else 0.6)
		var x := (i - 1) * 13.0
		on.draw_colored_polygon(PackedVector2Array([Vector2(x - 9, -2), Vector2(x + 9, -2), Vector2(x + 2, long)]), Color(0.17, 0.18, 0.29))
		on.draw_line(Vector2(x - 6, 0), Vector2(x + 1, long * 0.9), Color(0.34, 0.35, 0.49), 2.0)


func _icicle(on: CanvasItem, glowing: bool, main: Color, accent: Color) -> void:
	for i in 5:
		var long := dice.randf_range(12, 58)
		var x := (i - 2) * 9.0
		if glowing:
			on.draw_line(Vector2(x - 1.5, 2), Vector2(x, long * 0.7), Color(1, 1, 1, 0.55), 1.2)
		else:
			on.draw_colored_polygon(PackedVector2Array([Vector2(x - 5, -2), Vector2(x + 5, -2), Vector2(x, long)]), accent.lerp(main, 0.4))


func _chain(on: CanvasItem, glowing: bool, _main: Color, _accent: Color) -> void:
	if glowing:
		return
	var links := dice.randi_range(3, 9)
	for i in links:
		on.draw_arc(Vector2(0, 6 + i * 10), 5.0, 0, TAU, 9, Color(0.36, 0.36, 0.48), 2.5)
	on.draw_arc(Vector2(3, 10 + links * 10), 8.0, -1.4, 2.6, 9, Color(0.42, 0.42, 0.55), 3.0)
