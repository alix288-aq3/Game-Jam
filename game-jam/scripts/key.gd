extends Area3D
class_name Key

func _on_body_entered(body: Node3D) -> void:
	if body is Player:
		body.keys += 1
		print("keys: " + str(body.keys))
		queue_free()
		
