extends Area3D
class_name Key

@onready var key_sound: AudioStreamPlayer = $KeySound


func _on_body_entered(body: Node3D) -> void:
	if !visible:
		return
	if body is Player:
		key_sound.play()
		visible = false
		body.keys += 1
		print("keys: " + str(body.keys))
		await key_sound.finished
		queue_free()
		
