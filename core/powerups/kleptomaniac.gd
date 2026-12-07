class_name KleptomaniacPowerup
extends "res://core/powerup.gd"


func _init() -> void:
	ticks_left = 60
	message = "Kleptomaniac: autopilot towards food"


func tick(session: Session) -> void:
	var head := session.dragon.body[0]
	var target := session.food
	var diff := target - head
	if abs(diff.x) > abs(diff.y):
		session.dragon.turn(Vector2i.RIGHT if diff.x > 0 else Vector2i.LEFT)
	else:
		session.dragon.turn(Vector2i.DOWN if diff.y > 0 else Vector2i.UP)
