extends Area2D

@export var res : DialogueData

var seen : bool = false

func _on_body_entered(body: Node2D) -> void:
	if body is Player and !seen:
		seen = true
		DialogueMain.start(res)
		body.state_machine.change_state(body.StateCutscene)
		await DialogueMain.on_finished
		body.state_machine.change_state(body.StateNormal)
