extends TextureRect

@export var value: float = 1
@onready var dial: TextureRect = $Dial

func _process(_delta: float) -> void:
	dial.rotation_degrees = value * 28
