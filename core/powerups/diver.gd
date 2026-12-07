class_name DiverPowerup
extends "res://core/powerup.gd"


func _init() -> void:
	ticks_left = 30


func start(session: Session) -> void:
	session.ignore_body_collision = true


func end(session: Session) -> void:
	session.ignore_body_collision = false
