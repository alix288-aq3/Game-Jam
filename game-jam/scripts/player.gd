class_name Player
extends CharacterBody3D

signal player_attack
signal weapon_changed

@onready var camera: Camera3D = $Camera3D
@onready var raycast: RayCast3D = $Camera3D/GrappleRaycast
@onready var grapple_line_raycast: RayCast3D = $Camera3D/GrappleLineRaycast
@onready var attack_raycast: RayCast3D = $Camera3D/AttackRaycast
@onready var attack_timer: Timer = $AttackTimer
@onready var weapon_change_timer: Timer = $WeaponChangeTimer
@onready var ui = get_tree().current_scene.get_node("BaseLevelNode/UI")
@onready var weapon_sound: AudioStreamPlayer = $WeaponSound
@onready var hit_sound: AudioStreamPlayer = $HitSound


const NORMAL_SPEED: float = 8.0
const ACCELERATION = 100
const DECELERATION = 150
const JUMP_VELOCITY = 4.5
const AIR_ACCELERATION_MODIFIER = 0.3
const AIR_DECELERATION_MODIFIER = 0.0
const GRAPPLE_MAX_SPEED = 50.0
const GRAPPLE_ACCELERATION = 1.0
const GRAPPLE_REACH = 75

var speed = 8.0
var dash_speed: float = 30.0

const WEAPON_TNT_SCENE: PackedScene = preload("res://scenes/tnt_weapon.tscn")
const IRIS_SHOOT_PARRIED = preload("uid://dv6skdmcqbhtv")

var camera_sensitivity := 0.0015
var camera_rotation := Vector2(0,0)
var grappled := false
var grappled_to: Vector3
var grappled_enemy : CharacterBody3D
var grapple_speed := 0.0
var grapple_goal : Vector3
var can_grapple := false

var current_health: float = 20
var max_health: float = 20
var damage: float = 1.0
var attack_cooldown = 0.2
var can_attack := true
enum weapons {HAND, GUN, TNT, LASER}
var weapon = weapons.GUN
var enemies_killed: int = 0
var using_laser: bool = false
var weapon_can_change := true
var can_dash := true

var keys: int = 0

func _process(delta: float) -> void:
	Global.speedrun_timer += delta

func change_weapon():
	var anim
	match weapon:
		weapons.HAND:
			weapon = weapons.GUN
			anim = "hand_on"
		weapons.GUN:
			weapon = weapons.TNT
			anim = "gun_on"
		weapons.TNT:
			weapon = weapons.LASER
			anim = "tnt_on"
		weapons.LASER:
			weapon = weapons.HAND
			anim = "laser_on"
	using_laser = false
	weapon_changed.emit(anim, true)
	await get_tree().create_timer(0.1).timeout
	match weapon:
		weapons.HAND:
			anim = "hand_on"
		weapons.GUN:
			anim = "gun_on"
		weapons.TNT:
			anim = "tnt_on"
		weapons.LASER:
			anim = "laser_on"
	weapon_changed.emit(anim, false)

func _ready() -> void:
	raycast.add_exception(self)
	raycast.target_position = Vector3(0, 0, -GRAPPLE_REACH)
	grapple_line_raycast.add_exception(self)
	weapon_changed.emit("gun_on", true)
	
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	get_window().grab_focus()

