extends State
##The Cutscene state is for any time the player should not do anything, like during dialogue.

func enter() -> void:
	pass #Pass to bypass inherit animation logic, since Normal handles multiple states itself.

func process_physics(_delta: float) -> State:
	parent.velocity = Vector2.ZERO
	parent.move_and_slide()
	return null
