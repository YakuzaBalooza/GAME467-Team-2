class_name StateMachine extends Node
#StateMachine controls and manages the current state the parent is in.
#Based on: https://shaggydev.com/2023/10/08/godot-4-state-machines/

##The current State this StateMachine is working with.
var state_cur : State
##The initial, starting State. This is initialized in init().
@export var state_start : State

##Called by Player parent in ready(); setup and start running state_start.
func init(parent: Player) -> void:
	#Pass input ref to children (all States)
	for c in get_children():
		c.parent = parent
	
	#Initialize to starting State
	change_state(state_start)

##Change to new State, preferablly a child of this StateMachine.
func change_state(new_state: State) -> void:
	#Exit the current State, if valid
	if state_cur:
		pass
	
	#Change to new input State
	state_cur = new_state
	state_cur.enter()

##State's version of process(), called by Player. Automatically handles State changes.
func process_frame(delta: float) -> void:
	var new : State = state_cur.process_frame(delta)
	if new: change_state(new)

##State's version of physics_process(), called by Player. Automatically handles State changes.
func process_physics(delta: float) -> void:
	var new : State = state_cur.process_physics(delta)
	if new: change_state(new)

##State's version of input(), called by Player. Automatically handles State changes.
func process_input(event: InputEvent) -> void:
	var new : State = state_cur.process_input(event)
	if new: change_state(new)
