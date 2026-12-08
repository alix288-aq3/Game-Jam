extends TextureRect

var speed := 1.0
var rotation_speed := 1.0

func _ready() -> void:
	speed = randf_range(200, 500)
	rotation_speed = randf_range(-100, 100)

func _process(delta: float) -> void:
	global_position.y += speed * delta
	rotation_degrees += rotation_speed * delta
	if global_position.y > get_viewport().size.y + 300:
		queue_free()
