## One run at the game: the board and the dragon on it, from the first tick until the
## run ends. Rules that involve more than the dragon (food, score, what the dragon can
## run into) belong here, so Dragon stays about movement and app/ only draws.
class_name Session
extends RefCounted
const GROWTH_PER_FOOD := 1
const FISH_TO_CLEAR := 5

var board: Board
var dragon: Dragon
var food := Vector2i.ZERO
var score := 0
var rng := RandomNumberGenerator.new()
var started := false
var game_over := false
var level_complete := false

# powerup variables
var powerup_pos := Vector2i(-1, -1)
var active_powerup: Powerup = null
var available_powerups := [KleptomaniacPowerup, DiverPowerup, FeastPowerup]
var bonus_foods: Array[Vector2i] = []
var ignore_body_collision := false
var random_powerup
var _ticks_since_powerup := 0


func _init(grid_size: Vector2i, seed_value := 121) -> void:
	board = Board.bordered(grid_size)
	dragon = Dragon.new(grid_size)
	rng.seed = seed_value  # seeded, so tests can predict where food goes
	place_food()


## One step of the rules. TODO for D4: food, growth, and collisions with the dragon's
## own body and with solid tiles (board.is_solid). Each needs the dragon and something
## else, which is why they go here rather than in Dragon.tick.
func tick() -> void:
	if not started or game_over or level_complete:
		return

	if active_powerup:
		active_powerup.tick(self)
		active_powerup.ticks_left -= 1
		if active_powerup.ticks_left <= 0:
			active_powerup.end(self)
			active_powerup = null

	dragon.tick()
	var head := dragon.body[0]

	# wall collision
	if board.is_solid(head) or (not ignore_body_collision and _is_biting_body()):
		game_over = true
		return

	if head == food:
		_eat_food()
		place_food()

	var eaten_bonus := -1
	for i in bonus_foods.size():
		if head == bonus_foods[i]:
			_eat_food()
			eaten_bonus = i
			break
	if eaten_bonus != -1:
		bonus_foods.remove_at(eaten_bonus)

	if head == powerup_pos:
		if active_powerup:
			active_powerup.end(self)
		active_powerup = random_powerup.new()
		active_powerup.start(self)
		powerup_pos = Vector2i(-1, -1)

	_ticks_since_powerup += 1
	if powerup_pos == Vector2i(-1, -1) and _ticks_since_powerup > 30:
		random_powerup = available_powerups[rng.randi_range(0, available_powerups.size() - 1)]
		powerup_pos = get_random_free_cell()
		_ticks_since_powerup = 0


func _is_biting_body() -> bool:
	for i in range(1, dragon.body.size()):
		if dragon.body[i] == dragon.body[0]:
			return true
	return false


func _eat_food() -> void:
	score += 1
	dragon.grow(GROWTH_PER_FOOD)
	if score >= FISH_TO_CLEAR:
		level_complete = true


## Put the food on a random free cell: not solid, and not under the dragon.
func place_food() -> void:
	var free_cells: Array[Vector2i] = []
	for cell: Vector2i in board.tiles:
		if board.is_solid(cell):
			continue
		if cell in dragon.body:
			continue
		free_cells.append(cell)
	if free_cells.is_empty():
		return
	var pick := rng.randi_range(0, free_cells.size() - 1)
	food = free_cells[pick]


func get_random_free_cell() -> Vector2i:
	var free_cells: Array[Vector2i] = []
	for cell: Vector2i in board.tiles:
		if (
			board.is_solid(cell)
			or cell in dragon.body
			or cell == food
			or cell == powerup_pos
			or cell in bonus_foods
		):
			continue
		free_cells.append(cell)
	if free_cells.is_empty():
		return Vector2i(-1, -1)
	return free_cells[rng.randi_range(0, free_cells.size() - 1)]


## Swap the board for a level read from text, then put the food on it.
func use_level(level: Level) -> void:
	board = Board.new()
	board.size = level.size
	board.tiles = level.tiles
	place_food()
