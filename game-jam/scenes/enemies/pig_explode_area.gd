extends Area3D

@onready var coins: GPUParticles3D = $Coins

func _ready() -> void:
	coins.emitting = true
	await get_tree().create_timer(2).timeout
	coins.queue_free()


func _on_body_entered(body: Node3D) -> void:
	if body is Player:
		body.update_player_health(2)
	elif body is Enemy:
		body.update_enemy_health(2)
		print("damage on enemy")
		


func _on_delete_timer_timeout() -> void:
	queue_free()
	
