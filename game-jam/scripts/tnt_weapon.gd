extends RigidBody3D

const EXPLODE_AREA_SCENE: PackedScene = preload("res://scenes/explode_area.tscn")

var ungrappleable := true
var throw_force: float = 12.0

func _on_explosion_timer_timeout() -> void:
	explode()

func explode() -> void:
	var explode_instance = EXPLODE_AREA_SCENE.instantiate()
	get_tree().current_scene.add_child(explode_instance)
	explode_instance.global_position = global_position
	queue_free()
	

func throw(direction: Vector3, velocity: Vector3) -> void:
	apply_central_impulse(direction * throw_force + velocity)

func _on_body_entered(body: Node) -> void:
	if body is Enemy || body is God:
		explode()
