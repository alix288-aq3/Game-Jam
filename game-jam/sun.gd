extends RigidBody3D

var ungrappleable := true
var throw_force : float = 60.0
var velocity := Vector3.ZERO
var did_damage := false

@onready var player = get_tree().current_scene.get_node("BaseLevelNode/Player")

func throw(direction: Vector3) -> void:
	velocity = direction * throw_force
	await get_tree().create_timer(10).timeout
	queue_free()

func _physics_process(_delta: float) -> void:
	linear_velocity = velocity
	if did_damage:
		return
	if global_position.distance_to(player.global_position) < 14 * scale.x:
		player.update_player_health(12)
		did_damage = true
