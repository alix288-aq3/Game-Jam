extends CharacterBody3D
class_name God

const SPEED = 600
enum modes {
	IDLE,
	CIRCLE,
	DASH
}

var player : CharacterBody3D
var mode := modes.DASH

func _ready() -> void:
	await get_tree().create_timer(0.05).timeout
	player = get_tree().current_scene.get_node("BaseLevelNode/Player")

func _physics_process(delta: float) -> void:
	if !player:
		return
	
	var player_direction = global_position.direction_to(player.global_position)
	var player_xz_direction = Vector2(global_position.x, global_position.z).direction_to(Vector2(player.global_position.x, player.global_position.z))
	var player_distance = global_position.distance_to(player.global_position)
	var target_position = global_position
	var speed_mod = 1
	match mode:
		modes.IDLE , modes.CIRCLE:
			var target_distance = 30
			var y_offset = 20
			if mode == modes.CIRCLE:
				speed_mod = 2.5
				target_distance *= 0.8
				y_offset = 12
			
			if player_distance > target_distance + 2 || player_distance < target_distance - 2:
				speed_mod *= 1.5
			target_position = player.global_position - Vector3(player_xz_direction.x * target_distance, 0, player_xz_direction.y * target_distance) + Vector3(0,y_offset,0)
			target_position += player_direction.rotated(Vector3(0,1,0), deg_to_rad(90)) * 10
		modes.DASH:
			if player_distance < 3:
				mode = modes.IDLE
			target_position += player_direction * 100
			speed_mod = 3
	
	$CollisionShape3D.disabled = mode == modes.DASH
	
	velocity = global_position.direction_to(target_position) * SPEED * delta * speed_mod
	move_and_slide()
