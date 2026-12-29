extends Node2D
## The far-away cave behind the room. Slower layers look further away.

@export var room_size := Vector2(2000, 900)
@export_range(0.0, 1.0) var distance := 0.5   # 0 = close, 1 = very far
@export var color := Color(0.1, 0.11, 0.2)
@export var pattern := 1
## Giant crystals instead of wax columns.
@export var crystals := false
## Snowy mountains instead of wax columns.
@export var mountains := false
## Tall bookshelves instead of wax columns.
@export var shelves := false
## The houses and towers of a city under the water.
@export var city := false
## Lava running down between the rocks.
@export var volcano := false


func _process(_delta: float) -> void:
	var camera := get_viewport().get_camera_2d()
	if camera:
		position = (camera.get_screen_center_position() - room_size / 2.0) * distance


func _ready() -> void:
	var dice := RandomNumberGenerator.new()
	dice.seed = pattern
	var x := -300.0
	while x < room_size.x + 300.0:
		var wide := dice.randf_range(60, 170)
		var middle := dice.randf_range(0.3, 0.75) * room_size.y
		# Each shape gets its own node, so Godot can skip the ones off the screen
		var on := Node2D.new()
		on.draw.connect(_draw_shape.bind(on, x, wide, middle, dice.randf() < 0.45, dice.randi()))
		add_child(on)
		x += dice.randf_range(130, 300) * (2.2 if mountains else 1.0)


func _draw_shape(on: Node2D, x: float, wide: float, middle: float, is_column: bool, shape_seed: int) -> void:
	var dice := RandomNumberGenerator.new()
	dice.seed = shape_seed
	var lit := color.lightened(0.09)
	var dark := color.darkened(0.3)
	if mountains:
		_mountain(on, x, wide, middle, lit, dark, dice)
	elif city:
		_tower(on, x, wide, middle, lit, dark, dice)
	elif shelves:
		_bookshelf(on, x, wide, middle, is_column, lit, dark, dice)
	elif crystals:
		_giant_crystals(on, x, wide, middle, is_column, lit, dark, dice)
	elif is_column:
		_column(on, x, wide, lit, dark, dice)
		if volcano:
			_lava_fall(on, x, wide, dice)
	else:
		_spike_and_mound(on, x, wide, middle, lit, dark, dice)


## A bunch of huge crystals, growing up from the ground or down from above.
func _giant_crystals(on: Node2D, x: float, wide: float, middle: float, hanging: bool, lit: Color, dark: Color, dice: RandomNumberGenerator) -> void:
	var foot_y := -60.0 if hanging else room_size.y + 60.0
	var way := 1.0 if hanging else -1.0
	for i in 5:
		var lean := (i - 2) * 0.2 + dice.randf_range(-0.07, 0.07)
		var foot := Vector2(x + (i - 2) * wide * 0.35, foot_y)
		var up := Vector2(sin(lean), cos(lean) * way) * middle * dice.randf_range(0.55, 1.25)
		var side := up.orthogonal().normalized() * wide * dice.randf_range(0.14, 0.3)
		on.draw_colored_polygon(PackedVector2Array([foot - side, foot - side + up * 0.8, foot + up, foot + side + up * 0.72, foot + side]), color)
		on.draw_colored_polygon(PackedVector2Array([foot, foot + side * 0.2 + up * 0.7, foot + up, foot + side + up * 0.72, foot + side]), dark)
		on.draw_polyline(PackedVector2Array([foot - side + up * 0.8, foot + side * 0.2 + up * 0.7, foot + side + up * 0.72]), lit, 3.0)
		on.draw_polyline(PackedVector2Array([foot - side, foot - side + up * 0.8, foot + up]), lit, 4.0)


## A thin stream of lava running down a rock column.
func _lava_fall(on: Node2D, x: float, wide: float, dice: RandomNumberGenerator) -> void:
	var stream := PackedVector2Array()
	var y := -200.0
	while y < room_size.y + 300.0:
		stream.append(Vector2(x + dice.randf_range(-0.16, 0.16) * wide, y))
		y += dice.randf_range(50, 110)
	on.draw_polyline(stream, Color(1.0, 0.3, 0.08, 0.16), wide * 0.36)
	on.draw_polyline(stream, Color(0.95, 0.36, 0.1).lerp(color, distance * 0.8), wide * 0.13)
	on.draw_polyline(stream, Color(1.0, 0.75, 0.3).lerp(color, distance * 0.8), wide * 0.045)


