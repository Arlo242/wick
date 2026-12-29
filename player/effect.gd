extends Node2D
## Something that sticks to an enemy for a while: "burn" from the Fire Staff
## or "ice" from the Ice Staff.

const BURN_EVERY := 0.8

var kind := "burn"
var left := 3.0             # burns still to come, or seconds of ice
var wait := BURN_EVERY
var time := 0.0


func _ready() -> void:
	z_index = 3
	if kind == "ice":
		# A frozen enemy can't move, and touching it is safe
		get_parent().set_physics_process(false)
		get_parent().add_to_group("frozen")


func _physics_process(delta: float) -> void:
	time += delta
	var enemy := get_parent()
	if enemy.dead:
		queue_free()
		return
	if kind == "ice":
		left -= delta
		if left <= 0.0:
			enemy.set_physics_process(true)
			enemy.remove_from_group("frozen")
			Sfx.play("clink")
			queue_free()
		return
	wait -= delta
	if wait <= 0.0:
		wait = BURN_EVERY
		left -= 1.0
		enemy.take_hit(1, Vector2.ZERO)
		if left <= 0.0:
			queue_free()


func _process(_delta: float) -> void:
	queue_redraw()


func _draw() -> void:
	if kind == "ice":
		var shake := sin(time * 60.0) * 2.0 if left < 0.5 else 0.0
		var block := PackedVector2Array([Vector2(-34 + shake, 4), Vector2(-38 + shake, -34), Vector2(-20 + shake, -62), Vector2(16 + shake, -66), Vector2(38 + shake, -40), Vector2(33 + shake, 4)])
		draw_colored_polygon(block, Color(0.6, 0.88, 1.0, 0.5))
		block.append(block[0])
		draw_polyline(block, Color(0.92, 1.0, 1.0, 0.95), 3.0)
		draw_line(Vector2(-22 + shake, -46), Vector2(-26 + shake, -16), Color(1, 1, 1, 0.8), 4.0)
		draw_line(Vector2(8 + shake, -56), Vector2(20 + shake, -44), Color(1, 1, 1, 0.6), 3.0)
		return
	var big := 1.8 if "hits_to_stun" in get_parent() else 1.0
	for i in 6:
		var x := (i - 2.5) * 10.0 * big
		var tall := (20.0 + sin(time * 13.0 + i * 2.0) * 7.0) * big
		var foot := Vector2(x, -10.0 * big - fmod(i * 17.0, 24.0) * big)
		draw_colored_polygon(PackedVector2Array([foot + Vector2(-6 * big, 0), foot + Vector2(sin(time * 9.0 + i) * 4.0, -tall), foot + Vector2(6 * big, 0)]), Color(1.0, 0.45, 0.12, 0.85))
		draw_colored_polygon(PackedVector2Array([foot + Vector2(-3 * big, 0), foot + Vector2(0, -tall * 0.55), foot + Vector2(3 * big, 0)]), Color(1.0, 0.9, 0.5, 0.95))
