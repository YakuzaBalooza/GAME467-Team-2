class_name State extends Node
#Parent class for States, which handle specific logic while a State is active.
#Based on: https://shaggydev.com/2023/10/08/godot-4-state-machines/

##The animation to play while in this State.
@export var animation : String

##The current reference to the Player, gotten from pass-through functions.
var parent : Player

##Logic for when entering this State.
func enter() -> void:
	pass

##Logic for when exiting this State.
func exit() -> void:
	pass

##Logic for each in-game frame when in this State.
##Return a State reference to automatically change States, else return null.
func process_frame(_delta: float) -> State:
	return null

##Logic for each physics frame when in this State. Physics frames occur a fixed number of times every second.
##Return a State reference to automatically change States, else return null.
func process_physics(_delta: float) -> State:
	return null

##Logic for input events when in this State. You can use "Input.[such and such]" if desired here.
##Return a State reference to automatically change States, else return null.
func process_input(_event: InputEvent) -> State:
	return null
