## Finds and reads the level text files in levels/. File access lives in app/ so
## that core/ stays free of the engine.
class_name LevelFiles
extends RefCounted

const FOLDER := "res://levels"


## Every level file name in levels/, in alphabetical order.
static func names() -> Array[String]:
	var found: Array[String] = []
	for file_name in DirAccess.get_files_at(FOLDER):
		if file_name.ends_with(".txt"):
			found.append(file_name)
	found.sort()
	return found


## The text of one level file.
static func read(file_name: String) -> String:
	return FileAccess.get_file_as_string(FOLDER + "/" + file_name)