## A sunken house or tower. Here and there a window still glows.
func _tower(on: Node2D, x: float, wide: float, middle: float, lit: Color, dark: Color, dice: RandomNumberGenerator) -> void:
	var half := wide * 0.55 + 24.0
	var top := room_size.y - middle * 1.05
	var ground := room_size.y + 300.0
	var lean := dice.randf_range(-0.06, 0.06)
	on.draw_set_transform(Vector2(x, room_size.y), lean)
	top -= room_size.y
	ground -= room_size.y
	on.draw_rect(Rect2(-half, top, half * 2.0, ground - top), color)
	on.draw_rect(Rect2(half * 0.35, top, half * 0.65, ground - top), color.lerp(dark, 0.6))
	if dice.randf() < 0.6:
		on.draw_colored_polygon(PackedVector2Array([Vector2(-half - 14, top), Vector2(0, top - wide * dice.randf_range(0.7, 1.4)), Vector2(half + 14, top)]), dark)
		on.draw_line(Vector2(-half - 14, top), Vector2(half + 14, top), lit, 5.0)
	else:
		for i in 4:
			on.draw_rect(Rect2(-half + i * half * 0.54, top - 20, half * 0.34, 21), color)
	var y := top + 34.0
	while y < ground - 60.0:
		for side in [-0.5, 0.35]:
			var glowing := dice.randf() < 0.16
			var at := Vector2(side * half - 9.0, y)
			on.draw_rect(Rect2(at, Vector2(20, 30)), lit.lerp(Color(0.6, 1.0, 0.85), 0.55) if glowing else dark.darkened(0.25))
			on.draw_circle(at + Vector2(10, 0), 10.0, lit.lerp(Color(0.6, 1.0, 0.85), 0.55) if glowing else dark.darkened(0.25))
		y += dice.randf_range(76, 104)
	on.draw_set_transform(Vector2.ZERO)


## A huge shelf full of books. Some reach the roof, some don't.
func _bookshelf(on: Node2D, x: float, wide: float, middle: float, to_roof: bool, lit: Color, dark: Color, dice: RandomNumberGenerator) -> void:
	var half := wide * 0.62 + 34.0
	var top := -300.0 if to_roof else room_size.y - middle * 1.15
	var ground := room_size.y + 300.0
	on.draw_rect(Rect2(x - half, top, half * 2.0, ground - top), dark)
	var y := top + 14.0
	while y < ground:
		var tall := dice.randf_range(62, 88)
		var at := x - half + 14.0
		while at < x + half - 24.0:
			var thick := dice.randf_range(9, 21)
			var high := tall * dice.randf_range(0.6, 0.9)
			if dice.randf() < 0.86:
				var cover := color.lerp(lit, dice.randf()) if dice.randf() < 0.7 else color.lerp(Color(0.5, 0.25, 0.25), 0.3)
				on.draw_rect(Rect2(at, y + tall - high, thick - 2.0, high), cover)
				on.draw_line(Vector2(at + 1, y + tall - high * 0.75), Vector2(at + thick - 3, y + tall - high * 0.75), lit.lightened(0.12), 2.0)
			at += thick
		on.draw_rect(Rect2(x - half, y + tall, half * 2.0, 9), lit)
		y += tall + 9.0
	for side in [-1.0, 1.0]:
		on.draw_line(Vector2(x + side * half, top), Vector2(x + side * half, ground), lit, 8.0)
	if not to_roof:
		on.draw_rect(Rect2(x - half - 10, top - 10, half * 2.0 + 20, 16), lit.lightened(0.06))


## A far-off mountain with snow on top, lit from the right by the moon.
func _mountain(on: Node2D, x: float, wide: float, middle: float, lit: Color, dark: Color, dice: RandomNumberGenerator) -> void:
	var ground := room_size.y + 300.0
	var peak := Vector2(x, room_size.y - middle * 0.95)
	var half := wide * 3.4 + 260.0
	var fold := Vector2(x - wide * 0.4, ground)
	on.draw_colored_polygon(PackedVector2Array([Vector2(x - half, ground), peak, fold]), dark)
	on.draw_colored_polygon(PackedVector2Array([fold, peak, Vector2(x + half, ground)]), color)
	var snow := lit.lerp(Color(0.86, 0.9, 1.0), 0.5)
	var cap := PackedVector2Array([peak])
	for i in 7:
		var t := i / 6.0
		var down := dice.randf_range(0.13, 0.2) if i % 2 else dice.randf_range(0.24, 0.32)
		var left := peak.lerp(Vector2(x - half, ground), down)
		var right := peak.lerp(Vector2(x + half, ground), down)
		cap.append(left.lerp(right, t))
	on.draw_colored_polygon(cap, snow)
	for i in 3:
		var from := peak.lerp(Vector2(x + half * (i * 0.3 - 0.1), ground), 0.36)
		on.draw_line(from, from + Vector2(dice.randf_range(6, 26), dice.randf_range(70, 150)), lit, 3.0)


