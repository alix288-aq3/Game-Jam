extends Control

@export var player: CharacterBody3D
@onready var viewmodel_grapple: TextureRect = $ViewmodelGrapple
@onready var viewmodel_weapon: TextureRect = $ViewmodelWeapon
@onready var grapple_line: Line2D = $ViewmodelGrapple/GrappleLine

func _process(delta: float) -> void:
	if player.grappled:
		viewmodel_grapple.scale = Vector2(1.0, 1.0)
		grapple_line.visible = true
		
		var grapple_line_target = get_viewport().get_camera_3d().unproject_position(player.grappled_to)
		grapple_line_target -= viewmodel_grapple.position
		if get_viewport().get_camera_3d().is_position_behind(player.grappled_to):
			grapple_line_target = Vector2(0,0)
		grapple_line.points = PackedVector2Array([Vector2(0,0), grapple_line_target])
	else:
		viewmodel_grapple.scale = Vector2(0.7, 0.7)
		grapple_line.visible = false
