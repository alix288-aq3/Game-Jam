extends Area3D
class_name NextLevel

@export var next_level: PackedScene
@export var keys_need: int

func _on_body_entered(body: Node3D) -> void:
	if body is Player:
		if body.keys == keys_need:
			body.keys = 0
			get_tree().change_scene_to_packed(next_level)
			Global.unlocked_level += 1
	
