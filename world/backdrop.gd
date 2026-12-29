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
	if city and distance < 0.5:
		_add_sea_life(dice)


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


## A box that is lighter on the left and darker on the right, as if it is round
## or turned away from the light.
func _shaded(on: Node2D, box: Rect2, left: Color, right: Color) -> void:
	on.draw_polygon(PackedVector2Array([box.position, Vector2(box.end.x, box.position.y), box.end, Vector2(box.position.x, box.end.y)]),
		PackedColorArray([left, right, right, left]))


## A box that changes color from top to bottom.
func _faded(on: Node2D, box: Rect2, top: Color, bottom: Color) -> void:
	on.draw_polygon(PackedVector2Array([box.position, Vector2(box.end.x, box.position.y), box.end, Vector2(box.position.x, box.end.y)]),
		PackedColorArray([top, top, bottom, bottom]))


## The outline of a window or door with a pointed or round top.
func _arch(at: Vector2, wide: float, tall: float, pointed: float) -> PackedVector2Array:
	var points := PackedVector2Array([at + Vector2(-wide / 2.0, 0), at + Vector2(-wide / 2.0, -tall)])
	for i in range(1, 10):
		var t := i / 10.0
		var x := -cos(t * PI) * wide / 2.0
		points.append(at + Vector2(x, -tall - sin(t * PI) * wide * 0.5 - (1.0 - absf(x) * 2.0 / wide) * pointed))
	points.append(at + Vector2(wide / 2.0, -tall))
	points.append(at + Vector2(wide / 2.0, 0))
	return points


