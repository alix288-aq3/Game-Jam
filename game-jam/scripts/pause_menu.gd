extends Control

var paused := false
var hover_tween: Tween

@onready var button_sound: AudioStreamPlayer = $ButtonSound
@onready var player = get_tree().current_scene.get_node("BaseLevelNode/Player")

func _ready() -> void:
	unpause()
	await get_tree().process_frame
	setup_button($PanelContainer/MarginContainer/VBoxContainer/ResumeButton)
	setup_button($PanelContainer/MarginContainer/VBoxContainer/MenuButton)
	setup_button($PanelContainer/MarginContainer/VBoxContainer/QuitButton)
	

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

func setup_button(button: Control) -> void:
	button.pivot_offset_ratio = Vector2(0.5,0.5)
	button.mouse_entered.connect(
		func(): animate_button(button, Vector2(1.15, 1.15))
		)
	button.mouse_exited.connect(
		func(): animate_button(button, Vector2.ONE)
	)
	

func animate_button(button: Control, target_scale: Vector2) -> void:
	button_sound.play()
	hover_tween = create_tween()
	hover_tween.set_parallel(true)
	hover_tween.tween_property(button, "scale", target_scale, 0.2)
	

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


func _on_h_slider_value_changed(value: float) -> void:
	player.camera_sensitivity = value
	
