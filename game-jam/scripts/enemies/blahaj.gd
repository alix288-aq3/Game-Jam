extends Enemy
class_name Blahaj

func _ready() -> void:
	mv_speed = 300
	enemy_health = 7.0

func _process(_delta: float) -> void:
	if global_position.distance_to(player.global_position) < 3:
		attack_player(2)
