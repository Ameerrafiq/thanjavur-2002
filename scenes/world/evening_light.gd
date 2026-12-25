extends OmniLight3D
## A small light that comes on when it gets dark, and that far away costs nothing.

var power := 1.6


func _ready() -> void:
	light_bake_mode = Light3D.BAKE_DISABLED
	distance_fade_enabled = true
	distance_fade_begin = 28.0
	distance_fade_length = 8.0
	TimeManager.changed.connect(_on_time)
	_on_time(TimeManager.hour)


func _on_time(_hour: float) -> void:
	light_energy = power * TimeManager.lamps()
	visible = light_energy > 0.01