## A sunken tower of cut stone, with a tiled roof or a broken top. The sea has
## been growing on it for a long time. Here and there a window still glows.
func _tower(on: Node2D, x: float, wide: float, middle: float, lit: Color, dark: Color, dice: RandomNumberGenerator) -> void:
	var half := wide * 0.55 + 28.0
	var top := -middle * 1.05
	var ground := 300.0
	var weed := color.lerp(Color(0.16, 0.42, 0.3), 0.4)
	var glow := lit.lerp(Color(0.6, 1.0, 0.82), 0.6)
	on.draw_set_transform(Vector2(x, room_size.y), dice.randf_range(-0.05, 0.05))
	var broken := dice.randf() < 0.5
	if broken:
		# The top fell off long ago
		var edge := PackedVector2Array([Vector2(-half, top + 60)])
		for i in 9:
			edge.append(Vector2(-half + half * 2.0 * i / 8.0, top + dice.randf_range(-34, 26)))
		edge.append(Vector2(half, top + 60))
		on.draw_colored_polygon(edge, color.lerp(dark, 0.25))
		on.draw_polyline(edge.slice(1, 10), lit, 2.5)
	else:
		# Rows of roof tiles, getting shorter towards the point
		var high := wide * dice.randf_range(0.9, 1.5)
		var rows := int(high / 13.0)
		for i in rows:
			var t := float(i) / rows
			var y := top - high * t
			var reach := (half + 16.0) * (1.0 - t)
			_shaded(on, Rect2(-reach, y - 14.0, reach * 2.0, 15.0), color.lerp(lit, 0.45), dark.darkened(0.25))
			on.draw_line(Vector2(-reach, y), Vector2(reach, y), dark.darkened(0.4), 2.0)
			for k in int(reach / 9.0):
				on.draw_line(Vector2(-reach + k * 18.0 + i % 2 * 9.0, y - 13), Vector2(-reach + k * 18.0 + i % 2 * 9.0, y), dark.darkened(0.3), 1.0)
		on.draw_line(Vector2(0, top - high - 26), Vector2(0, top - high + 6), dark, 3.0)
	_shaded(on, Rect2(-half, top + (40.0 if broken else 0.0), half * 2.0, ground - top), color.lerp(lit, 0.5), dark.darkened(0.3))
	# Courses of stone
	var y := top + 46.0
	var row := 0
	while y < ground:
		on.draw_line(Vector2(-half, y), Vector2(half, y), Color(dark.darkened(0.35), 0.55), 1.5)
		var joint := -half + (12.0 if row % 2 else 30.0)
		while joint < half:
			if dice.randf() < 0.55:
				on.draw_line(Vector2(joint, y), Vector2(joint, y + 21), Color(dark.darkened(0.35), 0.5), 1.5)
			if dice.randf() < 0.1:
				on.draw_rect(Rect2(joint + 2, y + 2, 32, 18), Color(lit, 0.35))
			joint += 36.0
		y += 22.0
		row += 1
	# Floors, each with a ledge of stone and tall windows
	y = top + 74.0
	while y < ground - 60.0:
		on.draw_rect(Rect2(-half - 7, y - 62, half * 2.0 + 14, 5), lit)
		on.draw_rect(Rect2(-half - 5, y - 57, half * 2.0 + 10, 5), dark.darkened(0.3))
		var windows := 2 if half < 80.0 else 3
		for i in windows:
			var at := Vector2(lerpf(-half, half, (i + 0.5) / windows), y + 26.0)
			var glowing := dice.randf() < 0.14
			on.draw_colored_polygon(_arch(at + Vector2(0, 4), 32, 34, 4), lit.lerp(dark, 0.25))
			on.draw_colored_polygon(_arch(at, 22, 32, 4), glow if glowing else dark.darkened(0.55))
			if glowing:
				on.draw_circle(at + Vector2(0, -22), 34, Color(glow, 0.1))
			on.draw_line(at, at + Vector2(0, -44), lit.lerp(dark, 0.6), 2.0)
			on.draw_line(at + Vector2(-11, -20), at + Vector2(11, -20), lit.lerp(dark, 0.6), 2.0)
			on.draw_rect(Rect2(at + Vector2(-19, 3), Vector2(38, 5)), lit)
			if dice.randf() < 0.35:
				# Weeds hanging from the sill
				for k in 4:
					var from := at + Vector2(-13 + k * 8, 8)
					on.draw_polyline(PackedVector2Array([from, from + Vector2(dice.randf_range(-4, 4), 15), from + Vector2(dice.randf_range(-7, 7), dice.randf_range(24, 46))]), weed, 3.0)
		y += dice.randf_range(108, 150)
	# Green growing up from the bottom, thinner and thinner
	_faded(on, Rect2(-half, -130, half * 2.0, 430), Color(weed, 0.0), Color(weed, 0.75))
	on.draw_set_transform(Vector2.ZERO)


## Slanted light from the surface, and small fish passing by.
func _add_sea_life(dice: RandomNumberGenerator) -> void:
	for i in int(room_size.x / 520.0):
		var ray := Node2D.new()
		var from := Vector2(dice.randf_range(0, room_size.x), -100)
		var wide := dice.randf_range(50, 130)
		var down := room_size.y * dice.randf_range(0.7, 1.1)
		ray.draw.connect(func() -> void:
			var light := Color(0.55, 0.95, 1.0, 0.075)
			ray.draw_polygon(PackedVector2Array([from, from + Vector2(wide, 0), from + Vector2(wide * 1.7 - down * 0.35, down), from + Vector2(-down * 0.35, down)]),
				PackedColorArray([light, light, Color(light, 0.0), Color(light, 0.0)])))
		add_child(ray)
	for i in 3:
		var school := Node2D.new()
		school.set_script(preload("res://world/fish_school.gd"))
		school.color = color.lightened(0.22)
		school.swims_to = room_size.x
		school.position = Vector2(dice.randf_range(0, room_size.x), dice.randf_range(0.35, 0.85) * room_size.y)
		add_child(school)


