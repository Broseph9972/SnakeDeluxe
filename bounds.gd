class_name bounds extends Node2D

@onready var low_right: Marker2D = $LowRight
@onready var up_left: Marker2D = $UpLeft

var x_max: float
var x_min: float
var y_max: float
var y_min: float

func _ready() -> void:
	x_max = low_right.position.x
	x_min = up_left.position.x
	y_max = low_right.position.y
	y_min = up_left.position.y

func wrap_vector(v: Vector2) -> Vector2:
	return Vector2(
		wrapf(v.x, x_min, x_max),
		wrapf(v.y, y_min, y_max)
	)
