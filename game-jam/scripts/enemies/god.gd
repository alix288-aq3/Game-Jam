extends CharacterBody3D
class_name God

const ROCK_PROJECTILE = preload("uid://co7k5snam4v7y")
const SUN = preload("uid://gwaaxlesl52h")
const EYE_ENEMY = preload("uid://djaj0pnn5206j")
const SOMETHINGCLOSED = preload("uid://n57dtogshmt6")
const SOMETHINGOPEN = preload("uid://fvrm8iw1au7n")
const SOMETHINGWINGS = preload("uid://l12smr0illei")

@onready var timer: Timer = $Timer
@onready var audio_player: AudioStreamPlayer3D = $AudioStreamPlayer3D

const SPEED = 600
enum modes {
	IDLE,
	CIRCLE,
	DASH,
	ROCK,
	SUN, # Nameless deity ahh
	SUMMON,
	BREAK,
	PREVIEW
}

var player : CharacterBody3D
var enemy_node : Node3D
var mode := modes.IDLE
var next_mode : modes
var attackable := false
var health : float = 100
var max_health : float = 100
var can_attack := false
var dash_dir := Vector3.ZERO
var hit := false

func _ready() -> void:
	Music.stop()
	Music.play_music("boss")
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
	if !(mode == modes.BREAK):
		$Sprite3D.texture = SOMETHINGOPEN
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
			if player_distance < 10:
				player.update_player_health(10)
				mode = modes.IDLE
			target_position += dash_dir * 100
			speed_mod = 4
			if timer.time_left < 3:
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
		modes.SUMMON:
			var target_distance = 10
			var y_offset = 25
			speed_mod = 0.5
			target_position = player.global_position - Vector3(player_xz_direction.x * target_distance, 0, player_xz_direction.y * target_distance) + Vector3(0,y_offset,0)
			target_position += player_direction.rotated(Vector3(0,1,0), deg_to_rad(90))
		modes.BREAK:
			$Sprite3D.texture = SOMETHINGCLOSED
			speed_mod = 0.5
			var target_distance = 30
			var y_offset = 20
			target_position = player.global_position - Vector3(player_xz_direction.x * target_distance, 0, player_xz_direction.y * target_distance) + Vector3(0,y_offset,0)
		modes.PREVIEW:
			match next_mode:
				modes.DASH:
					if !audio_player.playing:
						audio_player.volume_linear = 20 * Music.sfx_volume
						audio_player.stream = load("res://audio/sfx/screech.wav")
						audio_player.play()
					var target_distance = 50
					var y_offset = 10
					target_position = player.global_position - Vector3(player_xz_direction.x * target_distance, 0, player_xz_direction.y * target_distance) + Vector3(0,y_offset,0)
				modes.ROCK:
					speed_mod = 2
					var target_distance = 30
					var y_offset = 12
					target_position = player.global_position - Vector3(player_xz_direction.x * target_distance, 0, player_xz_direction.y * target_distance) + Vector3(0,y_offset,0)
					target_position += player_direction.rotated(Vector3(0,1,0), deg_to_rad(90)) * 10
				modes.SUN:
					speed_mod = 2
					var target_distance = 30
					var y_offset = 10
					target_position = player.global_position - Vector3(player_xz_direction.x * target_distance, 0, player_xz_direction.y * target_distance) + Vector3(0,y_offset,0)
				modes.SUMMON:
					var target_distance = 0
					var y_offset = 25
					speed_mod = 2
					target_position = player.global_position - Vector3(player_xz_direction.x * target_distance, 0, player_xz_direction.y * target_distance) + Vector3(0,y_offset,0)


	
	attackable = mode == modes.BREAK
	$CollisionShape3D.disabled = mode == modes.DASH
	
	velocity = global_position.direction_to(target_position) * SPEED * delta * speed_mod
	move_and_slide()

func rock_attack():
	print("ROCK THROW RAHHH")
	audio_player.volume_linear = 10 * Music.sfx_volume
	audio_player.stream = load("res://audio/sfx/garrr.wav")
	audio_player.play()
	can_attack = false
	for _i in range(20):
		var player_direction = global_position.direction_to(player.global_position)
		var throw_dir = player_direction.rotated(Vector3.UP, deg_to_rad(randf_range(-20,20)))
		var instance = ROCK_PROJECTILE.instantiate()
		enemy_node.add_child(instance)
		instance.physics_material_override.bounce = randf_range(0.3, 0.9)
		instance.global_position = global_position + throw_dir * 5
		instance.throw(throw_dir)
		await get_tree().create_timer(0.05).timeout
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
	$WingSprite3D.modulate = Color(health/max_health, health/max_health, health/max_health, 1)
	$Sprite3D.modulate = Color(0.7, 0.7, 0.7, 1.0)
	hit = true
	await get_tree().create_timer(0.1).timeout
	$Sprite3D.modulate = Color(1.0, 1.0, 1.0, 1.0)
	hit = false
	if health <= 0:
		die()

func die():
	get_tree().change_scene_to_file("res://scenes/win_screen.tscn")

func change_mode():
	mode = modes.CIRCLE
	next_mode = modes.IDLE
	while next_mode == modes.IDLE || next_mode == modes.CIRCLE || next_mode == modes.PREVIEW:
		next_mode = modes.values().pick_random()
	#next_mode = modes.DASH
	print(modes)
	print(next_mode)
	await get_tree().create_timer(2).timeout
	mode = modes.PREVIEW
	await get_tree().create_timer(1).timeout
	mode = next_mode
	can_attack = false
	start_attack()
	await get_tree().create_timer(3).timeout
	can_attack = true

func start_attack():
	match mode:
		modes.DASH:
			dash_dir = global_position.direction_to(player.global_position)
		modes.SUN:
			audio_player.volume_linear = 20 * Music.sfx_volume
			audio_player.stream = load("uid://bo44rw01xlnd1")
			audio_player.play()
			var instance = SUN.instantiate()
			enemy_node.add_child(instance)
			instance.scale = Vector3(0.01,0.01,0.01)
			instance.global_position = global_position + Vector3(0, 25, 0)
			var tween = create_tween()
			tween.tween_property(instance, "scale", Vector3(1,1,1), 4.5)
			await tween.finished
			instance.throw((global_position + Vector3(0, 25, 0)).direction_to(player.global_position))
			await get_tree().create_timer(3).timeout
			mode = modes.BREAK
		modes.SUMMON:
			for i in range(5):
				var instance = EYE_ENEMY.instantiate()
				enemy_node.add_child(instance)
				instance.global_position = global_position + Vector3(0,5,0) * i
				await get_tree().create_timer(randf_range(0.5,1.5)).timeout
			mode = modes.IDLE
		

func _on_timer_timeout() -> void:
	if mode == modes.IDLE || mode == modes.BREAK || mode == modes.CIRCLE:
		change_mode()
