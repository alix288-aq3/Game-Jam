extends Node3D

@onready var player = $Player

func _ready() -> void:
	Global.speedrun_timer = 0.0
	Fade.fade_in()
	await get_tree().physics_frame
	Music.play_music("main")

func _process(_delta: float) -> void:
	if $UI.panic > 10:
		$DirectionalLight3D.light_energy = 1
	else:
		$DirectionalLight3D.light_energy = 0.05
