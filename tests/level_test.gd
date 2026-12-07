extends "res://tests/test_case.gd"


func test_there_are_at_least_three_levels() -> void:
	assert_true(LevelFiles.names().size() >= 3)


func test_every_level_file_parses() -> void:
	for file_name in LevelFiles.names():
		var level := Level.parse(LevelFiles.read(file_name))
		if level == null:
			failures.append("%s did not parse" % file_name)


func test_the_start_of_every_level_is_clear() -> void:
	for file_name in LevelFiles.names():
		var level := Level.parse(LevelFiles.read(file_name))
		if level == null:
			continue
		var session := Session.new(level.size)
		session.use_level(level)
		for cell in session.dragon.body:
			if session.board.is_solid(cell):
				failures.append("%s: the dragon starts inside a wall at %s" % [file_name, cell])
		var ahead := session.dragon.body[0]
		for i in 3:
			ahead += session.dragon.heading
			if session.board.is_solid(ahead):
				failures.append("%s: a wall is in front of the dragon at %s" % [file_name, ahead])
