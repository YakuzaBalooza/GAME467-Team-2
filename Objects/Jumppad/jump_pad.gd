extends Node2D
#Jumppad launches the player up based on given force value.

##The vertical velocity of the player when touching this Jumppad.
@export var BounceForce: float = -800.0

func _on_area_2d_body_entered(body: Node2D) -> void:
	if body is Player: #Only move forward if it was Player who collided
		body.velocity.y = BounceForce #Set vertical velocity
		body.on_jumppad = true #Gravity fix var set in player
		
		#Cosmetic stuff (sound and animation)
		$CmnSfx.play()
		$Sprite2D.play("default")
