extends VBoxContainer

var hover_tween: Tween
const LEVEL_SELECT = preload("uid://dwtggaag8jj3d")

@onready var button_sound: AudioStreamPlayer = $"../../../ButtonSound"

func _ready() -> void:
	await get_tree().process_frame
	setup_button($Play)
	setup_button($Endless)
	setup_button($Quit)

func setup_button(button: Control) -> void:
	if button:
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
	

func _on_play_pressed() -> void:
	get_tree().change_scene_to_packed(LEVEL_SELECT)

func _on_quit_pressed() -> void:
	get_tree().quit()
