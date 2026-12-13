extends "res://widgets/widget.gd"


func _draw() -> void:
	draw_colored_polygon(PackedVector2Array([Vector2(0,18),Vector2(982,0),Vector2(933,156),Vector2(50,173)]),Color("148cf6"))
	label("#1",79,127,108,GOLD)
	label("VICTORY ROYALE",251,116,76)
