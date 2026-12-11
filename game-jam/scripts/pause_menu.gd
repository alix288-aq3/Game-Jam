extends Control

var paused := false

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("esc"):
		if paused:
			unpause()
		else:
			pause()

func pause():
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	show()
	get_tree().paused = true

func unpause():
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
	hide()
	get_tree().paused = false


func _on_resume_button_pressed() -> void:
	unpause()

func _on_quit_button_pressed() -> void:
	get_tree().quit()

func _on_menu_button_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/main_menu.tscn")
	
