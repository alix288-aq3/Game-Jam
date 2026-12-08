extends Node

@export var new_material :  Material

func _ready():
	set_texture(self)

func set_texture(node):
	if node is MeshInstance3D:
		node.set_surface_override_material(0, new_material)
	for child in node.get_children():
		set_texture(child)
