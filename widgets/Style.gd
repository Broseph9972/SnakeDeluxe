extends "res://widgets/widget.gd"


func _draw() -> void:
	label(["D","C","B","A","S","SS","SSS"][mini(floori(score / 3.0),6)],10,87,87,GOLD)
	box(0,101,290,8,RED)
	label("+ CRUNCH x%d" % score,0,150,32,ICE)
	if pulse > 0:
		label("+ FRESH",0,190,32,RED)
