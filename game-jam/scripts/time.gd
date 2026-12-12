extends Label

@export var level: int = 1

func _ready() -> void:
	text = str( "%.1f" % Global.save_data[str(level)] )
	if text == "0.0":
		text = ""
