extends Node

var unlocked_level: int = 1
var speedrun_timer: float = 0.0
var save_data := {
	"1": 0.0,
	"2": 0.0,
	"3": 0.0,
	"4": 0.0,
	"5": 0.0,
	"6": 0.0,
	"unlocked": 1
}
var tutorials_shown := {
	"fist": false,
	"laser": false
}

func _ready() -> void:
	load_game()

func load_game() -> void:
	if !FileAccess.file_exists("user://savegame.save"):
		return
	
	var save_file = FileAccess.open("user://savegame.save", FileAccess.READ)
	var json = JSON.new()
	json.parse(save_file.get_as_text())
	save_data = json.data
	unlocked_level = save_data.unlocked

func save_game() -> void:
	save_data.unlocked = unlocked_level
	var save_file = FileAccess.open("user://savegame.save", FileAccess.WRITE)
	var json_string = JSON.stringify(save_data)
	save_file.store_line(json_string)
