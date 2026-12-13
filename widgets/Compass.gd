extends "res://widgets/widget.gd"


func _draw() -> void:
	box(0,22,490,5,INK)
	draw_line(Vector2(0,23),Vector2(490,23),WHITE,2)
	var index := roundi(heading.angle()/ (PI/2))
	for i in range(-2,3):
		var x := 245+i*112
		label(["E","S","W","N"][posmod(index+i,4)],x-13,37,34)
		draw_line(Vector2(x+46,14),Vector2(x+46,32),WHITE,3)
	draw_colored_polygon(PackedVector2Array([Vector2(233,44),Vector2(257,44),Vector2(245,57)]),GOLD)
