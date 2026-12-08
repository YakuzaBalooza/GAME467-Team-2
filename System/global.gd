extends Node
#This is a Global script and holds a variety of data needed by a variety of objects.

##Current reference to Player object.
var player : Player
##Current reference to Rock object.
var rock : Rock
##Current reference to GameCamera object.
var camera : GameCamera
##Current Screen the player is on/in, to prevent weird re-entry that might happen.
var cur_screen : Screen

#Logic for determining if player is using gamepad or KBM, for cosmetics only.
#This has been disabled because of issues with the checks for setting usingPad.
#We focused more on keyboard and mouse as the intended way to play anyways.

##Whether a gamepad is being used or not.
var usingPad : bool = false
#func _input(event: InputEvent) -> void:
	#if event is InputEventMouseMotion:
		#if event.relative.is_zero_approx():
			#usingPad = true
		#else:
			#usingPad = false
	#elif event is InputEventMouseButton:
		#usingPad = false
	#elif event is InputEventKey:
		#usingPad = false
	#else:
		#usingPad = true
