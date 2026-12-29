extends Area2D
## Strike it to light it. Once it is lit, every hit fills Wick's flames and
## saves the game. Lanterns are the only places where the game is saved.
## Standing by a lit one, E changes gear, and T opens a Firegate once Wick has
## learned how. Then he can travel to any other lantern with a gate.

@export_multiline var message := "A lantern is lit."
## Turn this on for the last lantern in the game.
@export var is_the_end := false

var lit := false
var time := 0.0
var near := false
var saved_left := 0.0   # how long "Saved!" still floats above it
var saved_words := ""
var player: Node2D
var gate := 0.0         # how far the Firegate is open, from 0 to 1
var gate_open := false
var gate_flash := 0.0


func _ready() -> void:
	var main := get_tree().get_first_node_in_group("main")
	if main and main.is_finished("lantern"):
		lit = true
		$Glow.energy = 0.9
		get_parent().brighten.call_deferred(true)
	if main and main.is_finished("firegate"):
		gate_open = true
		gate = 1.0


func take_hit(_damage: int, _direction: Vector2) -> void:
	if lit:
		_save()
		return
	lit = true
	saved_left = 1.2  # so the same swing doesn't save twice
	saved_words = ""
	Sfx.play("lantern")
	create_tween().tween_property($Glow, "energy", 0.9, 1.2)
	get_parent().brighten()
	get_tree().call_group("main", "lantern_lit", message, is_the_end)


## Hitting a lit lantern does this.
func _save() -> void:
	if saved_left > 0.6:
		return
	var main := get_tree().get_first_node_in_group("main")
	main.player.refill()
	saved_words = "Saved!" if main.save_at_lantern() else "Could not save!"
	saved_left = 1.4
	Sfx.play("heal")


func _physics_process(delta: float) -> void:
	saved_left = maxf(saved_left - delta, 0.0)
	player = get_tree().get_first_node_in_group("player")
	if player == null:
		return
	var gap: Vector2 = player.global_position - global_position
	near = lit and absf(gap.x) < 100.0 and absf(gap.y) < 160.0 and not player.frozen
	if near and player.wants_to_talk():
		Sfx.play("heal")
		player.refill()
		var saved: bool = get_tree().get_first_node_in_group("main").save_at_lantern()
		get_tree().call_group("hud", "start_equip", saved)
	elif near and player.can_gate > 0 and player.is_on_floor() and Input.is_action_just_pressed("firegate"):
		_use_gate()


## The first time, this opens the gate. After that, Wick can step through.
func _use_gate() -> void:
	var main := get_tree().get_first_node_in_group("main")
	if gate_open:
		get_tree().call_group("hud", "start_firegate")
		return
	gate_open = true
	gate_flash = 1.0
	Sfx.play("flare")
	main.add_shake(5.0)
	main.finish("firegate")
	main.save_at_lantern()
	var others: int = main.firegates().size() - 1
	get_tree().call_group("hud", "show_message", "A Firegate is open!\n" + ("Press T again to travel." if others > 0
			else "Open one at another lantern, and you can travel between them."))


## Main calls this when Wick steps out of the gate.
func arrive() -> void:
	gate_flash = 1.0
	Sfx.play("flare")


func _process(delta: float) -> void:
	time += delta
	gate = move_toward(gate, 1.0 if gate_open else 0.0, delta * 1.6)
	gate_flash = move_toward(gate_flash, 0.0, delta * 1.5)
	queue_redraw()


