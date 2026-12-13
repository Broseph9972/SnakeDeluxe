extends Control


func _ready() -> void:
	$Center/Actions/Quit.visible = not OS.has_feature("web")
	$Center/Actions/Play.grab_focus()


func _on_play_pressed() -> void:
	get_tree().change_scene_to_file("res://intro.tscn")


func _on_quit_pressed() -> void:
	get_tree().quit()
