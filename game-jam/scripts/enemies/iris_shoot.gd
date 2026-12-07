extends Area3D

@export_category("Variables")
@export var damage: float = 2.0
@export var speed: float = 120.0

@onready var player = get_tree().current_scene.get_node("BaseLevelNode/Player")

var direction: Vector3 = Vector3.ZERO

func _ready() -> void:
	direction = (player.global_position - global_position).normalized()
	

func _physics_process(delta: float) -> void:
	global_position += direction * speed * delta
	

func _on_body_entered(body: Node3D) -> void:
	if body is Player:
		body.update_player_health(1)
		queue_free()
	else:
		if body is Enemy:
			return
		queue_free()
		
