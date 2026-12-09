extends Enemy
class_name Birdeye

var spawn_distance : float = 50.0
var enemy_direction : Vector3
var distance : float

func _ready() -> void:
	enemy_health = 9999.0
	mv_speed = 10.0
	enemy_direction = Vector3(randf_range(-1, 1), randf_range(-1, 1), randf_range(-1, 1)).normalized() * spawn_distance
	global_position = enemy_direction * spawn_distance
	distance = spawn_distance


func _physics_process(delta: float) -> void:
	# im sorry
	distance -= mv_speed * delta
	global_position = player.global_position + enemy_direction * distance
	
	var camera : Camera3D = player.get_node("Camera3D")
	var cam_direction = -camera.global_basis.z.normalized()
	if cam_direction.distance_to(enemy_direction) < 0.1:
		print("AGH!")
		queue_free()
		return
	
	if global_position.distance_to(player.global_position) < 3:
		player.update_player_health(9999)
