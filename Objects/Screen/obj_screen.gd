class_name Screen extends Area2D
#Screen is the trigger used to transition the player from one screen/level to another.

##Whether or not the player is inside this Screen, used to prevent reentry from within.
var player_inside : bool = false

func _on_body_entered(body: Node2D) -> void:
	#Only change screens if the Player entered the screen's collision.
	#AND if this is different from cur_screen, to prevent weird re-entry stuff.
	if body is Player:
		if Global.cur_screen:
			if not Global.cur_screen == self and !player_inside:
				enter_screen()
		else:
			enter_screen()

##Enter this screen, putting the player and camera into transitionary states.
func enter_screen() -> void:
	Global.cur_screen = self #Save global reference to current screen (self)
	#Handle logic for camera movement.
	if Global.camera:
		Global.camera.set_target_position(global_position)
	
	#Handle logic for transition movement until transition is done.
	if Global.player:
		Global.player.state_machine.change_state(Global.player.StateTransition)
		player_inside = true

func _on_body_exited(body: Node2D) -> void:
	if body is Player: #Reset player_inside on collision exit
		player_inside = false
