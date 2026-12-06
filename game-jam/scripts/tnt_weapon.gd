extends RigidBody3D

const EXPLODE_AREA_SCENE: PackedScene = preload("res://scenes/explode_area.tscn")

var throw_force: float = 7.0

func _on_explosion_timer_timeout() -> void:
	explode()
	

func explode() -> void:
	var explode_instance = EXPLODE_AREA_SCENE.instantiate()
	explode_instance.global_position = global_position
	get_tree().current_scene.add_child(explode_instance)
	queue_free()
	

func throw(direction: Vector3) -> void:
	apply_central_impulse(direction * throw_force)
	
