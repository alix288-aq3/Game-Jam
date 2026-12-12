extends RigidBody3D

var ungrappleable := true
var throw_force : float = 30.0
var bounce_count : int = 0
var locked := false
@onready var timer: Timer = $Timer
@onready var base_level = get_tree().current_scene.get_node("BaseLevelNode")
const HEAL_PICKUP = preload("uid://b75vrxytgwpyd")

func throw(direction: Vector3) -> void:
	apply_central_impulse(direction * throw_force)

func _physics_process(_delta: float) -> void:
	if locked:
		return
	if bounce_count >= 4 && linear_velocity.distance_to(Vector3.ZERO) < 0.1:
		freeze_rock()
		locked = true
		if timer.is_stopped():
			timer.start(10)

func freeze_rock():
	ungrappleable = false
	freeze = true
	$Sprite3D.modulate = Color(0.5, 1.0, 1.0, 1.0)

func unfreeze_rock():
	ungrappleable = true
	freeze = false
	$Sprite3D.modulate = Color(0.0, 0.3, 0.4, 1.0)
	gravity_scale = 1

func _on_body_entered(body: Node) -> void:
	if locked:
		if freeze:
			return
		queue_free()
		return
	
	if body is Player:
		body.update_player_health(4)
	
	bounce_count += 1
	if bounce_count >= 4:
		$Sprite3D.modulate = Color(0.7, 1.0, 1.0, 1.0)
		linear_velocity = Vector3(0,10,0)
		gravity_scale = 0.3

func _on_timer_timeout() -> void:
	if randi_range(1,7) == 1:
		var instance = HEAL_PICKUP.instantiate()
		base_level.add_child(instance)
		instance.global_position = global_position
		queue_free()
		return
	unfreeze_rock()
	await get_tree().create_timer(2).timeout
	queue_free()
