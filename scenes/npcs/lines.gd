class_name Lines
extends RefCounted
## Everything people say, from assets/voices/lines.json. A line is [who, English, Tamil]; who is "" for the person you talk to.

static var _all: Dictionary = {}


static func all() -> Dictionary:
	if _all.is_empty():
		_all = JSON.parse_string(FileAccess.get_file_as_string("res://assets/voices/lines.json"))
	return _all


## The lines of a person at one moment, such as "amma/bag".
static func of(key: String) -> Array:
	return all().get(key, [])


## While the town is afraid, and after the end, many people have something else to say. Otherwise "".
static func mood(voice: String) -> String:
	const Step := QuestManager.Step
	var key := voice + ("/proud" if QuestManager.step == Step.DONE else "/fear" if QuestManager.step >= Step.POLICE else "/")
	return key if all().has(key) else ""


## What somebody says today: something about the festival, or else about an ordinary evening.
static func today(voice: String) -> String:
	if mood(voice):
		return mood(voice)
	var festive := "%s/%s" % [voice, ["everyday", "deepavali", "ramadan", "christmas"][Festivals.current]]
	return festive if all().has(festive) else voice + "/everyday"


## The recording of a line in the chosen language, or null.
static func spoken(voice: String, line: Array) -> SpokenLine:
	var file := path(voice, line, Settings.language)
	return load(file) if ResourceLoader.exists(file) else null


static func path(voice: String, line: Array, language: String) -> String:
	return "res://assets/voices/%s/%s_%s.res" % [language, line[0] if line[0] else voice, (line[2] as String).md5_text().left(8)]
