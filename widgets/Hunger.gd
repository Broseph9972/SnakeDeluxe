extends "res://widgets/widget.gd"


func _draw() -> void:
	# the drumsticks are baked into the hotbar png
	for i in score % 5:
		draw_texture_rect_region(preload("res://Textures/minecraft-hotbar.png"),
			Rect2(i * 48, 0, 42, 42), Rect2(832 + i * 64, 16, 56, 56), Color(0, 0, 0, 0.8))
