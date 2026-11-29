extends State
##The Cutscene state is for any time the player should not do anything, like during dialogue.

func enter() -> void:
	parent.velocity = Vector2.ZERO

func process_physics(delta: float) -> State:
	if !parent.is_on_floor():
		var s : float = 2.5
		parent.velocity += parent.get_gravity() * delta * s
	parent.velocity.x = 0.0
	parent.move_and_slide()
	return null
