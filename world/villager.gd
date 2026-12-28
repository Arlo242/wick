@tool
extends Node2D
## A candle person Wick can talk to. Type what they say in "lines", one box
## of talk per entry. Their looks can all be changed in the Inspector.

@export var villager_name := "Villager"
@export var lines: PackedStringArray = ["Hello!"]
## What they say after the first talk. Leave empty to repeat the first lines.
@export var later_lines: PackedStringArray = []
## Turn on to open the shop after they talk.
@export var has_shop := false
## Turn on if talking to them fills up all of Wick's flames.
@export var heals := false

@export_group("Looks")
@export var wax := Color(0.9, 0.75, 0.62)
@export var flame := Color(1.0, 0.6, 0.2)
@export var tall := 44.0
@export var wide := 30.0
@export_enum("none", "hood", "apron", "bow") var wears := "none"

var time := 0.0
var near := false
var facing := -1.0


func _ready() -> void:
	time = position.x


func _physics_process(_delta: float) -> void:
	if Engine.is_editor_hint():
		return
	var player := get_tree().get_first_node_in_group("player")
	if player == null:
		return
	var gap: Vector2 = player.global_position - global_position
	near = absf(gap.x) < 75.0 and absf(gap.y) < 50.0 and not player.frozen
	if absf(gap.x) < 260.0 and gap.x != 0.0:
		facing = signf(gap.x)
	if near and player.is_on_floor() and Input.is_action_just_pressed("aim_up"):
		_talk(player)


func _talk(player: Node2D) -> void:
	var main := get_tree().get_first_node_in_group("main")
	var met_before: bool = main.is_finished("met " + villager_name)
	var words := later_lines if met_before and not later_lines.is_empty() else lines
	main.finish("met " + villager_name)
	if heals:
		player.refill()
	Sfx.play("talk")
	get_tree().call_group("hud", "start_talk", villager_name, words, has_shop)


func _process(delta: float) -> void:
	time += delta
	queue_redraw()


func _draw() -> void:
	var ink := Color(0.13, 0.09, 0.12)
	var sway := sin(time * 1.8) * 1.5
	var top := -tall + absf(sin(time * 1.8)) * 1.5
	var half := wide / 2.0
	for side in [-0.5, 0.5]:
		draw_circle(Vector2(side * half, -3), 5.0, ink)
	# Body, wider at the bottom where the wax has pooled
	draw_colored_polygon(PackedVector2Array([Vector2(-half + 2, top), Vector2(half - 2, top),
		Vector2(half, top + 5), Vector2(half + 2, -14), Vector2(half + 6, -5), Vector2(-half - 6, -5),
		Vector2(-half - 2, -14), Vector2(-half, top + 5)]), wax)
	draw_rect(Rect2(-half, top + 5, wide * 0.22, -top - 12), wax.darkened(0.2))
	draw_circle(Vector2(half - 5, top + 7), 4.0, wax.lightened(0.15))
	if wears == "hood":
		draw_colored_polygon(PackedVector2Array([Vector2(-half - 5, top + 34), Vector2(-half - 4, top + 2),
			Vector2(0, top - 8), Vector2(half + 4, top + 2), Vector2(half + 5, top + 34),
			Vector2(half - 1, top + 34), Vector2(half - 2, top + 8), Vector2(-half + 2, top + 8), Vector2(-half + 1, top + 34)]), Color(0.36, 0.3, 0.5))
	elif wears == "apron":
		draw_rect(Rect2(-half + 3, top + tall * 0.55, wide - 6, tall * 0.34), Color(0.36, 0.24, 0.2))
		draw_line(Vector2(-half, top + tall * 0.55), Vector2(half, top + tall * 0.55), Color(0.26, 0.17, 0.15), 3.0)
	elif wears == "bow":
		draw_colored_polygon(PackedVector2Array([Vector2(-9, top + tall * 0.66 - 5),
			Vector2(0, top + tall * 0.66), Vector2(-9, top + tall * 0.66 + 5)]), Color(0.85, 0.3, 0.45))
		draw_colored_polygon(PackedVector2Array([Vector2(9, top + tall * 0.66 - 5),
			Vector2(0, top + tall * 0.66), Vector2(9, top + tall * 0.66 + 5)]), Color(0.85, 0.3, 0.45))
	# Face
	var eyes := top + tall * 0.36
	var blink := fmod(time, 3.8) > 3.65
	for x in [-4.0, 4.0]:
		var eye := Vector2(facing * 3.0 + x, eyes)
		if blink:
			draw_line(eye + Vector2(-2, 0), eye + Vector2(2, 0), ink, 2.0)
		else:
			draw_circle(eye, 2.6, ink)
	draw_arc(Vector2(facing * 3.0, eyes + 5), 3.0, 0.2, PI - 0.2, 8, ink, 1.5)
	# Flame
	var tip := top - 24.0 + sin(time * 13.0) * 1.5
	draw_line(Vector2(0, top), Vector2(0, top - 5), ink, 2.0)
	draw_circle(Vector2(0, top - 8), 6.5, flame)
	draw_colored_polygon(PackedVector2Array([Vector2(-6.2, top - 10), Vector2(6.2, top - 10), Vector2(sway, tip)]), flame)
	draw_circle(Vector2(0, top - 7), 3.2, Color(1.0, 0.96, 0.75))
	if near:
		var font := ThemeDB.fallback_font
		draw_string_outline(font, Vector2(-100, top - 40), "Up / W to talk", HORIZONTAL_ALIGNMENT_CENTER, 200, 18, 6, Color(0.1, 0.06, 0.1))
		draw_string(font, Vector2(-100, top - 40), "Up / W to talk", HORIZONTAL_ALIGNMENT_CENTER, 200, 18, Color(1, 0.95, 0.82))
