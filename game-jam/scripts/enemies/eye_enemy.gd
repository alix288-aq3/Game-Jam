extends Enemy
class_name EyeEnemy

const IRIS_SHOOT: PackedScene = preload("res://scenes/enemies/iris_shoot.tscn")

func _ready() -> void:
	attack_cooldown = 5.0
	enemy_health = 3
	can_attack = false
	attack_timer.timeout.connect(_on_attack_timer_timeout)
	attack_timer.start(3.0)

func _process(_delta: float) -> void:
	attack_player(2)

func attack_player(_amount: float):
	if can_attack:
		var iris_instance = IRIS_SHOOT.instantiate()
		get_tree().current_scene.add_child(iris_instance)
		iris_instance.global_position = global_position
		iris_instance.direction = global_position.direction_to(player.global_position)
		can_attack = false
		attack_timer.timeout.connect(_on_attack_timer_timeout)
		attack_timer.start(attack_cooldown)
