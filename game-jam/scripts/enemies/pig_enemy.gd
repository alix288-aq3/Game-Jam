extends Enemy
class_name PigEnemy

const EXPLODE_AREA_SCENE: PackedScene = preload("res://scenes/enemies/pig_explode_area.tscn")

func _ready() -> void:
	mv_speed = 300
	enemy_health = 4.0

func _process(_delta: float) -> void:
	if global_position.distance_to(player.global_position) < 5:
		attack_player(2)
	

func attack_player(_amount: float) -> void:
	var area_instance = EXPLODE_AREA_SCENE.instantiate()
	get_tree().current_scene.add_child(area_instance)
	area_instance.global_position = global_position
	queue_free()
	

func update_enemy_health(amount: float) -> void:
	enemy_health -= amount
	sprite.offset.y = 20
	timer.timeout.connect(_on_timer_timeout)
	timer.start(0.1)
	if enemy_health <= 0:
		player.enemies_killed += 1
		attack_player(2)
		if player.grappled:
			player.grappled = false
			player.grappled_enemy = null
		queue_free()
