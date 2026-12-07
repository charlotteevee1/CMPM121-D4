extends "res://tests/test_case.gd"


func test_kleptomaniac_steers_dragon_towards_food() -> void:
	var session := Session.new(Vector2i(10, 10))
	session.started = true
	session.dragon.body = [Vector2i(5, 5), Vector2i(4, 5), Vector2i(3, 5)]
	session.dragon.heading = Vector2i.RIGHT
	session.food = Vector2i(5, 9)

	var kleptomaniac := KleptomaniacPowerup.new()
	session.active_powerup = kleptomaniac
	kleptomaniac.start(session)
	session.tick()

	assert_eq(session.dragon.body[0], Vector2i(5, 6))


func test_diver_powerup_prevents_body_collision() -> void:
	var session := Session.new(Vector2i(10, 10))
	session.started = true
	var diver := DiverPowerup.new()
	session.active_powerup = diver
	diver.start(session)

	session.dragon.body = [Vector2i(5, 5), Vector2i(6, 6), Vector2i(5, 6), Vector2i(4, 6)]
	session.dragon.heading = Vector2i.RIGHT
	session.tick()

	assert_eq(session.game_over, false)


func test_feast_powerup_spawns_extra_food() -> void:
	var session := Session.new(Vector2i(10, 10))
	session.started = true
	var feast := FeastPowerup.new()
	session.active_powerup = feast
	feast.start(session)

	assert_eq(session.bonus_foods.size(), 5)
