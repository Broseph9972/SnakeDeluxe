class_name SnakeHud extends CanvasLayer

const SLOT_SCENE := preload("res://hotbar_slot.tscn")
const STYLE_SCRIPT := preload("res://widgets/Style.gd")
const VISIBLE_SLOT_COUNT := 9
const CARROT := preload("res://Textures/carrot.png")
const PICKAXE := preload("res://Textures/iron_pickaxe.png")
@export var apple_icon: Texture2D
@export var filled_star_icon: Texture2D
@export var empty_star_icon: Texture2D

var star_thresholds: Array
var duration := 1
var elapsed := 0.0
var score := 0

@onready var style: STYLE_SCRIPT = $Overlay/Style
@onready var style_hint: ColorRect = $StyleHint

@onready var stars: HBoxContainer = $Overlay/WantedRow/Stars
@onready var apple_total: Label = $Overlay/AppleTotal
@onready var round_time: Label = $Overlay/RoundTime
@onready var soul_meter: TextureProgressBar = $Overlay/SoulVessel/Meter
@onready var primary_apple_slot: Panel = $Overlay/Hotbar/PrimaryApple
@onready var hotbar: ScrollContainer = $Overlay/Hotbar/Scroll
@onready var slots: HBoxContainer = $Overlay/Hotbar/Scroll/Slots


func start_round(thresholds: Array, _reward_interval: int, seconds: int, soul_capacity: int) -> void:
	star_thresholds = thresholds
	duration = maxi(seconds, 1)
	soul_meter.max_value = soul_capacity
	var unlocks := PackedStringArray()
	for threshold in star_thresholds:
		unlocks.append(str(int(threshold)))
	$Overlay/WantedRow/Wanted.tooltip_text = "Stars unlock at these apple counts: " + ", ".join(unlocks)
	set_time_left(seconds)
	hotbar.get_h_scroll_bar().focus_mode = Control.FOCUS_NONE
	for _threshold in star_thresholds:
		var star := TextureRect.new()
		star.custom_minimum_size.x = 46
		star.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		star.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		star.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var glyph := Label.new()
		glyph.text = "★"
		glyph.add_theme_font_size_override("font_size", 40)
		glyph.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		glyph.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		glyph.mouse_filter = Control.MOUSE_FILTER_IGNORE
		star.add_child(glyph)
		glyph.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		stars.add_child(star)

	for index in range(VISIBLE_SLOT_COUNT - 1):
		slots.add_child(SLOT_SCENE.instantiate())

	var positions := slots.get_children()
	positions.shuffle()
	set_slot_icon(primary_apple_slot, "Apple", apple_icon)
	set_slot_icon(positions[0], "Carrot", CARROT)
	set_slot_icon(positions[1], "Iron Pickaxe", PICKAXE)
	set_apples_eaten(0)

func set_time_left(seconds: int) -> void:
	elapsed = 1.0 - float(seconds) / duration
	refresh_widgets()
	round_time.text = "TIME   %d:%02d" % [floori(seconds / 60.0), seconds % 60]


func show_round_end() -> void:
	$Overlay/RoundEnd/Title.hide()
	$Overlay/Victory.visible = soul_meter.value >= soul_meter.max_value
	$Overlay/Defeat.visible = not $Overlay/Victory.visible
	for child in $Overlay.get_children():
		child.modulate.a = 1.0
	$Overlay/RoundEnd.show()


func refresh_widgets() -> void:
	apple_total.visible = score >= 1
	round_time.visible = score >= 2
	$Overlay/Hotbar.visible = score >= 3
	$Overlay/WantedRow.visible = score >= 4

	for child in $Overlay.get_children():
		if child.has_method("refresh") and child.z_index == 0:
			child.refresh(score, elapsed)
	$Overlay/SoulVessel.visible = $Overlay/Masks.visible


func track_board(head: Vector2, fruit: Vector2) -> void:
	for child in $Overlay.get_children():
		if child.visible:
			var area: Rect2 = child.get_global_rect().grow(66)
			child.modulate.a = 0.14 if area.has_point(head) or area.has_point(fruit) else 1.0
	if style_hint.visible:
		style.modulate.a = 1.0


func set_apples_eaten(total: int) -> void:
	var had_style := style.visible
	score = total
	refresh_widgets()
	if style.visible and not had_style:
		show_style_hint()
	soul_meter.value = total
	apple_total.text = "APPLES EATEN   %d" % total
	for index in range(star_thresholds.size()):
		var earned: bool = total >= star_thresholds[index]
		var star := stars.get_child(index) as TextureRect
		star.texture = filled_star_icon if earned else empty_star_icon
		var glyph := star.get_child(0) as Label
		glyph.visible = star.texture == null
		glyph.add_theme_color_override("font_color", Color("#ffc86d") if earned else Color("#48605e"))

	primary_apple_slot.get_node("Count").text = str(total)


func show_style_hint() -> void:
	style_hint.show()
	style.z_index = 2
	await get_tree().create_timer(2.5).timeout
	style_hint.hide()
	style.z_index = 0


func set_slot_icon(slot: Panel, item_name: String, texture: Texture2D) -> void:
	slot.tooltip_text = item_name
	slot.get_node("Art").texture = texture
