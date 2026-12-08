extends Area2D
#Changes the Rock's current growth stage when entered.

##The growth stage the Rock should be at when the player enters.
@export var growth : int = 0

func _on_body_entered(body: Node2D) -> void:
	if body is Player:
		body.rock_growth = growth
