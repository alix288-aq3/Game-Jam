extends Area3D
class_name NextLevel

@export var next_level: PackedScene
@export var keys_need: int
@export var next_level_unlock: int

func _on_body_entered(body: Node3D) -> void:
	if body is Player:
		if body.keys >= keys_need:
			body.keys = 0
			if Global.unlocked_level < next_level_unlock:
				Global.unlocked_level = next_level_unlock
			if (Global.save_data[str(next_level_unlock-1)] < 0.0001) || (Global.speedrun_timer < Global.save_data[str(next_level_unlock-1)]):
				print("PLEASEEE JUST SAVEE THE FUCKING TIMEEE ADFPFHDPSIFHPSDIFHSIUDF")
				Global.save_data[str(next_level_unlock-1)] = Global.speedrun_timer
			Global.save_game()
			get_tree().change_scene_to_packed(next_level)
	
