extends Marker3D

@export var enemy_scene : PackedScene
@export var spawn_interval : float = 15.0
@export var spawn_signal : Signal
@export var max_spawns : int = -1
@export var spawning := true
@export var initial_spawn_delay : float = 0.0
@onready var timer: Timer = $Timer
@onready var enemy_parent_node: Node3D = get_tree().current_scene.get_node("BaseLevelNode/Enemies")
var spawned: int = 0

func _ready() -> void:
	if spawn_signal:
		spawn_signal.connect(spawn_enemy)
	if spawning:
		timer.start(initial_spawn_delay)

func start_timer() -> void:
	timer.start(spawn_interval)

func spawn_enemy():
	var enemy = enemy_scene.instantiate()
	enemy_parent_node.add_child(enemy)
	enemy.global_position = global_position
	spawned += 1

func _on_timer_timeout() -> void:
	if max_spawns >= 0 && spawned >= max_spawns:
		queue_free()
		return
	
	spawn_enemy()
	if spawning:
		start_timer()
