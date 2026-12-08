extends Node2D

var sprites : Array = [
	"res://assets/clock.webp",
	"res://assets/clock_fill.png",
	"res://assets/dial.png",
	"res://assets/grap.png",
	"res://assets/grappled.png",
	"res://assets/heart.png",
	"res://assets/knob.png",
	"res://assets/overlay.png",
	"res://assets/rubiks2.png",
	"res://assets/rubiks.png",
	"res://assets/enemy/Blahaj.png",
	"res://assets/enemy/eye_enemy.webp",
	"res://assets/enemy/iris_shoot.webp",
	"res://assets/enemy/pig.png",
	"res://assets/enemy/tnt.png",
	"res://assets/attack/hand_punch.png",
	"res://assets/attack/water_gun.png",
	"res://assets/mouse.png"
]
const SPRITEFALL_SPRITE = preload("res://scenes/spritefall_sprite.tscn")

func _on_timer_timeout() -> void:
	var sprite = SPRITEFALL_SPRITE.instantiate()
	add_child(sprite)
	sprite.texture = load(sprites.pick_random())
	sprite.global_position = Vector2(randf_range(0, get_viewport().size.x) , -500)
	$Timer.wait_time = randf_range(0.1, 0.2)
