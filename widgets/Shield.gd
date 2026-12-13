extends "res://widgets/widget.gd"


func _draw() -> void:
	bar(1-pulse*0.8,ICE)
	for i in 12:
		box(24*i+10,4,3,31,Color("295373"))
