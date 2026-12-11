class_name SnakePart extends Area2D

var last_position:Vector2

func moveto(newpos:Vector2):
	last_position = self.position
	self.position = newpos
