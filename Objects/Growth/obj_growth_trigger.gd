extends Area2D

@export var growth : int = 0

func _on_body_entered(body: Node2D) -> void:
	if body is Player:
		body.rock_growth = growth
