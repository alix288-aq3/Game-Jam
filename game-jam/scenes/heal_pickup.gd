extends Area3D

@export var heal_amount: float = 3

func _on_body_entered(body: Node3D) -> void:
	if body is Player:
		body.current_health += heal_amount
		body.current_health = clamp(body.current_health, -1, body.max_health)
		queue_free()
