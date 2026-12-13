extends "res://widgets/widget.gd"


func _draw() -> void:
	box(0,0,1600,176,Color("090304df"))
	draw_string(get_theme_default_font(), Vector2(0,128), "Y O U   D I E D", HORIZONTAL_ALIGNMENT_CENTER, 1600, 105, Color("cb2626"))