## A column of melted wax, thick at both ends, with runs of wax down it.
func _column(on: Node2D, x: float, wide: float, lit: Color, dark: Color, dice: RandomNumberGenerator) -> void:
	var thin := wide * 0.32
	var points := PackedVector2Array()
	for side in [-1.0, 1.0]:
		for i in 21:
			var t: float = i / 20.0 if side < 0.0 else 1.0 - i / 20.0
			points.append(Vector2(x + side * lerpf(thin, wide, pow(absf(t * 2.0 - 1.0), 3.0)), lerpf(-400, room_size.y + 400, t)))
	on.draw_colored_polygon(points, color)
	for run in 5:
		var across := (run - 2) * 0.36
		var line := PackedVector2Array()
		for i in 21:
			var t := i / 20.0
			line.append(Vector2(x + across * lerpf(thin, wide, pow(absf(t * 2.0 - 1.0), 3.0)), lerpf(-400, room_size.y + 400, t)))
		on.draw_polyline(line, lit if run < 2 else dark, dice.randf_range(2, 5))
	# Rings where the wax once dripped and set
	for i in 4:
		var y := dice.randf_range(0.2, 0.85) * room_size.y
		var half := lerpf(thin, wide, pow(absf((y + 400.0) / (room_size.y + 800.0) * 2.0 - 1.0), 3.0))
		var soft := color.lerp(lit, 0.5)
		var ring := PackedVector2Array()
		for step in 9:
			var across := step / 4.0 - 1.0
			ring.append(Vector2(x + across * half, y - 9.0 * across * across))
		for step in range(8, -1, -1):
			var across := step / 4.0 - 1.0
			ring.append(Vector2(x + across * half, y - 9.0 * across * across + dice.randf_range(9, 30)))
		on.draw_colored_polygon(ring, soft)


## A hanging spike above and a mound below, with cracks and far-off plants.
func _spike_and_mound(on: Node2D, x: float, wide: float, middle: float, lit: Color, dark: Color, dice: RandomNumberGenerator) -> void:
	var tip := Vector2(x, middle * 0.75)
	on.draw_colored_polygon(PackedVector2Array([Vector2(x - wide, -400), Vector2(x + wide, -400),
		Vector2(x + wide * 0.25, middle * 0.5), tip, Vector2(x - wide * 0.3, middle * 0.45)]), color)
	on.draw_polyline(PackedVector2Array([Vector2(x - wide * 0.45, -400), Vector2(x - wide * 0.12, middle * 0.45), tip]), lit, 4.0)
	on.draw_polyline(PackedVector2Array([Vector2(x + wide * 0.5, -400), Vector2(x + wide * 0.12, middle * 0.48), tip]), dark, 6.0)
	for i in 3:
		var y := middle * dice.randf_range(0.05, 0.4)
		on.draw_line(Vector2(x - wide * 0.25, y), Vector2(x + wide * 0.2, y + dice.randf_range(4, 16)), dark, 2.0)
	var ground := Vector2(x, room_size.y + 60)
	on.draw_circle(ground, wide * 1.5, color)
	on.draw_arc(ground, wide * 1.5 - 2.0, -2.5, -0.9, 20, lit, 4.0)
	for i in 6:
		var angle := -PI / 2.0 + (i - 2.5) * 0.2
		var root := ground + Vector2.from_angle(angle) * wide * 1.48
		var tall := dice.randf_range(12, 46)
		on.draw_line(root, root + Vector2((i - 2.5) * 3.0, -tall), color, 4.0)
		if i % 2:
			on.draw_circle(root + Vector2((i - 2.5) * 3.0, -tall), dice.randf_range(5, 10), lit)
