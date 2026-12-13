extends AnimatedSprite2D

func _ready() -> void:
	scale = Vector2(get_viewport_rect().size) * (1.0/256.0)
