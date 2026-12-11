## Engine adapter: keeps the clock, passes keys to the Session, and draws what it holds.
## It never decides rules: those live in core/session.gd.
extends Node3D

const GRID := Vector2i(48, 48)  # your call: bigger grids make the dragon feel finer
const TICK_SECONDS := 0.1
const CAMERA_OFFSET := Vector3(0, 11, 7.5)  # above and behind the head
const DIRECTIONS := {
	"ui_up": Vector2i.UP,
	"ui_down": Vector2i.DOWN,
	"ui_left": Vector2i.LEFT,
	"ui_right": Vector2i.RIGHT,
}

var session := Session.new(GRID)
var meshes := {}  # kit piece name -> Mesh, shared by everything that shows it (Flyweight)
var segments: Array[MeshInstance3D] = []
var camera := Camera3D.new()
var food := MeshInstance3D.new()
var score_label := Label.new()
var center_label := Label.new()
var powerup_label := Label.new()
var stage: Stage
var level_names: Array[String] = []
var level_index := 0
var powerup_mesh := MeshInstance3D.new()
var bonus_food_meshes: Array[MeshInstance3D] = []
var powerup_meshes

var _clock := 0.0


func _ready() -> void:
	meshes = Stage.load_kit()

	powerup_meshes = {
		KleptomaniacPowerup: meshes["crab"],
		DiverPowerup: meshes["starfish"],
		FeastPowerup: meshes["shell"]
	}

	level_names = LevelFiles.names()
	session = _new_session()
	add_child(food)
	food.mesh = meshes["food"]
	add_child(powerup_mesh)

	## ui
	var ui := CanvasLayer.new()
	add_child(ui)

	ui.add_child(score_label)
	score_label.position = Vector2(20, 20)
	score_label.add_theme_font_size_override("font_size", 28)

	ui.add_child(center_label)
	center_label.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	center_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	center_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	center_label.add_theme_font_size_override("font_size", 48)

	ui.add_child(powerup_label)
	powerup_label.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	powerup_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	powerup_label.position = Vector2i(0, 20)
	powerup_label.add_theme_font_size_override("font_size", 28)

	_build_stage()
	_draw_dragon()
	_draw_food()
	_update_ui()


## Input arrives as events, so even a tap shorter than one frame is never missed.
func _unhandled_input(event: InputEvent) -> void:
	# game over or level complete: any new key press continues
	var run_ended := session.game_over or session.level_complete
	if run_ended and event is InputEventKey and event.is_pressed() and not event.is_echo():
		if session.level_complete and not level_names.is_empty():
			level_index = (level_index + 1) % level_names.size()
		session = _new_session()
		segments.clear()
		for child in get_children():
			if child == food or child == powerup_mesh:
				continue
			if child in bonus_food_meshes:
				continue
			if child is MeshInstance3D:
				child.queue_free()
		stage.queue_free()
		stage = Stage.new(session.board.tiles, meshes)
		add_child(stage)
		_update_ui()
		return

	for action in DIRECTIONS:
		if event.is_action_pressed(action):
			session.started = true
			session.dragon.turn(DIRECTIONS[action])


func _process(delta: float) -> void:
	_clock += delta
	while _clock >= TICK_SECONDS:
		_clock -= TICK_SECONDS
		session.tick()
		_draw_dragon()
		_draw_food()
		_draw_powerups()
		_update_ui()
	_follow(delta)


## Sky, light, and tiles live in app/stage.gd; the camera follows the head.
func _build_stage() -> void:
	stage = Stage.new(session.board.tiles, meshes)
	add_child(stage)
	add_child(camera)
	camera.position = _center(session.dragon.body[0]) + CAMERA_OFFSET


## Ease toward the head each frame, so the camera glides while the dragon steps.
func _follow(delta: float) -> void:
	var target := _center(session.dragon.body[0]) + CAMERA_OFFSET
	camera.position = camera.position.lerp(target, 1 - exp(-3 * delta))
	camera.look_at(camera.position - CAMERA_OFFSET)


func _draw_dragon() -> void:
	var body := session.dragon.body
	while segments.size() < body.size():
		var segment := MeshInstance3D.new()
		add_child(segment)
		segments.append(segment)
	var placed := Kit.layout(body)
	for i in segments.size():
		var segment := segments[i]
		segment.visible = i < body.size()
		if not segment.visible:
			continue
		var cell := body[i]
		segment.mesh = meshes[Kit.Piece.keys()[placed[i][0]].to_lower()]
		segment.position = _center(cell)
		segment.rotation.y = placed[i][1] * PI / 2


func _draw_food() -> void:
	# Move food to center of its cell (session.food cell)
	food.position = _center(session.food)


func _draw_powerups() -> void:
	if session.powerup_pos != Vector2i(-1, -1):
		powerup_mesh.mesh = powerup_meshes[session.random_powerup]
		powerup_mesh.visible = true
		powerup_mesh.position = _center(session.powerup_pos)
	else:
		powerup_mesh.visible = false

	while bonus_food_meshes.size() < session.bonus_foods.size():
		var food_mesh := MeshInstance3D.new()
		food_mesh.mesh = meshes["food"]
		add_child(food_mesh)
		bonus_food_meshes.append(food_mesh)

	for i in bonus_food_meshes.size():
		if i < session.bonus_foods.size():
			bonus_food_meshes[i].visible = true
			bonus_food_meshes[i].position = _center(session.bonus_foods[i])
		else:
			bonus_food_meshes[i].visible = false


func _update_ui() -> void:
	score_label.text = (
		"Level %d  Fish %d/%d" % [level_index + 1, session.score, Session.FISH_TO_CLEAR]
	)

	if session.active_powerup:
		powerup_label.text = session.active_powerup.message
	else:
		powerup_label.text = ""

	if not session.started:
		center_label.text = "Press any arrow key to start"
	elif session.game_over:
		center_label.text = "Game Over\nPress any key to try again"
	elif session.level_complete:
		center_label.text = "Level Complete!\nPress any key for the next level"
	else:
		center_label.text = ""


func _center(cell: Vector2i) -> Vector3:
	return Vector3(cell.x + 0.5, 0, cell.y + 0.5)


## A fresh run on the current level. Falls back to the plain bordered board if
## there are no level files or the level does not parse.
func _new_session() -> Session:
	if level_names.is_empty():
		return Session.new(GRID)
	var level := Level.parse(LevelFiles.read(level_names[level_index]))
	if level == null:
		return Session.new(GRID)
	var new_session := Session.new(level.size)
	new_session.use_level(level)
	return new_session
