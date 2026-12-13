extends GP

const LENGTH := 28
const ROUTE := [
	Vector2.RIGHT * 11,
	Vector2.UP * 7,
	Vector2.LEFT * 6,
	Vector2.DOWN * 4,
	Vector2.RIGHT * 9,
]

var leg := 0
var steps := 0
var wait_left := 0.0


func _ready() -> void:
	hud.hide()
	apple.hide()
	head.position = Vector2(bounds.x_min - CELL_SIZE, bounds.y_min + 13 * CELL_SIZE)
	head.rotation = PI
	for i in range(1, LENGTH):
		var segment := make_body_segment()
		segment.position = head.position - Vector2.RIGHT * CELL_SIZE * i
		segment.rotation = PI
		segment.texture = TAIL_TEXTURE if i == LENGTH - 1 else BODY_TEXTURE
		body.append(segment)


func _physics_process(delta: float) -> void:
	if leg == ROUTE.size():
		super(delta)
		return
	if wait_left > 0:
		wait_left -= delta
		return

	time_since_last_move += delta * speed
	if time_since_last_move < tbm:
		return
	time_since_last_move -= tbm

	var path: Vector2 = ROUTE[leg]
	var previous := move_dir
	move_dir = path.normalized()
	head.moveto(head.position + move_dir * CELL_SIZE)
	head.rotation = Vector2.LEFT.angle_to(move_dir)
	update_body(previous, false)
	steps += 1
	if steps == int(path.length()):
		steps = 0
		leg += 1
		if leg == 1:
			# The remaining route lasts 3.4 seconds, just under the intro length.
			$IntroMusic.play()
		elif move_dir == Vector2.DOWN:
			wait_left = 0.8
		elif leg == ROUTE.size() - 1:
			var fade := create_tween().set_parallel()
			fade.tween_property($Caption/Message, "modulate:a", 0.0, 0.6)
			fade.tween_property($Caption/Wish, "modulate:a", 0.0, 0.6).set_delay(0.25)
		elif leg == ROUTE.size():
			$Caption.hide()
			var music: AudioStreamPlayer = $Music
			var level := music.volume_linear
			music.volume_linear = 0.0
			start_round()
			var blend := create_tween().set_parallel()
			blend.tween_property($IntroMusic, "volume_linear", 0.0, 0.07)
			blend.tween_property(music, "volume_linear", level, 0.07)
			hud.show()
			apple.modulate.a = 0.0
			create_tween().tween_property(apple, "modulate:a", 1.0, 0.15)


func _unhandled_input(event: InputEvent) -> void:
	if leg == ROUTE.size():
		super(event)
	elif event.is_action_pressed("ui_cancel"):
		get_tree().change_scene_to_file("res://main.tscn")