## A tall case full of books, or now and then a window with moonlight.
func _bookshelf(on: Node2D, x: float, wide: float, middle: float, to_roof: bool, lit: Color, dark: Color, dice: RandomNumberGenerator) -> void:
	var half := wide * 0.62 + 40.0
	var top := -300.0 if to_roof else room_size.y - middle * 1.15
	var ground := room_size.y + 300.0
	var wood := color.lerp(Color(0.42, 0.22, 0.12), 0.35)
	if to_roof and dice.randf() < 0.3:
		_tall_window(on, x, half, wood, dice)
		return
	on.draw_rect(Rect2(x - half, top, half * 2.0, ground - top), dark.darkened(0.45))
	var y := top + 16.0
	while y < ground:
		var tall := dice.randf_range(64, 90)
		_shelf_of_books(on, Rect2(x - half + 13.0, y, half * 2.0 - 26.0, tall), lit, dice)
		# The shelf above throws a shadow on the books
		_faded(on, Rect2(x - half + 12.0, y, half * 2.0 - 24.0, tall * 0.55), Color(0, 0, 0, 0.6), Color(0, 0, 0, 0.0))
		_faded(on, Rect2(x - half, y + tall, half * 2.0, 10), wood.lightened(0.16), wood.darkened(0.35))
		on.draw_line(Vector2(x - half, y + tall), Vector2(x + half, y + tall), wood.lightened(0.3), 1.5)
		y += tall + 10.0
	# Carved posts on both sides
	for side in [-1.0, 1.0]:
		var post := Rect2(x + side * (half - 6.0) - 9.0, top, 18, ground - top)
		_shaded(on, post, wood.lightened(0.18), wood.darkened(0.45))
		for groove in [5.0, 9.0, 13.0]:
			on.draw_line(Vector2(post.position.x + groove, top), Vector2(post.position.x + groove, ground), wood.darkened(0.5), 1.2)
	if not to_roof:
		# A cornice on top, in three steps
		for i in 3:
			var box := Rect2(x - half - 5.0 - i * 5.0, top - 8.0 - i * 8.0, half * 2.0 + 10.0 + i * 10.0, 8.5)
			_faded(on, box, wood.lightened(0.24 - i * 0.03), wood.darkened(0.3))
		for i in int(half / 9.0):
			on.draw_rect(Rect2(x - half + 4.0 + i * 18.0, top - 6, 8, 6), wood.darkened(0.4))
	if dice.randf() < 0.3:
		_ladder(on, Vector2(x + dice.randf_range(-0.3, 0.3) * half, ground), maxf(top + 40.0, -200.0), wood)


func _shelf_of_books(on: Node2D, box: Rect2, lit: Color, dice: RandomNumberGenerator) -> void:
	var at := box.position.x + 2.0
	var bottom := box.end.y
	var hues := [0.99, 0.03, 0.08, 0.36, 0.6, 0.97]
	var hue: float = hues[dice.randi() % hues.size()]
	var run := 0
	while at < box.end.x - 12.0:
		if run <= 0:
			# Sets of matching books stand together
			hue = hues[dice.randi() % hues.size()]
			run = dice.randi_range(2, 6)
			if dice.randf() < 0.14:
				at += _curio(on, Vector2(at + 4.0, bottom), box.end.x - at - 8.0, lit, dice)
				continue
		run -= 1
		var thick := dice.randf_range(8, 18)
		var high := box.size.y * dice.randf_range(0.62, 0.92)
		if at + thick > box.end.x:
			break
		var cover := Color.from_hsv(hue, dice.randf_range(0.3, 0.5), dice.randf_range(0.2, 0.36)).lerp(color, 0.25 + distance * 0.75)
		if run == 0 and dice.randf() < 0.4 and at + thick + high * 0.3 < box.end.x:
			# The last one leans on the rest
			var lean := high * 0.26
			on.draw_colored_polygon(PackedVector2Array([Vector2(at + lean, bottom), Vector2(at, bottom - high), Vector2(at + thick * 0.95, bottom - high - 3), Vector2(at + thick + lean, bottom)]), cover)
			on.draw_line(Vector2(at, bottom - high), Vector2(at + lean, bottom), cover.lightened(0.2), 1.5)
			at += thick + lean + 2.0
			continue
		var spine := Rect2(at, bottom - high, thick - 1.0, high)
		on.draw_rect(spine, cover)
		on.draw_rect(Rect2(at + thick * 0.18, spine.position.y, thick * 0.22, high), cover.lightened(0.13))
		on.draw_rect(Rect2(at + thick * 0.72, spine.position.y, thick * 0.28 - 1.0, high), cover.darkened(0.35))
		var gold := Color(0.78, 0.6, 0.32).lerp(color, 0.3 + distance * 0.7)
		for band in [0.14, 0.2, 0.8]:
			on.draw_rect(Rect2(at + 1.0, bottom - high * band, thick - 3.0, 1.5), gold)
		if thick > 12.0:
			on.draw_rect(Rect2(at + 3.0, bottom - high * 0.7, thick - 7.0, high * 0.2), gold.darkened(0.3))
		at += thick


