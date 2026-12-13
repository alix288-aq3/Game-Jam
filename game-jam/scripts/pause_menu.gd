extends Control

var paused := false

func _ready() -> void:
	unpause()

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

func _on_music_value_changed(value: float) -> void:
	Music.music_volume = value
	Music.update_volume()

func _on_sfx_slider_value_changed(value: float) -> void:
	Music.sfx_volume = value
	Music.update_volume()
