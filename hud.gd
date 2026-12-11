class_name SnakeHud extends CanvasLayer

const SLOT_SCENE := preload("res://hotbar_slot.tscn")
const STARTER_ITEM_COUNT := 3
const VISIBLE_SLOT_COUNT := 9
const APPLE_STACK_LIMIT := 64
const STARTER_ITEMS := {
	"Coin": ["●", Color("#f6d379")],
	"Crystal": ["◆", Color("#a8b8ff")],
	"Brick": ["■", Color("#e09a7f")],
	"Key": ["+", Color("#b4e3a3")],
	"Bolt": ["ϟ", Color("#8edfe3")],
	"Feather": ["▲", Color("#dbc0ec")],
}

@export var apple_icon: Texture2D
@export var filled_star_icon: Texture2D
@export var empty_star_icon: Texture2D
@export var starter_item_icons: Dictionary[String, Texture2D] = {}

var apple_stacks: Array[Panel] = []
var star_thresholds: Array
var apples_per_item: int
var milestone_items := 0
var used_slots := 0

@onready var stars: HBoxContainer = $Overlay/WantedRow/Stars
@onready var apple_total: Label = $Overlay/AppleTotal
@onready var round_time: Label = $Overlay/RoundTime
@onready var soul_meter: TextureProgressBar = $Overlay/SoulVessel/Meter
@onready var primary_apple_slot: Panel = $Overlay/Hotbar/PrimaryApple
@onready var hotbar: ScrollContainer = $Overlay/Hotbar/Scroll
@onready var slots: HBoxContainer = $Overlay/Hotbar/Scroll/Slots


func start_round(thresholds: Array, reward_interval: int, seconds: int, soul_capacity: int) -> void:
	star_thresholds = thresholds
	apples_per_item = reward_interval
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

	set_apples_eaten(0)
	var names := STARTER_ITEMS.keys()
	names.shuffle()
	for index in range(STARTER_ITEM_COUNT):
		add_item(names[index], randi_range(1, 16))


func set_time_left(seconds: int) -> void:
	round_time.text = "TIME   %d:%02d" % [floori(seconds / 60.0), seconds % 60]


func show_round_end() -> void:
	$Overlay/RoundEnd.show()


func set_apples_eaten(total: int) -> void:
	soul_meter.value = total
	apple_total.text = "APPLES EATEN   %d" % total
	for index in range(star_thresholds.size()):
		var earned: bool = total >= star_thresholds[index]
		var star := stars.get_child(index) as TextureRect
		star.texture = filled_star_icon if earned else empty_star_icon
		var glyph := star.get_child(0) as Label
		glyph.visible = star.texture == null
		glyph.add_theme_color_override("font_color", Color("#ffc86d") if earned else Color("#48605e"))

	var stack_count := maxi(1, ceili(float(total) / APPLE_STACK_LIMIT))
	var previous_used_slots := used_slots
	while apple_stacks.size() < stack_count:
		var slot := claim_slot()
		set_slot_icon(slot, "Apple", "●", Color("#ff8275"), apple_icon)
		apple_stacks.append(slot)

	for index in range(apple_stacks.size()):
		var amount := clampi(total - index * APPLE_STACK_LIMIT, 0, APPLE_STACK_LIMIT)
		var slot := apple_stacks[index]
		slot.get_node("Count").text = str(amount)
		slot.tooltip_text = "Apples · %d / %d" % [amount, APPLE_STACK_LIMIT]

	var earned_items := floori(float(total) / apples_per_item)
	while milestone_items < earned_items:
		add_item(STARTER_ITEMS.keys().pick_random(), 1)
		milestone_items += 1

	if used_slots > previous_used_slots and used_slots > VISIBLE_SLOT_COUNT:
		reveal_slot(slots.get_child(used_slots - 2))


func claim_slot() -> Panel:
	var slot_index := used_slots - 1
	used_slots += 1
	if slot_index < 0:
		return primary_apple_slot
	if slot_index == slots.get_child_count():
		slots.add_child(SLOT_SCENE.instantiate())
	return slots.get_child(slot_index) as Panel


func add_item(item_name: String, quantity: int) -> void:
	var item: Array = STARTER_ITEMS[item_name]
	var slot := claim_slot()
	set_slot_icon(slot, item_name, item[0], item[1], starter_item_icons.get(item_name))
	slot.get_node("Count").text = str(quantity)


func set_slot_icon(slot: Panel, item_name: String, symbol: String, ink: Color, texture: Texture2D) -> void:
	slot.tooltip_text = item_name
	var glyph := slot.get_node("Glyph") as Label
	glyph.text = symbol
	glyph.visible = texture == null
	glyph.add_theme_color_override("font_color", ink)
	var art := slot.get_node("Art") as TextureRect
	art.texture = texture


func reveal_slot(slot: Panel) -> void:
	await get_tree().process_frame
	hotbar.ensure_control_visible(slot)
