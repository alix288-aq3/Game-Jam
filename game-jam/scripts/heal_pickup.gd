extends Area3D

@export var heal_amount: float = 5
@onready var audio_stream_player: AudioStreamPlayer = $AudioStreamPlayer

func _on_body_entered(body: Node3D) -> void:
	if !visible:
		return
	if body is Player:
		body.current_health += heal_amount
		body.current_health = clamp(body.current_health, -1, body.max_health)
		hide()
		audio_stream_player.volume_linear = Music.sfx_volume
		audio_stream_player.play()
		await audio_stream_player.finished
		queue_free()
