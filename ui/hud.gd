extends CanvasLayer
## Everything drawn on top of the game: flames, room names, messages, the map.

@onready var black: ColorRect = $Black
@onready var title_label: Label = $Title
@onready var ending: Label = $Ending
@onready var paused: ColorRect = $Paused
var title_tween: Tween
var message_tween: Tween
var game_finished := false
var sure_about_restart := false
@onready var pause_words: String = $Paused/Text.text


func _ready() -> void:
	add_to_group("hud")


func _unhandled_input(event: InputEvent) -> void:
	if $Talk.use_input(event) or $Map.use_input(event):
		return
	if event.is_action_pressed("pause"):
		get_tree().paused = not get_tree().paused
		paused.visible = get_tree().paused
		sure_about_restart = false
		$Paused/Text.text = pause_words
		_show_volume()
	elif paused.visible and not sure_about_restart and _change_volume(event):
		_show_volume()
	# R only works while paused or at the end, so it can't be pressed by accident.
	elif event.is_action_pressed("restart") and (get_tree().paused or game_finished):
		if not game_finished and not sure_about_restart:
			sure_about_restart = true
			$Paused/Volume.hide()
			$Paused/Text.text = "START AGAIN?\n\nThis erases your saved game.\n\nR: yes, start from the beginning\nEsc: no, keep playing"
			return
		get_tree().paused = false
		paused.hide()
		get_parent().restart()


## While paused: left and right for the music, up and down for the sounds.
func _change_volume(event: InputEvent) -> bool:
	for key in [["move_left", -1], ["move_right", 1]]:
		if event.is_action_pressed(key[0]):
			Music.change_music_volume(key[1])
			return true
	for key in [["aim_down", -1], ["aim_up", 1]]:
		if event.is_action_pressed(key[0]):
			Music.change_sound_volume(key[1])
			Sfx.play("clink")
			return true
	return false


func _show_volume() -> void:
	$Paused/Volume.show()
	$Paused/Volume.text = "Music (left / right):  %s\nSounds (up / down):  %s" % [_dots(Music.music_volume), _dots(Music.sound_volume)]


func _dots(volume: int) -> String:
	return "●".repeat(volume) + "○".repeat(10 - volume)


func show_health(health: int, max_health: int) -> void:
	$Flames.health = health
	$Flames.max_health = max_health
	$Flames.queue_redraw()


func show_embers(embers: int, max_embers: int) -> void:
	$Embers.embers = embers
	$Embers.max_embers = max_embers
	$Embers.per_heal = $"../Player".embers_to_heal
	$Embers.queue_redraw()


func show_beads(beads: int) -> void:
	$Beads.show_beads(beads)


## Villagers call this.
func start_talk(who: String, words: PackedStringArray, shop: String) -> void:
	_hide_message()
	$Talk.start(who, words, shop)


## Lit lanterns call this.
func start_equip(saved: bool) -> void:
	_hide_message()
	$Talk.start_equip(saved)


func show_title(text: String) -> void:
	title_label.text = text
	title_label.modulate.a = 0.0
	if title_tween:
		title_tween.kill()
	title_tween = create_tween()
	title_tween.tween_property(title_label, "modulate:a", 1.0, 0.8).set_delay(0.3)
	title_tween.tween_property(title_label, "modulate:a", 0.0, 1.0).set_delay(1.6)


func show_message(text: String, stay := false) -> void:
	game_finished = stay
	ending.text = text
	ending.modulate.a = 0.0
	ending.show()
	if title_tween:
		title_tween.kill()
		title_label.modulate.a = 0.0
	if message_tween:
		message_tween.kill()
	message_tween = create_tween()
	message_tween.tween_property(ending, "modulate:a", 1.0, 0.8).set_delay(0.3)
	if not stay:
		message_tween.tween_property(ending, "modulate:a", 0.0, 1.0).set_delay(4.0)


## how_much goes from 1 (full health) to 0. At 0 the bar goes away.
func show_boss(boss_name: String, how_much: float) -> void:
	$Boss.visible = how_much > 0.0
	$Boss/Name.text = boss_name
	$Boss/Left.size.x = $Boss/Back.size.x * how_much


## So a fading message doesn't show behind the talk box.
func _hide_message() -> void:
	if not game_finished:
		ending.hide()


func clear_room_messages() -> void:
	if message_tween:
		message_tween.kill()
	game_finished = false
	ending.hide()
	$Boss.hide()


func fade_to_black() -> void:
	var tween := create_tween()
	tween.tween_property(black, "modulate:a", 1.0, 0.22)
	await tween.finished


func fade_from_black() -> void:
	black.modulate.a = 1.0
	create_tween().tween_property(black, "modulate:a", 0.0, 0.4)
