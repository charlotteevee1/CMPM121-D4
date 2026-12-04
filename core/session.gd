## One run at the game: the board and the dragon on it, from the first tick until the
## run ends. Rules that involve more than the dragon (food, score, what the dragon can
## run into) belong here, so Dragon stays about movement and app/ only draws.
class_name Session
extends RefCounted
const GROWTH_PER_FOOD := 1

var board: Board
var dragon: Dragon
var food := Vector2i.ZERO
var score := 0
var rng := RandomNumberGenerator.new()


func _init(grid_size: Vector2i, seed_value := 121) -> void:
	board = Board.bordered(grid_size)
	dragon = Dragon.new(grid_size)
	rng.seed = seed_value  # seeded, so tests can predict where food goes
	place_food()


## One step of the rules. TODO for D4: food, growth, and collisions with the dragon's
## own body and with solid tiles (board.is_solid). Each needs the dragon and something
## else, which is why they go here rather than in Dragon.tick.
func tick() -> void:
	dragon.tick()
	if dragon.body[0] == food:
		score += 1
		dragon.grow(GROWTH_PER_FOOD)
		place_food()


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
