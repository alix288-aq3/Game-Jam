extends GridContainer

@onready var level_2: TextureButton = $Level2
@onready var level_3: TextureButton = $Level3
@onready var level_4: TextureButton = $Level4
@onready var level_5: TextureButton = $Level5
@onready var level_6: TextureButton = $Level6

func _ready() -> void:
	level_2.disabled = Global.unlocked_level < 2
	level_3.disabled = Global.unlocked_level < 3
	level_4.disabled = Global.unlocked_level < 4
	level_5.disabled = Global.unlocked_level < 5
	level_6.disabled = Global.unlocked_level < 6

func _on_test_level_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/levels/test_level.tscn")
	Music.stop()

func _on_level1_pressed() -> void:
	Global.speedrun_timer = 0.0
	get_tree().change_scene_to_file("res://scenes/levels/level_1.tscn")
	Music.stop()

func _on_level_2_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/levels/level_2.tscn")
	Music.stop()

func _on_level_3_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/levels/level_3.tscn")
	Music.stop()

func _on_level_4_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/levels/level_4.tscn")
	Music.stop()

func _on_level_5_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/levels/level_5.tscn")
	Music.stop()

func _on_boss_level_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/levels/boss_arena.tscn")
	Music.stop()

func _on_back_button_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/main_menu.tscn")
