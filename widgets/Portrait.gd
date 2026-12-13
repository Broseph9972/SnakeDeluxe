extends "res://widgets/widget.gd"

const SHEET := preload("res://Textures/doom-frames.png")
const FRAME_COUNT := 76
const FPS := 10


func _process(delta: float) -> void:
	if not visible:
		clock = 0.0
		return
	var previous := int(clock * FPS)
	super(delta)
	if int(clock * FPS) != previous:
		queue_redraw()


func _draw() -> void:
	var frame := int(clock * FPS) % FRAME_COUNT
	var row := floori(frame / 8.0)
	var source := Rect2(frame % 8 * 200, row * 147, 200, 147)
	draw_texture_rect_region(SHEET, Rect2(Vector2.ZERO, size), source)