## Something other than books. Returns how much room it took.
func _curio(on: Node2D, foot: Vector2, space: float, lit: Color, dice: RandomNumberGenerator) -> float:
	if space < 40.0:
		return 12.0
	var brass := Color(0.7, 0.5, 0.26).lerp(color, 0.3 + distance * 0.7)
	match dice.randi() % 3:
		0:  # a globe
			on.draw_line(foot + Vector2(19, 0), foot + Vector2(19, -12), brass, 3.0)
			on.draw_rect(Rect2(foot + Vector2(9, -4), Vector2(20, 4)), brass.darkened(0.2))
			on.draw_circle(foot + Vector2(19, -27), 14.0, lit.lerp(Color(0.2, 0.36, 0.42), 0.4))
			on.draw_circle(foot + Vector2(15, -31), 6.0, lit.lightened(0.12))
			on.draw_arc(foot + Vector2(19, -27), 17.0, -1.9, 1.3, 14, brass, 2.5)
		1:  # books lying on their sides
			var y := 0.0
			for i in 4:
				var cover := Color.from_hsv(dice.randf(), 0.35, 0.3).lerp(color, 0.35 + distance * 0.6)
				on.draw_rect(Rect2(foot + Vector2(i % 2 * 3.0, y - 9.0), Vector2(36, 8)), cover)
				on.draw_line(foot + Vector2(i % 2 * 3.0, y - 9.0), foot + Vector2(36 + i % 2 * 3.0, y - 9.0), cover.lightened(0.2), 1.2)
				y -= 9.0
		2:  # a vase
			on.draw_colored_polygon(PackedVector2Array([foot + Vector2(10, 0), foot + Vector2(4, -16), foot + Vector2(12, -30), foot + Vector2(9, -38), foot + Vector2(25, -38), foot + Vector2(22, -30), foot + Vector2(30, -16), foot + Vector2(24, 0)]), lit.lerp(brass, 0.35))
			on.draw_line(foot + Vector2(9, -15), foot + Vector2(14, -29), lit.lightened(0.25), 2.0)
			on.draw_line(foot + Vector2(5, -17), foot + Vector2(29, -17), brass, 2.0)
	return 44.0


func _ladder(on: Node2D, foot: Vector2, top: float, wood: Color) -> void:
	var up := Vector2(26, top - foot.y)
	for side in [-15.0, 15.0]:
		on.draw_line(foot + Vector2(side + 3, 0), foot + Vector2(side + 3, 0) + up, Color(0, 0, 0, 0.4), 6.0)
		on.draw_line(foot + Vector2(side, 0), foot + Vector2(side, 0) + up, wood.lightened(0.2), 5.0)
	for i in int(-up.y / 30.0):
		var at := foot + up * (i * 30.0 / -up.y)
		on.draw_line(at + Vector2(-15, 0), at + Vector2(15, 0), wood.lightened(0.12), 4.0)
		on.draw_line(at + Vector2(-15, 3), at + Vector2(15, 3), wood.darkened(0.5), 2.0)


