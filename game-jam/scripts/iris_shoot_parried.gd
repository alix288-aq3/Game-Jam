extends Area3D

@export_category("Variables")
@export var damage: float = 2.0
@export var speed: float = 160.0

@onready var player = get_tree().current_scene.get_node("BaseLevelNode/Player")
@onready var direction: Vector3 = Vector3.ZERO

const EXPLODE_AREA = preload("uid://dt81pb4vtsfl1")

func _ready() -> void:
	print("HIIIII")

func _physics_process(delta: float) -> void:
	global_position += direction * speed * delta

func _on_body_entered(body: Node3D) -> void:
	if body is Enemy:
		body.update_enemy_health(2)
		print("parry hit enemy")
		explode()
	else:
		if body is Player:
			print("parry hit player")
			return
		print("parry free")
		queue_free()

func _on_free_timer_timeout() -> void:
	queue_free()

func explode() -> void:
	var explode_instance = EXPLODE_AREA.instantiate()
	get_tree().current_scene.add_child(explode_instance)
	explode_instance.global_position = global_position
	queue_free()
