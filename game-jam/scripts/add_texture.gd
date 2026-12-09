extends Node

@export var new_material :  Material

func _ready():
	set_texture(self)

func set_texture(node):
	if node.get_script() == load("res://scripts/add_texture.gd") && node != self:
		return
	if node is MeshInstance3D:
		node.set_surface_override_material(0, new_material)
	for child in node.get_children():
		set_texture(child)
