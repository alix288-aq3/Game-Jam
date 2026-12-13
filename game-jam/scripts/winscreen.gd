extends HBoxContainer

var hover_tween: Tween

@onready var button_sound: AudioStreamPlayer = $"../../../../../../ButtonSound"

func _ready() -> void:
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	Music.stop()
	Music.play_music("win")
	await get_tree().process_frame
	setup_button($Button)
	setup_button($Button2)
	

func setup_button(button: Control) -> void:
	button.pivot_offset = button.size / 2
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
	


func _on_button_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/main_menu.tscn")

func _on_button_2_pressed() -> void:
	get_tree().quit()
