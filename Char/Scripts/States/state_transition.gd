extends State
##The Transition state is used when the player must move between screens.
##Calculation for velocity_dir sourced from: https://www.reddit.com/r/godot/comments/t206my/how_to_get_a_direction_from_a_vector2d/

var velocity_init : Vector2
var velocity_dir : Vector2
var velocity_mag : float
var finished : bool = false

func enter() -> void:
	if parent.on_pole:
		parent.state_machine.change_state(parent.StateNormal)
		return
	velocity_init = parent.velocity
	#Determine cardinal direction to move in while screen transitioning
	var direction : Vector2 = velocity_init.normalized()
	velocity_dir = Vector2.RIGHT.rotated(round(direction.angle() / TAU * 8) * TAU / 8).snapped(Vector2.ONE)
	velocity_mag = (velocity_init * velocity_dir).length()
	#Start timer for this state, transitions back to Normal when done
	$Timer.call_deferred("start")
	await $Timer.timeout
	finished = true

func process_physics(delta: float) -> State:
	parent.velocity = velocity_dir * velocity_mag * delta * 60
	parent.move_and_slide()
	if finished:
		finished = false
		parent.velocity = velocity_init
		return parent.StateNormal
	return null