func _input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
	if event is InputEventMouseMotion:
		var mouse_event = event.relative * camera_sensitivity
		rotate_camera(mouse_event)
	if event.is_action_pressed("dash") and weapon == weapons.HAND:
		if !can_dash:
			return
		var input_dir := Input.get_vector("left", "right", "forward", "backward")
		if input_dir == Vector2.ZERO:
			input_dir = Vector2.UP
		var direction := (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
		velocity = direction * dash_speed
		velocity.y = 0
		can_dash = false
		await get_tree().create_timer(1).timeout
		can_dash = true
	if event.is_action_pressed("grapple"):
		grapple()
	if event.is_action_pressed("shoot"):
		if weapon == weapons.LASER:
			using_laser = true
			player_attack.emit("laser_gun")
		else:
			attack()
	if event.is_action_released("shoot"):
		using_laser = false
	if event.is_action_pressed("switch_weapons"):
		if !weapon_can_change:
			return
		if ui.panic > 10:
			return
		match event.keycode:
			KEY_1:
				select_weapon(weapons.GUN)
			KEY_2:
				select_weapon(weapons.LASER)
			KEY_3:
				select_weapon(weapons.HAND)
			KEY_4:
				select_weapon(weapons.TNT)
		speed = NORMAL_SPEED
		if weapon == weapons.LASER:
			speed *= 0.5
	# DEBUG BINDS
	if OS.is_debug_build():
		if event.is_action_pressed("debug_switch_weapons"):
			change_weapon()
		if event.is_action_pressed("debug_add_chaos"):
			$"../UI".panic += 1
		if event.is_action_pressed("debug_decrease_chaos"):
			$"../UI".panic -= 1
		

func grapple() -> void:
	if grappled:
		grappled = false
		grapple_speed = 0.0
		return
	
	grappled = can_grapple
	var collider = raycast.get_collider()
	if collider is Enemy || collider is God:
		grappled_enemy = collider
	else:
		grappled_enemy = null
		if grappled:
			grappled_to = raycast.get_collision_point()
		else:
			grapple_speed = 0.0

func rotate_camera(movement: Vector2) -> void:
	if !Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		return
	
	camera_rotation += movement
	camera_rotation.y = clamp(camera_rotation.y, -1.5, 1.5)
	
	transform.basis = Basis()
	camera.transform.basis = Basis()
	
	rotate_object_local(Vector3(0,1,0), -camera_rotation.x)
	camera.rotate_object_local(Vector3(1,0,0), -camera_rotation.y)

func _physics_process(delta: float) -> void:
	if using_laser:
		attack()
	
	var grapple_colliding = raycast.is_colliding()
	var grapple_collider = raycast.get_collider()
	
	if grapple_colliding && is_instance_valid(grapple_collider):
		if "ungrappleable" in grapple_collider && grapple_collider.ungrappleable:
			can_grapple = false
		else:
			can_grapple = true
	else:
		can_grapple = false
	
	if !is_on_floor():
		velocity += get_gravity() * delta
	
	if Input.is_action_pressed("jump") && is_on_floor():
		velocity.y = JUMP_VELOCITY
	
	var input_dir := Input.get_vector("left", "right", "forward", "backward")
	var direction := (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
	
	var real_acceleration = ACCELERATION
	var real_deceleration = ACCELERATION
	if !is_on_floor():
		real_acceleration *=  AIR_ACCELERATION_MODIFIER
		real_deceleration *=  AIR_DECELERATION_MODIFIER
	
	grapple_goal = grappled_to
	if grappled_enemy:
		grapple_goal = grappled_enemy.global_position
		grappled_to = grappled_enemy.global_position
	
	if grappled:
		if global_position.distance_to(grapple_goal) < 1.5:
			velocity = velocity.move_toward(grapple_goal - global_position, GRAPPLE_MAX_SPEED)
		else:
			grapple_speed += GRAPPLE_ACCELERATION * delta
			grapple_speed = clamp(grapple_speed, -GRAPPLE_MAX_SPEED, GRAPPLE_MAX_SPEED)
			if weapon == weapons.LASER:
				grapple_speed *= 0.9
			velocity += (grapple_goal  - global_position).normalized() * grapple_speed
	if direction:
		velocity.x = move_toward(velocity.x, direction.x * speed, real_acceleration * delta)
		velocity.z = move_toward(velocity.z, direction.z * speed, real_acceleration * delta)
	else:
		velocity.x = move_toward(velocity.x, 0, real_deceleration * delta)
		velocity.z = move_toward(velocity.z, 0, real_deceleration * delta)
	
	
	weapon_sound.volume_linear = Music.sfx_volume
	move_and_slide()

func attack() -> void:
	if can_attack:
		match weapon:
			weapons.HAND:
				attack_raycast.target_position = Vector3(0,0,-4)
				await get_tree().physics_frame
				player_attack.emit("punch")
				weapon_sound.stop()
				weapon_sound.stream = load("res://audio/sfx/punch.mp3")
				weapon_sound.play()
				if attack_raycast.is_colliding():
					var collider = attack_raycast.get_collider()
					if collider is Enemy || collider is God:
						collider.update_enemy_health(damage)
						can_attack = false
						attack_timer.start(attack_cooldown)
					else:
						can_attack = false
						attack_timer.start(attack_cooldown/2)
				attack_raycast.target_position = Vector3(0,0,-10)
				await get_tree().physics_frame
				if attack_raycast.is_colliding():
					var collider = attack_raycast.get_collider()
					if collider is IrisShoot:
						print("PARRY!")
						collider.queue_free()
						can_attack = false
						attack_timer.start(attack_cooldown/2)
						var instance := IRIS_SHOOT_PARRIED.instantiate()
						get_tree().current_scene.add_child(instance)
						instance.global_position = camera.global_position
						instance.direction = -camera.global_transform.basis.z.normalized()

					
			weapons.GUN:
				attack_raycast.target_position = Vector3(0,0,-100)
				await get_tree().physics_frame
				can_attack = false
				attack_timer.start(attack_cooldown)
				player_attack.emit("shoot")
				weapon_sound.stop()
				weapon_sound.stream = load("res://audio/sfx/gun.mp3")
				weapon_sound.play()
				if attack_raycast.is_colliding():
					var collider = attack_raycast.get_collider()
					if collider is Enemy || collider is God:
						collider.update_enemy_health(damage)
			weapons.TNT:
				var tnt_instance = WEAPON_TNT_SCENE.instantiate()
				get_tree().current_scene.add_child(tnt_instance)
				var direction = -camera.global_transform.basis.z
				tnt_instance.global_position = camera.global_position + direction * 2
				tnt_instance.throw(direction, velocity)
				can_attack = false
				attack_timer.start(attack_cooldown)
				player_attack.emit("tnt")
				weapon_sound.stop()
				weapon_sound.stream = load("res://audio/sfx/tnt.mp3")
				weapon_sound.play()
			weapons.LASER:
				attack_raycast.target_position = Vector3(0,0,-100)
				await get_tree().physics_frame
				can_attack = false
				attack_timer.start(attack_cooldown)
				weapon_sound.stop()
				weapon_sound.stream = load("res://audio/sfx/laser.wav")
				weapon_sound.play()
				if attack_raycast.is_colliding():
					var collider = attack_raycast.get_collider()
					if collider is Enemy || collider is God:
						collider.update_enemy_health(damage)

func select_weapon(new_weapon) -> void:
	var anim = ""
	match weapon:
		weapons.HAND:
			anim = "hand_on"
		weapons.GUN:
			anim = "gun_on"
		weapons.TNT:
			anim = "tnt_on"
		weapons.LASER:
			anim = "laser_on"
	weapon_changed.emit(anim, true)
	weapon = new_weapon
	using_laser = false
	await get_tree().create_timer(0.1).timeout
	match weapon:
		weapons.HAND:
			anim = "hand_on"
		weapons.GUN:
			anim = "gun_on"
		weapons.TNT:
			anim = "tnt_on"
		weapons.LASER:
			anim = "laser_on"
	weapon_changed.emit(anim, false)

func update_player_health(amount: float) -> void:
	hit_sound.stop()
	hit_sound.play()
	ui.damage_effect.stop()
	ui.damage_effect.play("default")
	current_health -= amount
	print(current_health)
	if current_health <= 0:
		Music.stop()
		Music.play_music("gameover")
		get_tree().change_scene_to_file("res://scenes/game_over.tscn")
	

func _on_attack_timer_timeout() -> void:
	can_attack = true


func _on_weapon_change_timer_timeout() -> void:
	weapon_can_change = true


func _on_panic_timer_timeout() -> void:
	if ui.panic > 10:
		change_weapon()
