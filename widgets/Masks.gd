extends "res://widgets/widget.gd"


func _draw() -> void:
	for i in 5:
		var c := WHITE if i < ceili(5*(1-progress)) else Color.DIM_GRAY
		draw_texture_rect(preload("res://Textures/HKMask.png"), Rect2(6 + i * 62, 5, 48, 48), false, c)
