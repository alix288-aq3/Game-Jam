extends CharacterBody3D
class_name God

const ROCK_PROJECTILE = preload("uid://co7k5snam4v7y")
@onready var timer: Timer = $Timer

const SPEED = 600
enum modes {
	IDLE,
	CIRCLE,
	DASH,
	ROCK,
	BREAK
}

var player : CharacterBody3D
var enemy_node : Node3D
var mode := modes.IDLE
var attackable := false
var health : float = 10
var can_attack := false

func _ready() -> void:
	await get_tree().create_timer(0.05).timeout
	player = get_tree().current_scene.get_node("BaseLevelNode/Player")
	enemy_node = get_tree().current_scene.get_node("BaseLevelNode/Enemies")

func _process(_delta: float) -> void:
	if !player:
		return
	
	if global_position.distance_to(player.global_position) > 50 && mode == modes.IDLE:
		mode = modes.DASH

func _physics_process(delta: float) -> void:
	if !player:
		return
	
	if player.grappled && player.grappled_enemy == self:
		ungrapple_player(1)
	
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
				speed_mod = 4
				target_distance *= 0.8
				y_offset = 12
			
			if player_distance > target_distance + 2 || player_distance < target_distance - 2:
				speed_mod *= 1.5
			target_position = player.global_position - Vector3(player_xz_direction.x * target_distance, 0, player_xz_direction.y * target_distance) + Vector3(0,y_offset,0)
			target_position += player_direction.rotated(Vector3(0,1,0), deg_to_rad(90)) * 10
		modes.DASH:
			if player_distance < 3:
				player.update_player_health(10)
				mode = modes.IDLE
			target_position += player_direction * 100
			speed_mod = 2
			if timer.time_left < 5:
				mode = modes.BREAK
		modes.ROCK:
			var target_distance = 25
			var y_offset = 10
			if player_distance > target_distance + 2 || player_distance < target_distance - 2:
				speed_mod *= 1.5
			if can_attack:
				rock_attack()
			target_position = player.global_position - Vector3(player_xz_direction.x * target_distance, 0, player_xz_direction.y * target_distance) + Vector3(0,y_offset,0)
			target_position += player_direction.rotated(Vector3(0,1,0), deg_to_rad(90))
		modes.BREAK:
			speed_mod = 0.5
			var target_distance = 30
			var y_offset = 20
			target_position = player.global_position - Vector3(player_xz_direction.x * target_distance, 0, player_xz_direction.y * target_distance) + Vector3(0,y_offset,0)
	
	attackable = mode == modes.BREAK
	$CollisionShape3D.disabled = mode == modes.DASH
	
	velocity = global_position.direction_to(target_position) * SPEED * delta * speed_mod
	move_and_slide()

func rock_attack():
	print("ROCK THROW RAHHH")
	can_attack = false
	var player_xz_direction = Vector2(global_position.x, global_position.z).direction_to(Vector2(player.global_position.x, player.global_position.z))
	for _i in range(10):
		var throw_dir = player_xz_direction.rotated(randf_range(-5,5))
		var instance = ROCK_PROJECTILE.instantiate()
		enemy_node.add_child(instance)
		instance.global_position = global_position + Vector3(player_xz_direction.x, 0 ,player_xz_direction.y) * 20
		instance.throw(Vector3(throw_dir.x, 0, throw_dir.y))
	await get_tree().create_timer(3).timeout
	mode = modes.IDLE

func ungrapple_player(delay: float = 0):
	await get_tree().create_timer(delay).timeout
	player.grappled = false
	player.grappled_enemy = null

func update_enemy_health(amount: float):
	if !attackable:
		return
	health -= amount
	$Sprite3D.modulate = Color(0.7, 0.7, 0.7, 1.0)
	await get_tree().create_timer(0.1).timeout
	$Sprite3D.modulate = Color(1.0, 1.0, 1.0, 1.0)
	if amount <= 0:
		die()

func die():
	queue_free()

func change_mode():
	mode = modes.CIRCLE
	await get_tree().create_timer(3).timeout
	while mode == modes.IDLE || mode == modes.CIRCLE:
		mode = modes.values().pick_random()
	print(modes)
	print(mode)
	can_attack = false
	await get_tree().create_timer(3).timeout
	can_attack = true
	print("ATTACK!")

func _on_timer_timeout() -> void:
	if mode == modes.IDLE || mode == modes.BREAK:
		change_mode()
