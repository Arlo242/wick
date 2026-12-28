@tool
extends PointLight2D
## A soft round light. Change "radius" to make it bigger or smaller.

static var picture: GradientTexture2D  # one picture shared by every glow

@export var radius := 200.0:
	set(value):
		radius = value
		texture_scale = radius / 128.0


func _ready() -> void:
	if picture == null:
		var fade := Gradient.new()
		fade.offsets = PackedFloat32Array([0.0, 0.35, 1.0])
		fade.colors = PackedColorArray([Color.WHITE, Color(0.42, 0.42, 0.42), Color.BLACK])
		picture = GradientTexture2D.new()
		picture.gradient = fade
		picture.width = 256
		picture.height = 256
		picture.fill = GradientTexture2D.FILL_RADIAL
		picture.fill_from = Vector2(0.5, 0.5)
		picture.fill_to = Vector2(1.0, 0.5)
	texture = picture
	texture_scale = radius / 128.0
