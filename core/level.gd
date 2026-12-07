## A level read from text: one character per cell, and a legend that says which
## tile kind each character means. Adding a level is a new text file, not new code.
class_name Level
extends RefCounted

## What each character in a level file means.
const LEGEND := {
	".": "floor",
	"#": "wall",
}

var size: Vector2i
var tiles := {}  # Vector2i cell -> tile kind name


## Read a level from text. Returns null if the rows are uneven or a character is
## not in the LEGEND.
static func parse(text: String) -> Level:
	var rows: Array[String] = []
	for line in text.split("\n"):
		var row := line.strip_edges()
		if row != "":
			rows.append(row)
	if rows.is_empty():
		push_warning("The level text is empty")
		return null
	var level := Level.new()
	level.size = Vector2i(rows[0].length(), rows.size())
	for y in rows.size():
		if rows[y].length() != level.size.x:
			push_warning("Level row %d is not the same length as row 0" % y)
			return null
		for x in rows[y].length():
			var character := rows[y][x]
			if not LEGEND.has(character):
				push_warning("Level has an unknown character %s at row %d" % [character, y])
				return null
			level.tiles[Vector2i(x, y)] = LEGEND[character]
	return level
