extends "res://widgets/widget.gd"


func _draw() -> void:
	draw_texture_rect(preload("res://Textures/sonicringstolen.png"), Rect2(0, 0, 64, 64), false)
	label("RINGS %03d" % score,70,47,39,GOLD)
