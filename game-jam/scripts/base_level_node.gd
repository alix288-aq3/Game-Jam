extends Node3D

@onready var player = $Player

func _ready() -> void:
	Global.speedrun_timer = 0.0
	Fade.fade_in()
	await get_tree().physics_frame
	Music.play_music("main")
