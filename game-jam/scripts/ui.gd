extends Control

@export var player: CharacterBody3D
@export var chaos: float = 0
@onready var viewmodel_grapple: TextureRect = $ViewmodelGrapple
@onready var viewmodel_weapon: TextureRect = $ViewmodelWeapon
@onready var grapple_line: Line2D = $ViewmodelGrapple/GrappleLine
@onready var shader_overlay: ColorRect = $ShaderOverlay
@onready var chaos_bar: TextureRect = $ChaosBar

func _process(_delta: float) -> void:
	# Drawing grapple line
	if player.grappled:
		viewmodel_grapple.texture = load("res://assets/grappled.webp")
		viewmodel_grapple.scale = Vector2(0.7, 0.7)
		grapple_line.visible = true
		if get_viewport().get_camera_3d().is_position_behind(player.grappled_to):
			grapple_line.visible = false
		
		var grapple_line_point
		player.grapple_line_raycast.global_position = player.camera.global_position
		player.grapple_line_raycast.target_position = get_viewport().get_camera_3d().project_position(grapple_line.position, 0.1)
		if !player.grapple_line_raycast.is_colliding():
			player.grapple_line_raycast.global_position = get_viewport().get_camera_3d().project_position(grapple_line.position, 0.1)
			player.grapple_line_raycast.target_position = player.grapple_line_raycast.global_position - player.grappled_to
			if player.grapple_line_raycast.is_colliding():
				grapple_line_point = player.grapple_line_raycast.get_collision_point()
			else:
				grapple_line_point = player.grappled_to
		else:
			grapple_line_point = player.grappled_to
		
		var grapple_line_target = get_viewport().get_camera_3d().unproject_position(grapple_line_point)
		grapple_line_target -= viewmodel_grapple.position
		grapple_line.points = PackedVector2Array([Vector2(0,0), grapple_line_target])
	else:
		viewmodel_grapple.texture = load("res://assets/grap.webp")
		viewmodel_grapple.scale = Vector2(0.5, 0.5)
		grapple_line.visible = false
	
	# Chaos
	chaos = clamp(chaos, 0, 11)
	chaos_bar.value = chaos
	var contrast = chaos/10 + 1.5
	var contrast_noise = chaos/25
	var pixelate_size = chaos/4 + 3
	var pixelate_overlay = 1
	var color_multiplier: Vector3 = Vector3(1,1,1)
	color_multiplier.x = chaos/20 + 1
	color_multiplier.z = 1 - chaos/20
	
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
	
