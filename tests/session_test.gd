extends "res://tests/test_case.gd"


func test_a_tick_moves_the_dragon_head() -> void:
	var session := Session.new(Vector2i(10, 10))
	session.started = true
	session.tick()
	assert_eq(session.dragon.body[0], Vector2i(6, 5))


func test_the_dragon_starts_on_open_floor_inside_a_wall() -> void:
	var session := Session.new(Vector2i(10, 10))
	assert_true(session.board.is_solid(Vector2i(0, 0)))
	assert_true(not session.board.is_solid(session.dragon.body[0]))


func test_eating_food_adds_one_to_the_score() -> void:
	var session := Session.new(Vector2i(10, 10))
	session.started = true
	session.food = Vector2i(6, 5)  # the cell right in front of the head
	session.tick()
	assert_eq(session.score, 1)


func test_eating_food_grows_the_body_by_one() -> void:
	var session := Session.new(Vector2i(10, 10))
	session.started = true
	session.food = Vector2i(6, 5)
	session.tick()
	session.food = Vector2i(1, 1)  # move the new food away so it is not eaten too
	session.tick()
	assert_eq(session.dragon.body.size(), 5)  # started at 4


func test_new_food_never_appears_on_the_body_or_a_wall() -> void:
	var session := Session.new(Vector2i(10, 10))
	for i in 50:
		session.place_food()
		assert_true(not session.dragon.body.has(session.food))
		assert_true(not session.board.is_solid(session.food))


func test_hitting_a_wall_ends_the_run() -> void:
	var session := Session.new(Vector2i(10, 10))
	session.started = true
	session.dragon.body[0] = Vector2i(9, 5)
	session.dragon.heading = Vector2i.RIGHT
	session.tick()
	assert_true(session.game_over)


func test_biting_the_body_ends_the_run() -> void:
	var session := Session.new(Vector2i(10, 10))
	session.started = true
	session.dragon.body = [
		Vector2i(5, 5), Vector2i(6, 5), Vector2i(6, 6), Vector2i(5, 6), Vector2i(4, 6)
	]
	session.dragon.heading = Vector2i.RIGHT
	session.tick()
	assert_true(session.game_over)


func test_chasing_your_own_tail_into_the_cell_it_is_leaving_is_safe() -> void:
	var session := Session.new(Vector2i(10, 10))
	session.started = true
	var tail := Vector2i(5, 4)
	session.dragon.body = [Vector2i(5, 5), Vector2i(6, 5), Vector2i(6, 4), tail]
	session.dragon.heading = Vector2i.UP
	session.tick()
	assert_eq(session.game_over, false)


func test_nothing_moves_until_the_first_arrow_key() -> void:
	var session := Session.new(Vector2i(10, 10))
	var start_head := session.dragon.body[0]
	session.tick()
	assert_eq(session.dragon.body[0], start_head)


func test_eating_enough_fish_completes_the_level() -> void:
	var session := Session.new(Vector2i(20, 10))
	session.started = true
	for i in Session.FISH_TO_CLEAR:
		assert_true(not session.level_complete)
		session.food = session.dragon.body[0] + session.dragon.heading
		session.tick()
	assert_true(session.level_complete)
