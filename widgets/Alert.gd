extends "res://widgets/widget.gd"


func _process(delta: float) -> void:
	super(delta)
	if visible:
		queue_redraw()


func _draw() -> void:
	if pulse > 0 or fmod(clock,4.0)<0.65:
		draw_texture_rect(preload("res://Textures/!.png"), Rect2(19, 4, 60, 160), false)
