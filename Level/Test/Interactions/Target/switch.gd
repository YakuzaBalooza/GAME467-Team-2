extends StaticBody2D
#This is an older iteration of the Switch object.
#See ObjSwitch for the final game's iteration.

##Emitted when this Switch has been activated.
signal activated

##Whether or not this Switch has been pressed already.
var is_pressed := false

func hit() -> void:
	if is_pressed: #Don't do anything if already pressed
		return
	is_pressed = true
	activated.emit()
