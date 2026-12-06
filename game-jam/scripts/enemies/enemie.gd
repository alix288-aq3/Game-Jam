extends CharacterBody3D
class_name Enemy

var mv_speed: float = 120.0

@onready var base_level = get_tree().current_scene.get_node("BaseLevelNode")
@onready var player = base_level.player

var enemy_health: float = 5.0

func _physics_process(_delta: float) -> void:
	move()
	move_and_slide()
	

func move() -> void:
	velocity = global_position.direction_to(player.global_position)
	

func update_enemy_health(amount: float) -> void:
	enemy_health -= amount
	print(enemy_health)
	if enemy_health <= 0:
		queue_free()
		
	
