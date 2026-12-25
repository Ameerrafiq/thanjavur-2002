extends Node
## What the player chose in the settings menu. Remembered in a small file outside the project.

signal changed

const FILE := "user://settings.cfg"

var language := "ta"       ## the language people speak: "ta" or "en". Subtitles are always English.
var tamil_words := true    ## also show the Tamil words above the subtitle
var sound := 1.0
var music := 1.0
var mouse := 1.0
var full_screen := false

var _quiet := DisplayServer.get_name() == "headless"  # tests neither read nor write the choices of the player


func _ready() -> void:
	AudioServer.add_bus()
	AudioServer.set_bus_name(1, "Music")
	full_screen = get_window().mode >= Window.MODE_FULLSCREEN
	var file := ConfigFile.new()
	if not _quiet and file.load(FILE) == OK:
		for key: String in ["language", "tamil_words", "sound", "music", "mouse"]:
			set(key, file.get_value("game", key, get(key)))
	_apply()


func choose(key: String, value: Variant) -> void:
	set(key, value)
	_apply()
	if key == "full_screen":
		get_window().mode = Window.MODE_FULLSCREEN if value else Window.MODE_WINDOWED
	elif not _quiet:
		var file := ConfigFile.new()
		for each: String in ["language", "tamil_words", "sound", "music", "mouse"]:
			file.set_value("game", each, get(each))
		file.save(FILE)
	changed.emit()


func _apply() -> void:
	AudioServer.set_bus_volume_linear(0, sound)
	AudioServer.set_bus_volume_linear(1, music)
