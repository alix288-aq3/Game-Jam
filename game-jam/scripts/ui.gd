extends Control

@onready var next_level = get_tree().current_scene.get_node("NextLevel")
@export var player: CharacterBody3D
@export var panic: float = 0
@export var noise: float = 0
@onready var viewmodel_grapple: TextureRect = $ViewmodelGrapple
@onready var viewmodel_weapon: TextureRect = $ViewmodelWeapon
@onready var grapple_line: Line2D = $ViewmodelGrapple/GrappleLine
@onready var shader_overlay: ColorRect = $ShaderOverlay
@onready var panic_bar: TextureRect = $PanicBar
@onready var animation_player: AnimationPlayer = $ViewmodelWeapon/AnimationPlayer
@onready var crosshair: TextureRect = $Crosshair
@onready var health_bar: TextureProgressBar = $HealthBar
@onready var tracer: Line2D = $Tracer
@onready var laser: Line2D = $Laser
@onready var tracer_timer: Timer = $Tracer/Timer
@onready var weapon_change_bar: TextureProgressBar = $WeaponChangeBar
@onready var keys: TextureRect = $Keys
@onready var num_keys: Label = $Keys/NumKeys
@onready var speedrun_timer_label: Label = $SpeedrunTimer
@onready var damage_effect: AnimatedSprite2D = $DamageLayer/Control/DamageEffect
@onready var tutorial: Label = $Tutorial
@onready var heartbeat_timer: Timer = $HeartbeatTimer
@onready var heartbeat_timer_2: Timer = $HeartbeatTimer2
@onready var audio_stream_player: AudioStreamPlayer = $AudioStreamPlayer
@onready var camera : Camera3D = player.get_node("Camera3D")
const SINGLE_HEATBEAT = preload("uid://bm4ar6auouoad")

var heartbeat_speed := 1.0
var noise_current := noise
var tutorials = {
	"fist": """Press [SHIFT] with the fist to DASH
	Punch an Iris Projectile to PARRY it""",
	"laser": """You're slower with the Laser gun
	Also you can hold"""
}

func _ready() -> void:
	player.player_attack.connect(play_weapon_animation)
	player.weapon_changed.connect(play_weapon_animation)

func play_weapon_animation(anim_name, reverse: bool = false):
	if anim_name == "shoot":
		tracer.show()
		tracer_timer.start()
	animation_player.stop(false)
	if reverse:
		animation_player.play_backwards(anim_name)
	else:
		animation_player.play(anim_name)

func show_tutorial(tutorial_name: String):
	Global.tutorials_shown[tutorial_name] = true
	tutorial.text = tutorials[tutorial_name]
	tutorial.show()
	await get_tree().create_timer(6).timeout
	tutorial.hide()

func _process(delta: float) -> void:
	if player.weapon == player.weapons.HAND:
		if !Global.tutorials_shown["fist"]:
			show_tutorial("fist")
	if player.weapon == player.weapons.LASER:
		if !Global.tutorials_shown["laser"]:
			show_tutorial("laser")
	speedrun_timer_label.text = "%.1f" % Global.speedrun_timer
	
	if next_level:
		num_keys.text = str(player.keys) + "/" + str(next_level.keys_need)
	else:
		keys.hide()
	#show laser line
	laser.visible = player.using_laser and player.weapon == player.weapons.LASER
	
	#weapon change clock
	weapon_change_bar.value = player.weapon_change_timer.time_left
	
	# Healthbar
	health_bar.max_value = player.max_health
	health_bar.value = player.current_health
	
	# Drawing grapple line
	if player.grappled:
		viewmodel_grapple.texture = load("res://assets/grappled.png")
		grapple_line.visible = true
		if get_viewport().get_camera_3d().is_position_behind(player.grapple_goal):
			grapple_line.visible = false
		
		var grapple_line_point
		player.grapple_line_raycast.global_position = player.camera.global_position
		player.grapple_line_raycast.target_position = get_viewport().get_camera_3d().project_position(grapple_line.global_position, 0.1)
		if !player.grapple_line_raycast.is_colliding():
			player.grapple_line_raycast.global_position = get_viewport().get_camera_3d().project_position(grapple_line.global_position, 0.1)
			player.grapple_line_raycast.target_position = player.grapple_line_raycast.global_position - player.grapple_goal
			if player.grapple_line_raycast.is_colliding():
				grapple_line_point = player.grapple_line_raycast.get_collision_point()
			else:
				grapple_line_point = player.grapple_goal
		else:
			grapple_line_point = player.grapple_goal
		
		var grapple_line_target = get_viewport().get_camera_3d().unproject_position(grapple_line_point)
		grapple_line_target = grapple_line.to_local(grapple_line_target)
		grapple_line.points = PackedVector2Array([Vector2(0,0), grapple_line_target])
	else:
		viewmodel_grapple.texture = load("res://assets/grap.png")
		grapple_line.visible = false
	
	# Crosshair
	if player.can_grapple:
		crosshair.texture = load("res://assets/rubiks.png")
	else:
		crosshair.texture = load("res://assets/rubiks2.png")
	
	# Noise
	noise_current = move_toward(noise_current, noise, 0.02)
	shader_overlay.material.set("shader_parameter/noise_overlay", noise_current)
	
	# Chaos
	panic -= 0.1 * delta
	panic = clamp(panic, 0, 11)
	
	heartbeat_speed = clamp((10 - panic)/10 + 0.2,0.4, 1.5)
	
	panic_bar.value = panic
	var contrast = panic/10 + 1.5
	var contrast_noise = panic/25
	var pixelate_size = panic/4 + 4
	var pixelate_overlay = 1
	var color_multiplier: Vector3 = Vector3(1,1,1)
	color_multiplier.x = panic/20 + 1
	color_multiplier.y = 0.7 - panic/20
	color_multiplier.z = 0.5 - panic/40
	
	if panic > 10:
		panic_bar.value = 11
		contrast = 3
		contrast_noise = 1
		pixelate_size = 10
		pixelate_overlay = 0.9
		color_multiplier = Vector3(2.0,0.1,0.1)
	
	shader_overlay.material.set("shader_parameter/contrast", contrast)
	shader_overlay.material.set("shader_parameter/contrast_noise", contrast_noise)
	shader_overlay.material.set("shader_parameter/pixelate_size", pixelate_size)
	shader_overlay.material.set("shader_parameter/pixelate_overlay", pixelate_overlay)
	shader_overlay.material.set("shader_parameter/color_multiplier", color_multiplier)

func _on_tracer_timer_timeout() -> void:
	tracer.hide()


func _on_heartbeat_timer_timeout() -> void:
	heartbeat_timer.wait_time = heartbeat_speed
	heartbeat_timer_2.start(heartbeat_speed/3)
	beat()

func _on_heartbeat_timer_2_timeout() -> void:
	beat()

func beat():
	audio_stream_player.volume_linear = clamp(panic - 5, 0, 5)/5 * Music.sfx_volume
	audio_stream_player.play()
	if panic > 5:
		camera.fov = 75 - panic/5
		var tween = create_tween()
		tween.tween_property(camera, "fov", 75, 0.1)
