extends SceneTree
## Packs the lines of tools/make_voices.py into assets/voices/ta and assets/voices/en, small enough for git, and removes old ones.
## godot --headless --path . --script tools/pack_voices.gd -- <voices folder>


func _initialize() -> void:
	var from := OS.get_cmdline_user_args()[0].path_join("made")
	var needed: Dictionary = {}
	for rows: Array in (JSON.parse_string(FileAccess.get_file_as_string("res://assets/voices/lines.json")) as Dictionary).values():
		for row: Array in rows:
			needed[(row[2] as String).md5_text().left(8)] = true
	for language: String in ["ta", "en"]:
		var to := "res://assets/voices/" + language
		DirAccess.make_dir_recursive_absolute(to)
		var count := 0
		for file in DirAccess.get_files_at(from.path_join(language)):
			var name := file.get_basename()
			if file.get_extension() != "wav" or not needed.has(name.right(8)):
				continue
			var line := SpokenLine.new()
			line.sound = AudioStreamWAV.load_from_file(from.path_join(language).path_join(file), {"compress/mode": 2})
			line.face = FileAccess.get_file_as_bytes(from.path_join(language).path_join(name + ".face"))
			if ResourceSaver.save(line, to.path_join(name + ".res"), ResourceSaver.FLAG_COMPRESS) == OK:
				count += 1
		for file in DirAccess.get_files_at(to):
			if not needed.has(file.get_basename().right(8)):
				DirAccess.remove_absolute(to.path_join(file))
		print("%s: %d lines" % [language, count])
	quit()
