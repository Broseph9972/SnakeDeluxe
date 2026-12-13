extends "res://widgets/widget.gd"


func _draw() -> void:
	label("magic regenerating apple", 12, 48, 48)
	box(0, 56, size.x, 40, GOLD)
	box(4, 60, size.x - 8, 32, INK)
	var health := 1.0 - score % 20 / 20.0
	box(6, 62, (size.x - 12) * health, 28, Color("bb2132"))
