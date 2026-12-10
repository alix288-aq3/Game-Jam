extends Area3D

@onready var debris: GPUParticles3D = $Effect/Debris
@onready var smoke: GPUParticles3D = $Effect/Smoke
@onready var fire: GPUParticles3D = $Effect/Fire
@onready var effect: Node3D = $Effect

var explode_damage: float = 3.0

func _ready() -> void:
	debris.emitting = true
	smoke.emitting = true
	fire.emitting = true
	await get_tree().create_timer(2).timeout
	effect.queue_free()

func _on_body_entered(body: Node3D) -> void:
	if body is Enemy || body is God:
		body.update_enemy_health(explode_damage)
		

func _on_delete_timer_timeout() -> void:
	queue_free()
	
