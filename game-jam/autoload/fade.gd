extends CanvasLayer

@onready var color_rect: ColorRect = $Control/ColorRect

func fade_out(scene_path: String = ""):
	var tween = create_tween()
	tween.tween_property(color_rect, "modulate", Color(1.0, 1.0, 1.0, 1.0), 1)
	if scene_path != "":
		await tween.finished
		get_tree().change_scene_to_file(scene_path)

func fade_in():
	var tween = create_tween()
	tween.tween_property(color_rect, "modulate", Color(1.0, 1.0, 1.0, 0.0), 1)
