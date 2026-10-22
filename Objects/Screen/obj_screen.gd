class_name Screen extends Area2D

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

func enter_screen() -> void:
	print("hi")
	Global.cur_screen = self
	#Handle logic for camera movement.
	if Global.camera:
		Global.camera.set_target_position(global_position)
	
	#Handle logic for pausing player movement until transition is done.
	if Global.player:
		Global.player.state_machine.change_state(Global.player.StateTransition)
		player_inside = true

func _on_body_exited(body: Node2D) -> void:
	if body is Player:
		player_inside = false
