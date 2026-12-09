extends GridContainer

func _on_level1_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/levels/level_1.tscn")


func _on_test_level_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/levels/test_level.tscn")
