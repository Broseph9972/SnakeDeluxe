extends "res://widgets/widget.gd"


func _draw() -> void:
	bar(progress,Color.GREEN_YELLOW)
	label("%d%%" % floori(progress*100),205,27,32)
