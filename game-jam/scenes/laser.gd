extends Line2D

func _ready() -> void:
	var screen_size = get_viewport_rect().size
	points = PackedVector2Array([Vector2(236, screen_size.y - 180), Vector2(screen_size.x/2, screen_size.y/2)])
