extends Marker3D

@export var enemy_scene : PackedScene
@export var spawn_interval : float = 15.0
@export var spawn_signal : Signal
@export var max_spawns : int = -1
@export var spawning := true
@export var initial_spawn_delay : float = 0.0
@export var min_player_dist : float = 5.0
@export var max_player_dist : float = 9999
@onready var timer: Timer = $Timer
@onready var enemy_parent_node: Node3D = get_tree().current_scene.get_node("BaseLevelNode/Enemies")
@onready var player: Node3D = get_tree().current_scene.get_node("BaseLevelNode/Player")
@onready var ui: Control = get_tree().current_scene.get_node("BaseLevelNode/UI")

var spawned: int = 0

func _ready() -> void:
	if spawn_signal:
		spawn_signal.connect(spawn_enemy)
	if spawning:
		timer.start(initial_spawn_delay)

func start_timer() -> void:
	timer.start(spawn_interval)

func set_collision_disable(node, collision_disable):
	if node is CollisionShape3D:
		node.disabled = collision_disable
	for child in node.get_children():
		set_collision_disable(child, collision_disable)

func spawn_enemy():
	if enemy_scene == load("res://scenes/enemies/birdeye.tscn"):
		if ui.chaos != 11:
			return
		if enemy_parent_node.find_child("Birdeye"):
			return
		print("BE SCARED")
	var enemy = enemy_scene.instantiate()
	set_collision_disable(enemy, true)
	enemy_parent_node.add_child(enemy)
	enemy.global_position = global_position
	set_collision_disable(enemy, false)
	spawned += 1

func _on_timer_timeout() -> void:
	if max_spawns >= 0 && spawned >= max_spawns:
		queue_free()
		return
	
	if global_position.distance_to(player.global_position) < min_player_dist || global_position.distance_to(player.global_position) > max_player_dist:
		timer.start(1)
		return
	
	spawn_enemy()
	if spawning:
		start_timer()
