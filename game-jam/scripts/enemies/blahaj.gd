extends Enemy

func _ready() -> void:
	mv_speed = 300

func _process(_delta: float) -> void:
	if global_position.distance_to(player.global_position) < 3:
		attack_player(2)
