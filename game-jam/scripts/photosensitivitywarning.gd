extends Control

func _ready() -> void:
	Fade.fade_in()
	await get_tree().create_timer(5).timeout
	Fade.fade_out("res://scenes/main_menu.tscn")
