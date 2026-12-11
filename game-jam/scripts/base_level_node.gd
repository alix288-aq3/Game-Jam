extends Node3D

@onready var player = $Player

func _ready() -> void:
	Fade.fade_in()
