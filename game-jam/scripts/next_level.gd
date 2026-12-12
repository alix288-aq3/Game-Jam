extends Area3D
class_name NextLevel

@export var next_level: PackedScene
@export var keys_need: int
@export var next_level_unlock: int

func _on_body_entered(body: Node3D) -> void:
	if body is Player:
		if body.keys >= keys_need:
			body.keys = 0
			get_tree().change_scene_to_packed(next_level)
			Global.unlocked_level = next_level_unlock
			if Global.speedrun_timer != 0.0 and Global.speedrun_timer < Global.save_data[str(next_level_unlock-1)]:
				Global.save_data[str(next_level_unlock-1)] = Global.speedrun_timer
			Global.save_game()
	
