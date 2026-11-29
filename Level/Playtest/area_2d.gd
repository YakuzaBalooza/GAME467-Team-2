extends Area2D

@export var rock : Rock
@export var data : DialogueData

var seen : bool = false

func _on_body_entered(body: Node2D) -> void:
	if body is Player and !seen:
		seen = true
		rock.global_position = global_position + Vector2(0,-350)
		body.state_machine.change_state(body.StateCutscene)
		DialogueMain.start(data)
		await DialogueMain.on_finished
		body.state_machine.change_state(body.StateNormal)
