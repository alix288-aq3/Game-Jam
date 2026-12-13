extends VBoxContainer

const LEVEL_SELECT = preload("uid://dwtggaag8jj3d")


func _on_play_pressed() -> void:
	get_tree().change_scene_to_packed(LEVEL_SELECT)

func _on_quit_pressed() -> void:
	get_tree().quit()
