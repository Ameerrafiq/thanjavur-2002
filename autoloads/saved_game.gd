class_name SavedGame
extends RefCounted
## One saved game, in a small file outside the project: the step of the story, the bag, the pocket, the notebook, the time and the place.
## It is written by itself after every step and when you leave; "Continue" in the start menu reads it.

const FILE := "user://saved_game.cfg"
## Tests use their own file, so they never touch the game of the player.
const TEST_FILE := "user://saved_game_test.cfg"


static func path() -> String:
	return TEST_FILE if DisplayServer.get_name() == "headless" else FILE


static func exists() -> bool:
	return FileAccess.file_exists(path())


static func write(values: Dictionary) -> void:
	var file := ConfigFile.new()
	for key: String in values:
		file.set_value("evening", key, values[key])
	var problem := file.save(path())
	if problem != OK:
		push_warning("The game could not be saved: " + error_string(problem))


## Empty when there is nothing, or when the file is damaged.
static func read() -> Dictionary:
	var file := ConfigFile.new()
	var values := {}
	if file.load(path()) == OK and file.has_section("evening"):
		for key in file.get_section_keys("evening"):
			values[key] = file.get_value("evening", key)
	for needed: String in ["step", "bag", "hour", "day", "festival", "money", "food", "notes", "seen", "place"]:
		if not values.has(needed):
			return {}
	return values


static func forget() -> void:
	if exists():
		DirAccess.remove_absolute(path())
