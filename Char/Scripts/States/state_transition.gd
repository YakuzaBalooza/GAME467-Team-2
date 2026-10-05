extends State
##The Transition state is used when the player must move between screens.

func enter() -> void:
	pass #Pass to bypass inherit animation logic, since Normal handles multiple states itself.

func process_physics(delta: float) -> State:
	var direction : Vector2 = parent.velocity.normalized()
	direction.x = int(direction.x)
	direction.y = int(direction.y)
	
	return null