## A ring of fire standing behind the lantern.
func _draw_gate() -> void:
	var middle := Vector2(0, -100)
	var big := Vector2(88, 100) * (1.0 - pow(1.0 - gate, 3.0))
	var inside := PackedVector2Array()
	for i in 36:
		inside.append(middle + Vector2.from_angle(TAU * i / 36.0) * big)
	draw_colored_polygon(inside, Color(0.24, 0.05, 0.12, 0.85).lerp(Color(1.0, 0.8, 0.45), gate_flash * 0.8))
	# Fire turning towards the middle
	for arm in 5:
		var swirl := PackedVector2Array()
		for i in 12:
			var t := i / 11.0
			swirl.append(middle + Vector2.from_angle(TAU * arm / 5.0 + time * 0.9 + t * 2.4) * big * (0.95 - t * 0.85))
		draw_polyline(swirl, Color(1.0, 0.42, 0.14, 0.4), 7.0)
		draw_polyline(swirl, Color(1.0, 0.75, 0.35, 0.4), 2.5)
	# Flames all the way around, licking upwards
	for layer in 2:
		var color := Color(0.95, 0.32, 0.1) if layer == 0 else Color(1.0, 0.74, 0.28)
		for i in 26:
			var angle := TAU * i / 26.0
			var out := Vector2.from_angle(angle)
			var foot := middle + out * big
			var high := (19.0 + sin(time * 9.0 + i * 2.3) * 7.0 + gate_flash * 24.0) * (1.0 if layer == 0 else 0.55) * gate
			var side := out.orthogonal() * (11.0 if layer == 0 else 6.0) * gate
			draw_colored_polygon(PackedVector2Array([foot - side - out * 5.0, foot + side - out * 5.0,
				foot + (out + Vector2(0, -0.9)).limit_length(1.4) * high]), color)
	draw_polyline(inside + PackedVector2Array([inside[0]]), Color(1.0, 0.9, 0.6), 3.0)


func _draw() -> void:
	if gate > 0.05:
		_draw_gate()
	var iron := Color(0.36, 0.36, 0.5)
	var glass := Color(1.0, 0.75, 0.35) if lit else Color(0.13, 0.15, 0.25)
	draw_rect(Rect2(-44, -14, 88, 14), iron)
	draw_rect(Rect2(-32, -126, 64, 112), glass)
	if lit:
		var sway := sin(time * 5.0) * 5.0
		draw_colored_polygon(PackedVector2Array([Vector2(-18, -34), Vector2(0, -20),
			Vector2(18, -34), Vector2(9, -66), Vector2(sway, -104), Vector2(-10, -66)]), Color(1.0, 0.97, 0.8))
	else:
		draw_line(Vector2(0, -14), Vector2(0, -40), iron, 4.0)
	for x in [-32.0, -11.0, 11.0, 32.0]:
		draw_line(Vector2(x, -126), Vector2(x, -14), iron, 5.0)
	draw_colored_polygon(PackedVector2Array([Vector2(-46, -124), Vector2(46, -124),
		Vector2(18, -152), Vector2(-18, -152)]), iron)
	draw_arc(Vector2(0, -162), 12.0, 0, TAU, 20, iron, 4.0)
	var top := -188.0 if not gate_open else -236.0
	if near:
		var words := "Hit it: save      E: change gear"
		if player.can_gate > 0:
			words += "      T: travel" if gate_open else "      T: open a Firegate"
		_write(words, top, 18, Color(1, 0.95, 0.82))
	if saved_words != "" and saved_left > 0.0:
		var gone := 1.4 - saved_left
		draw_arc(Vector2(0, -76), 60.0 + gone * 110.0, 0, TAU, 40, Color(1.0, 0.85, 0.45, minf(saved_left, 1.0) * 0.6), 4.0)
		_write(saved_words, top - 26.0 - gone * 22.0, 26, Color(1.0, 0.85, 0.4, minf(saved_left * 2.0, 1.0)))


func _write(words: String, y: float, big: int, color: Color) -> void:
	var font := ThemeDB.fallback_font
	draw_string_outline(font, Vector2(-300, y), words, HORIZONTAL_ALIGNMENT_CENTER, 600, big, 6, Color(0.1, 0.06, 0.1, color.a))
	draw_string(font, Vector2(-300, y), words, HORIZONTAL_ALIGNMENT_CENTER, 600, big, color)
