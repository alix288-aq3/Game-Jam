extends AudioStreamPlayer

const MENU = preload("uid://df7kx2b0tvy2s")
const GAMEOVER = preload("uid://nuisjgiiy1l0")
const PHASE_1 = preload("uid://c6gxroe3o23xd")
const PHASE_2 = preload("uid://p1qu600rh1fy")
const PHASE_3 = preload("uid://by7b16xat7q7d")
const BOSS = preload("uid://kxbk15wv5mwd")
const WIN = preload("uid://c68sbx4xgw4av")

@onready var player2: AudioStreamPlayer = $AudioStreamPlayer
@onready var player3: AudioStreamPlayer = $AudioStreamPlayer2

var main_loop := false
var ui
var sfx_volume := 0.5
var music_volume := 0.3
var music_mode : int = 1

func play_music(songname: String):
	if playing:
		return
	main_loop = false
	match songname:
		"menu":
			stream = MENU
		"main":
			main_loop = true
			ui = get_tree().current_scene.get_node("BaseLevelNode/UI")
			stream = PHASE_1
			player2.stream = PHASE_2
			player3.stream = PHASE_3
			player2.play()
			player3.play()
		"gameover":
			stream = GAMEOVER
		"boss":
			stream = BOSS
		"win":
			stream = WIN
	volume_linear = music_volume
	play()
	if !main_loop:
		player2.stop()
		player3.stop()
		music_mode = 1

func _process(_delta: float) -> void:
	if !main_loop:
		return
	if !is_instance_valid(ui):
		player3.volume_linear = 0
		player2.volume_linear = 0
		volume_linear = 1 * music_volume
		if get_tree().current_scene.find_child("UI"):
			ui = get_tree().current_scene.get_node("BaseLevelNode/UI")
		return
	
	if ui.panic > 10:
		player3.volume_linear = 1 * music_volume
		player2.volume_linear = 0
		volume_linear = 0
		music_mode = 3
	elif ui.panic > 5:
		player3.volume_linear = 0
		player2.volume_linear = 1 * music_volume
		volume_linear = 0
		music_mode = 2
	else:
		player3.volume_linear = 0
		player2.volume_linear = 0
		volume_linear = 1 * music_volume
		music_mode = 1

func update_volume():
	match music_mode:
		1:
			volume_linear = music_volume
			player2.volume_linear = 0
			player3.volume_linear = 0
		2:
			volume_linear = 0
			player2.volume_linear = music_volume
			player3.volume_linear = 0
		3:
			volume_linear = 0
			player2.volume_linear = 0
			player3.volume_linear = music_volume
