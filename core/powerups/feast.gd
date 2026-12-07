class_name FeastPowerup
extends "res://core/powerup.gd"


func _init() -> void:
	ticks_left = 60
	message = "Feast: many food appears"


func start(session: Session) -> void:
	for i in 5:
		var free_cell := session.get_random_free_cell()
		if free_cell != Vector2i(-1, -1):
			session.bonus_foods.append(free_cell)


func end(session: Session) -> void:
	session.bonus_foods.clear()
