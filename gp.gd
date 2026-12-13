class_name GP extends Node2D

const CELL_SIZE := 40
const START_LENGTH := 5
const PLAYTEST_SETTINGS := preload("res://playtest_settings.gd")
const HUD_SCRIPT := preload("res://hud.gd")
const BODY_TEXTURE := preload("res://Textures/MidBody.png")
const LEFT_TURN_TEXTURE := preload("res://Textures/Left.png")
const RIGHT_TURN_TEXTURE := preload("res://Textures/Right.png")
const TAIL_TEXTURE := preload("res://Textures/Tail.png")
const MOVE_ACTIONS := {
	&"ui_up": Vector2.UP,
	&"ui_right": Vector2.RIGHT,
	&"ui_left": Vector2.LEFT,
	&"ui_down": Vector2.DOWN,
}

var tbm: float = 1000.0
var time_since_last_move: float = 0
var speed: float = 10000.0
var move_dir := Vector2.RIGHT
var pending_direction := Vector2.ZERO
var body: Array[Sprite2D] = []
var apples_eaten := 0
var round_time_left := 0.0

@onready var head: Head = %Head as Head
@onready var bounds: bounds = %Bounds as bounds
@onready var apple: Sprite2D = $Apple
@onready var body_layer: Node2D = $Body
@onready var hud: HUD_SCRIPT = $HUD


func _ready() -> void:
	head.rotation = Vector2.LEFT.angle_to(move_dir)
	for index in range(1, START_LENGTH):
		var segment := make_body_segment()
		segment.position = bounds.wrap_vector(head.position - move_dir * CELL_SIZE * index)
		segment.rotation = head.rotation
		segment.texture = TAIL_TEXTURE if index == START_LENGTH - 1 else BODY_TEXTURE
		body.append(segment)
	start_round()


func start_round() -> void:
	$Music.play()
	var settings := PLAYTEST_SETTINGS.read()
	round_time_left = settings["round_seconds"]
	hud.start_round(
		settings["star_thresholds"], settings["apples_per_hud_item"],
		ceili(round_time_left), settings["apples_per_full_soul"]
	)
	spawn_apple()
	update_head_mouth()
	hud.track_board(head.global_position, apple.global_position)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		get_tree().change_scene_to_file("res://main.tscn")
		return
	if hud.style_hint.visible:
		return
	if round_time_left <= 0.0:
		if event is InputEventKey and event.pressed and not event.echo and event.physical_keycode == KEY_R:
			get_tree().change_scene_to_file("res://gp.tscn")
		return
	if pending_direction != Vector2.ZERO:
		return

	for action in MOVE_ACTIONS:
		var direction: Vector2 = MOVE_ACTIONS[action]
		if event.is_action_pressed(action) and move_dir.dot(direction) == 0.0:
			pending_direction = direction
			update_head_mouth()
			return


func _physics_process(delta: float) -> void:
	if hud.style_hint.visible:
		return
	var previous_seconds := ceili(round_time_left)
	round_time_left = maxf(0.0, round_time_left - delta)
	var seconds := ceili(round_time_left)
	if seconds != previous_seconds:
		hud.set_time_left(seconds)
	if round_time_left == 0.0:
		set_physics_process(false)
		hud.show_round_end()
		return

	time_since_last_move += delta * speed
	if time_since_last_move >= tbm:
		update_snake()
		time_since_last_move -= tbm


func update_snake() -> void:
	var previous_direction := move_dir
	if pending_direction != Vector2.ZERO:
		move_dir = pending_direction
		pending_direction = Vector2.ZERO

	var next_position := next_head_position()
	var ate_apple := apple.visible and next_position == apple.position
	head.moveto(next_position)
	head.rotation = Vector2.LEFT.angle_to(move_dir)

	update_body(previous_direction, ate_apple)
	if apple.visible:
		var span := Vector2(bounds.x_max - bounds.x_min, bounds.y_max - bounds.y_min)
		hud.style.record_step(
			Vector2i(head.last_position / CELL_SIZE), Vector2i(head.position / CELL_SIZE),
			Vector2i(apple.position / CELL_SIZE), Vector2i(span / CELL_SIZE),
			int(previous_direction.cross(move_dir))
		)
	if ate_apple:
		apples_eaten += 1
		hud.set_apples_eaten(apples_eaten)
		spawn_apple()
		head.show_bite()
	update_head_mouth()
	hud.track_board(head.global_position, apple.global_position)


func next_head_position() -> Vector2:
	return bounds.wrap_vector(head.position + move_dir * CELL_SIZE)


func update_head_mouth() -> void:
	head.set_mouth_open(
		pending_direction == Vector2.ZERO and apple.visible and next_head_position() == apple.position
	)


func update_body(previous_direction: Vector2, grew: bool) -> void:
	if grew:
		body.push_front(make_body_segment())
	elif not body.is_empty():
		body.push_front(body.pop_back())

	if body.is_empty():
		return

	var neck := body[0]
	neck.position = head.last_position
	neck.rotation = Vector2.LEFT.angle_to(previous_direction)
	var turn := previous_direction.cross(move_dir)
	if turn < 0.0:
		neck.texture = LEFT_TURN_TEXTURE
	elif turn > 0.0:
		neck.texture = RIGHT_TURN_TEXTURE
	else:
		neck.texture = BODY_TEXTURE

	var tail := body[-1]
	var next_position := head.position
	if body.size() > 1:
		next_position = body[-2].position

	# the tail can be one tile away on the other side of the screen
	var offset := next_position - tail.position
	var half_width := (bounds.x_max - bounds.x_min) * 0.5
	var half_height := (bounds.y_max - bounds.y_min) * 0.5
	var toward_head := Vector2(
		wrapf(offset.x, -half_width, half_width),
		wrapf(offset.y, -half_height, half_height)
	)
	tail.texture = TAIL_TEXTURE
	tail.rotation = Vector2.LEFT.angle_to(toward_head)


func make_body_segment() -> Sprite2D:
	var segment := Sprite2D.new()
	segment.scale = Vector2.ONE * (float(CELL_SIZE) / BODY_TEXTURE.get_width())
	body_layer.add_child(segment)
	return segment


func spawn_apple() -> void:
	var occupied := {head.position: true}
	for segment in body:
		occupied[segment.position] = true

	var columns := int((bounds.x_max - bounds.x_min) / CELL_SIZE)
	var rows := int((bounds.y_max - bounds.y_min) / CELL_SIZE)
	var free_cells: Array[Vector2] = []
	for row in range(rows):
		for column in range(columns):
			var cell := Vector2(bounds.x_min, bounds.y_min) + Vector2(column, row) * CELL_SIZE
			if not occupied.has(cell):
				free_cells.append(cell)

	apple.visible = not free_cells.is_empty()
	if apple.visible:
		apple.position = free_cells.pick_random()
