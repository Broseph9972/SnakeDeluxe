class_name Head extends SnakePart

const MOUTH_OPEN_TEXTURE := preload("res://Textures/Mouth Open.png")
const BLINK_TEXTURE := preload("res://Textures/Blink.png")
const BLINK_INTERVAL := 3.0
const BLINK_DURATION := 0.12
const BITE_DURATION := 0.10

var mouth_open := false
var blink_elapsed := 0.0
var bite_remaining := 0.0

@onready var sprite: Sprite2D = $Sprite2D
@onready var neutral_texture := sprite.texture


func _process(delta: float) -> void:
	blink_elapsed = fmod(blink_elapsed + delta, BLINK_INTERVAL)
	bite_remaining = maxf(0.0, bite_remaining - delta)
	update_expression()


func set_mouth_open(open: bool) -> void:
	mouth_open = open
	update_expression()


func show_bite() -> void:
	bite_remaining = BITE_DURATION
	update_expression()


func update_expression() -> void:
	if mouth_open or bite_remaining > 0.0:
		sprite.texture = MOUTH_OPEN_TEXTURE
	elif blink_elapsed >= BLINK_INTERVAL - BLINK_DURATION:
		sprite.texture = BLINK_TEXTURE
	else:
		sprite.texture = neutral_texture
