extends State
##The Cutscene state is for any time the player should not do anything, like during dialogue.

##If true, walk off to the right.
var final_walk : bool = false

func enter() -> void:
	#Zero velocity to prevent carrying past state's velocity into this state
	parent.velocity = Vector2.ZERO

func process_physics(delta: float) -> State:
	#Apply gravity if in air
	if !parent.is_on_floor():
		var s : float = 2.5
		parent.velocity += parent.get_gravity() * delta * s
	
	#Set horizontal speed based on if in final cutscene walk or not
	if final_walk: parent.velocity.x = 300.0
	else: parent.velocity.x = 0.0
	parent.move_and_slide()
	return null
