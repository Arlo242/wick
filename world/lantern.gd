extends Area2D
## Strike it with the match to light it. Once it is lit, Wick can stand by it
## and press E to rest: that fills his flames, saves the game and lets him
## change gear. Lanterns are the only places where the game is saved.

@export_multiline var message := "A lantern is lit."
## Turn this on for the last lantern in the game.
@export var is_the_end := false

var lit := false
var time := 0.0
var near := false


func _ready() -> void:
	var main := get_tree().get_first_node_in_group("main")
	if main and main.is_finished("lantern"):
		lit = true
		$Glow.energy = 0.9
		get_parent().brighten.call_deferred(true)


func take_hit(_damage: int, _direction: Vector2) -> void:
	if lit:
		return
	lit = true
	Sfx.play("lantern")
	create_tween().tween_property($Glow, "energy", 0.9, 1.2)
	get_parent().brighten()
	get_tree().call_group("main", "lantern_lit", message, is_the_end)


func _physics_process(_delta: float) -> void:
	var player := get_tree().get_first_node_in_group("player")
	if player == null:
		return
	var gap: Vector2 = player.global_position - global_position
	near = lit and absf(gap.x) < 100.0 and absf(gap.y) < 160.0 and not player.frozen
	if near and player.wants_to_talk():
		Sfx.play("heal")
		player.refill()
		var saved: bool = get_tree().get_first_node_in_group("main").save_at_lantern()
		get_tree().call_group("hud", "start_equip", saved)


func _process(delta: float) -> void:
	time += delta
	queue_redraw()


func _draw() -> void:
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
	if near:
		var font := ThemeDB.fallback_font
		draw_string_outline(font, Vector2(-120, -188), "Press E to rest and save", HORIZONTAL_ALIGNMENT_CENTER, 240, 18, 6, Color(0.1, 0.06, 0.1))
		draw_string(font, Vector2(-120, -188), "Press E to rest and save", HORIZONTAL_ALIGNMENT_CENTER, 240, 18, Color(1, 0.95, 0.82))
