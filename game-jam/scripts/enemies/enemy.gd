extends CharacterBody3D
class_name Enemy

var mv_speed: float = 150.0
var enemy_health: float = 5.0
var attack_cooldown: float = 0.5
var can_attack := true

@onready var base_level = get_tree().current_scene.get_node("BaseLevelNode")
@onready var player: Player = base_level.player
@onready var ui: Control = base_level.get_node("UI")
@onready var attack_timer: = $AttackTimer
@onready var sprite: = $Sprite3D
@onready var hit_sound: AudioStreamPlayer = $HitSound

const HEAL_PICKUP = preload("uid://b75vrxytgwpyd")

func _physics_process(delta: float) -> void:
	move(delta)
	move_and_slide()

func move(delta) -> void:
	velocity = global_position.direction_to(player.global_position) * mv_speed * delta

func update_enemy_health(amount: float) -> void:
	enemy_health -= amount
	sprite.offset.y = 20
	sprite.modulate = Color.BLACK
	hit_sound.stop()
	hit_sound.play()
	await get_tree().create_timer(0.1).timeout
	sprite.modulate = Color.WHITE
	sprite.offset.y = 0
	if enemy_health <= 0:
		die()


func die():
	player.enemies_killed += 1
	ui.panic += 0.5
	if player.grappled_enemy == self:
		player.grappled = false
		player.grappled_enemy = null
	if randi_range(1,3) == 1:
		var instance = HEAL_PICKUP.instantiate()
		base_level.add_child(instance)
		instance.global_position = global_position
	queue_free()

func attack_player(amount: float):
	if can_attack:
		player.update_player_health(amount)
		can_attack = false
		attack_timer.timeout.connect(_on_attack_timer_timeout)
		attack_timer.start(attack_cooldown)

func _on_attack_timer_timeout():
	can_attack = true
	attack_timer.timeout.disconnect(_on_attack_timer_timeout)
	
