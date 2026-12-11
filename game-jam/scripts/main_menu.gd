extends Node2D

func _ready() -> void:
	Fade.fade_in()
	Music.play_music("menu")
	get_tree().paused = false
	
