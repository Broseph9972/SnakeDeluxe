extends "res://widgets/widget.gd"


func _draw() -> void:
	label("Malus, Last Fruit of the Orchard",12,39,35)
	box(0,52,982,24,GOLD)
	box(3,55,976,18,INK)
	box(3,55,976*(1-score%20/20.0),18,Color("bb2132"))
