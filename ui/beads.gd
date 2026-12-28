extends Node2D
## How many wax beads Wick has. Enemies drop them, and the smith wants them.

var beads := 0
var pop := 0.0
var gained := 0


func show_beads(new_count: int) -> void:
	if new_count != beads:
		gained = new_count - beads
		pop = 1.0
	beads = new_count


func _process(delta: float) -> void:
	pop = maxf(pop - delta * 0.8, 0.0)
	queue_redraw()


func _draw() -> void:
	var font := ThemeDB.fallback_font
	draw_circle(Vector2(0, 0), 9.0 + pop * 3.0, Color(0.72, 0.58, 0.44))
	draw_circle(Vector2(0, 0), 7.0 + pop * 3.0, Color(0.96, 0.86, 0.66))
	draw_circle(Vector2(-2, -2), 2.5, Color.WHITE)
	draw_string(font, Vector2(18, 8), str(beads), HORIZONTAL_ALIGNMENT_LEFT, -1, 22, Color(1, 0.93, 0.8))
	if pop > 0.0 and gained != 0:
		draw_string(font, Vector2(66, 8 - (1.0 - pop) * 14.0), "%+d" % gained, HORIZONTAL_ALIGNMENT_LEFT, -1, 20, Color(1, 0.85, 0.5, pop))
