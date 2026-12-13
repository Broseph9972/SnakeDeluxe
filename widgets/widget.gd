extends Control

@export var unlock := 0
var score := 0
var progress := 0.0
var heading := Vector2.RIGHT
var pulse := 0.0
var clock := 0.0
const INK := Color("10111d")
const GOLD := Color("ffcf44")
const RED := Color("ff374d")
const ICE := Color("80ecff")
const WHITE := Color.WHITE


func refresh(total: int, elapsed: float, direction: Vector2) -> void:
	if total > score:
		pulse = 1.0
	score = total
	progress = elapsed
	heading = direction
	visible = score >= 6 + unlock
	queue_redraw()


func _process(delta: float) -> void:
	clock += delta
	if pulse > 0:
		pulse = maxf(0, pulse - delta)
		queue_redraw()


func box(x: float, y: float, w: float, h: float, color: Color) -> void:
	draw_rect(Rect2(x,y,w,h), color)


func label(value: String, x: float, baseline: float, height: int, color := WHITE) -> void:
	var font := get_theme_default_font()
	var point := Vector2(x,baseline)
	draw_string_outline(font,point,value,HORIZONTAL_ALIGNMENT_LEFT,-1,height,9,INK)
	draw_string(font,point,value,HORIZONTAL_ALIGNMENT_LEFT,-1,height,color)


func disc(x: float, y: float, radius: float, color: Color) -> void:
	draw_circle(Vector2(x,y),radius,color)


func bar(amount: float, color: Color) -> void:
	draw_rect(Rect2(Vector2.ZERO,size),INK)
	box(5,5,(size.x-10)*clampf(amount,0,1),size.y-10,color)
	draw_rect(Rect2(Vector2.ZERO,size),WHITE,false,2)
