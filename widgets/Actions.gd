extends "res://widgets/widget.gd"

const SHEET := preload("res://Textures/stolen understale sprites.png")
const BUTTON_ROWS := [111, 9, 212, 313]


func _draw() -> void:
	for i in BUTTON_ROWS.size():
		var source := Rect2(8, BUTTON_ROWS[i], 110, 42)
		draw_texture_rect_region(SHEET, Rect2(3 + 150 * i, 2, 144, 55), source)
