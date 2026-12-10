extends Control

@export var player: CharacterBody3D
@export var chaos: float = 0
@export var chaos_offset: float = 0
@export var noise: float = 0
@onready var viewmodel_grapple: TextureRect = $ViewmodelGrapple
@onready var viewmodel_weapon: TextureRect = $ViewmodelWeapon
@onready var grapple_line: Line2D = $ViewmodelGrapple/GrappleLine
@onready var shader_overlay: ColorRect = $ShaderOverlay
@onready var chaos_bar: TextureRect = $ChaosBar
@onready var animation_player: AnimationPlayer = $ViewmodelWeapon/AnimationPlayer
@onready var crosshair: TextureRect = $Crosshair
@onready var health_bar: TextureProgressBar = $HealthBar
@onready var tracer: Line2D = $Tracer
@onready var laser: Line2D = $Laser
@onready var tracer_timer: Timer = $Tracer/Timer
@onready var weapon_change_bar: TextureProgressBar = $WeaponChangeBar
var noise_current := noise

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

func _process(_delta: float) -> void:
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
	chaos = floor(player.enemies_killed / 5)
	chaos += chaos_offset
	chaos = clamp(chaos, 0, 11)
	
	chaos_bar.value = chaos
	var contrast = chaos/10 + 1.5
	var contrast_noise = chaos/25
	var pixelate_size = chaos/4 + 4
	var pixelate_overlay = 1
	var color_multiplier: Vector3 = Vector3(1,1,1)
	color_multiplier.x = chaos/20 + 1
	color_multiplier.y = 0.7 - chaos/20
	color_multiplier.z = 0.5 - chaos/40
	
	if chaos > 10:
		chaos_bar.value = 11
		contrast = 3
		contrast_noise = 1
		pixelate_size = 10
		pixelate_overlay = 0.9
		color_multiplier = Vector3(1.7,0.3,0.3)
	
	shader_overlay.material.set("shader_parameter/contrast", contrast)
	shader_overlay.material.set("shader_parameter/contrast_noise", contrast_noise)
	shader_overlay.material.set("shader_parameter/pixelate_size", pixelate_size)
	shader_overlay.material.set("shader_parameter/pixelate_overlay", pixelate_overlay)
	shader_overlay.material.set("shader_parameter/color_multiplier", color_multiplier)

func _on_tracer_timer_timeout() -> void:
	tracer.hide()
