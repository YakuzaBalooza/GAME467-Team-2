extends State
##The Transition state is used when the player must move between screens.
##Calculation for velocity_dir sourced from: https://www.reddit.com/r/godot/comments/t206my/how_to_get_a_direction_from_a_vector2d/

##Initial velocity when entering this state.
var velocity_init : Vector2
##Direction of initial velocity, as a normalized vector.
var velocity_dir : Vector2
##Magnitude (speed) of initial velocity.
var velocity_mag : float
##Whether transition has finished or not.
var finished : bool = false

func enter() -> void:
	#Correct player state back to StateNormal if we somehow hit ObjScreen on swing pole
	if parent.on_pole:
		parent.state_machine.change_state(parent.StateNormal)
		return
	
	velocity_init = parent.velocity #Save initial velocity when entering this state
	#Determine cardinal direction to move in while screen transitioning
	var direction : Vector2 = velocity_init.normalized()
	velocity_dir = Vector2.RIGHT.rotated(round(direction.angle() / TAU * 8) * TAU / 8).snapped(Vector2.ONE)
	velocity_mag = (velocity_init * velocity_dir).length()
	#Start timer for this state, transitions back to Normal when done
	$Timer.call_deferred("start")
	await $Timer.timeout
	finished = true

func process_physics(delta: float) -> State:
	#Set velocity based on calculations when entering this state
	parent.velocity = velocity_dir * velocity_mag * delta * 60
	parent.move_and_slide()
	#Go back to StateNormal when transition is finished
	if finished:
		finished = false
		parent.velocity = velocity_init
		return parent.StateNormal
	return null
