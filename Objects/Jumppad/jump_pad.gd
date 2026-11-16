extends Node2D

@export var BounceForce: float = -800.0

func _on_area_2d_body_entered(body: Node2D) -> void:
	if body is Player:
		body.velocity.y = BounceForce
		body.on_jumppad = true
		$CmnSfx.play()
		$Sprite2D.play("default")
