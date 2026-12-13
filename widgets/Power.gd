extends "res://widgets/widget.gd"

const FRAMES := [
	preload("res://Textures/sm64 power meter1.png"),
	preload("res://Textures/sm64 power meter2.png"),
	preload("res://Textures/sm64 power meter3.png"),
	preload("res://Textures/sm64 power meter4.png"),
	preload("res://Textures/sm64 power meter5.png"),
	preload("res://Textures/sm64 power meter6.png"),
	preload("res://Textures/sm64 power meter7.png"),
	preload("res://Textures/sm64 power meter8.png"),
	preload("res://Textures/sm64 power meter9.png"),
]


func _draw() -> void:
	var power := clampi(ceili((1.0 - progress) * 8), 0, 8)
	draw_texture_rect(FRAMES[power], Rect2(6, 6, 192, 192), false)