## A high window between the shelves. The moon shines in through its panes.
func _tall_window(on: Node2D, x: float, half: float, wood: Color, dice: RandomNumberGenerator) -> void:
	var stone := color.lerp(Color(0.3, 0.28, 0.36), 0.3)
	_shaded(on, Rect2(x - half, -300, half * 2.0, room_size.y + 600), stone.lightened(0.04), stone.darkened(0.3))
	for i in int((room_size.y + 600) / 38.0):
		on.draw_line(Vector2(x - half, -300 + i * 38), Vector2(x + half, -300 + i * 38), stone.darkened(0.4), 1.5)
	var wide := half * 1.15
	var foot := Vector2(x, room_size.y * dice.randf_range(0.62, 0.74))
	var tall := room_size.y * 0.36
	var moon := Color(0.42, 0.55, 0.78).lerp(color, distance * 0.7)
	on.draw_colored_polygon(_arch(foot + Vector2(0, 10), wide + 26, tall + 6, 34), stone.lightened(0.14))
	on.draw_colored_polygon(_arch(foot, wide, tall, 30), moon.darkened(0.25))
	if dice.randf() < 0.25:
		on.draw_circle(foot + Vector2(wide * 0.12, -tall * 0.78), wide * 0.22, Color(moon.lightened(0.18), 0.6))
		on.draw_circle(foot + Vector2(wide * 0.12, -tall * 0.78), wide * 0.13, moon.lightened(0.5))
	else:
		for i in 6:
			on.draw_circle(foot + Vector2(dice.randf_range(-0.42, 0.42) * wide, -tall * dice.randf_range(0.3, 1.0)), 1.6, moon.lightened(0.5))
	for i in range(1, 4):
		var across := foot.x - wide / 2.0 + wide * i / 4.0
		on.draw_line(Vector2(across, foot.y), Vector2(across, foot.y - tall - wide * (0.62 if i == 2 else 0.5)), wood.darkened(0.45), 5.0 if i == 2 else 3.0)
	for i in range(1, int(tall / 48.0) + 1):
		on.draw_line(foot + Vector2(-wide / 2.0, -i * 48.0), foot + Vector2(wide / 2.0, -i * 48.0), wood.darkened(0.45), 3.0)
	on.draw_rect(Rect2(foot + Vector2(-wide / 2.0 - 20, 8), Vector2(wide + 40, 12)), stone.lightened(0.24))
	on.draw_rect(Rect2(foot + Vector2(-wide / 2.0 - 14, 20), Vector2(wide + 28, 7)), stone.darkened(0.4))
	# Heavy curtains
	for side in [-1.0, 1.0]:
		var red := Color(0.36, 0.1, 0.13).lerp(color, 0.25 + distance * 0.6)
		for fold in 4:
			var from := foot + Vector2(side * (wide / 2.0 + 16.0 - fold * 9.0), -tall - 34.0)
			on.draw_line(from, Vector2(foot.x + side * (wide / 2.0 + 18.0 - fold * 4.0), foot.y + 60.0), red.darkened(0.3) if fold % 2 else red.lightened(0.08), 10.0)
	on.draw_line(foot + Vector2(-wide / 2.0 - 30, -tall - 36), foot + Vector2(wide / 2.0 + 30, -tall - 36), Color(0.62, 0.46, 0.26).lerp(color, 0.35 + distance * 0.5), 6.0)
	# Moonlight falling down into the room
	var light := Color(0.6, 0.75, 1.0, 0.13 * (1.0 - distance))
	on.draw_polygon(PackedVector2Array([foot + Vector2(-wide / 2.0, -tall), foot + Vector2(wide / 2.0, -tall), foot + Vector2(wide * 1.7, 420), foot + Vector2(wide * 0.2, 420)]),
		PackedColorArray([light, light, Color(light, 0.0), Color(light, 0.0)]))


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
