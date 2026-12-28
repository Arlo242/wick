extends CanvasLayer
## Everything drawn on top of the game: flames, room names, messages.

@onready var black: ColorRect = $Black
@onready var title_label: Label = $Title
@onready var ending: Label = $Ending
@onready var paused: ColorRect = $Paused
var title_tween: Tween


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause"):
		get_tree().paused = not get_tree().paused
		paused.visible = get_tree().paused


func show_health(health: int, max_health: int) -> void:
	$Flames.health = health
	$Flames.max_health = max_health
	$Flames.queue_redraw()


func show_embers(embers: int, max_embers: int) -> void:
	$Embers.embers = embers
	$Embers.max_embers = max_embers
	$Embers.per_heal = $"../Player".embers_to_heal
	$Embers.queue_redraw()


func show_title(text: String) -> void:
	title_label.text = text
	title_label.modulate.a = 0.0
	if title_tween:
		title_tween.kill()
	title_tween = create_tween()
	title_tween.tween_property(title_label, "modulate:a", 1.0, 0.8).set_delay(0.3)
	title_tween.tween_property(title_label, "modulate:a", 0.0, 1.0).set_delay(1.6)


func show_ending() -> void:
	ending.modulate.a = 0.0
	ending.show()
	create_tween().tween_property(ending, "modulate:a", 1.0, 1.5).set_delay(0.8)


func hide_ending() -> void:
	ending.hide()


func fade_to_black() -> void:
	var tween := create_tween()
	tween.tween_property(black, "modulate:a", 1.0, 0.22)
	await tween.finished


func fade_from_black() -> void:
	black.modulate.a = 1.0
	create_tween().tween_property(black, "modulate:a", 0.0, 0.4)
