extends Area2D

@export var res : DialogueData

func _on_body_entered(body: Node2D) -> void:
	if body is Player:
		if body.state_machine.state_cur == body.StateNormal:
			DialogueMain.start(res)
			body.state_machine.change_state(body.StateCutscene)
			await DialogueMain.on_finished
			body.state_machine.change_state(body.StateNormal)
