extends RefCounted

const PATH := "res://playtest.json"
const DEFAULTS := {
	"star_thresholds": [1, 5, 10, 20, 40],
	"round_seconds": 300,
	"apples_per_hud_item": 5,
	"apples_per_full_soul": 20,
}


static func read() -> Dictionary:
	var settings := DEFAULTS.duplicate()
	if not FileAccess.file_exists(PATH):
		return settings

	var document := JSON.new()
	if document.parse(FileAccess.get_file_as_string(PATH)) != OK or not document.data is Dictionary:
		push_warning("Invalid playtest.json. Using the default playtest settings.")
		return settings

	var data: Dictionary = document.data
	for key in ["round_seconds", "apples_per_hud_item", "apples_per_full_soul"]:
		var value: Variant = data.get(key, settings[key])
		if is_positive_integer(value):
			settings[key] = int(value)
		else:
			push_warning("playtest.json: %s must be a positive whole number." % key)

	var thresholds: Variant = data.get("star_thresholds", settings["star_thresholds"])
	if valid_thresholds(thresholds):
		settings["star_thresholds"] = thresholds
	else:
		push_warning("playtest.json: star_thresholds must contain one to five increasing positive whole numbers.")
	return settings


static func valid_thresholds(value: Variant) -> bool:
	if not value is Array or value.is_empty() or value.size() > 5:
		return false

	var previous := 0
	for threshold in value:
		if not is_positive_integer(threshold) or threshold <= previous:
			return false
		previous = int(threshold)
	return true


static func is_positive_integer(value: Variant) -> bool:
	return (value is int or value is float) and value > 0 and is_finite(value) and value == floor(value)
