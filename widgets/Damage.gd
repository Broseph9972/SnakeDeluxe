extends "res://widgets/widget.gd"


func _draw() -> void:
	label("%d%%" % mini(score * 13, 999), 0, 92, 86 + int(pulse * 10), WHITE.lerp(RED, minf(score / 8.0, 1)))
