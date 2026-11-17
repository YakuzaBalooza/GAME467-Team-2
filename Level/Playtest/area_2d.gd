extends Area2D

@export var rock : Rock
@export var data : DialogueData

func _ready() -> void:
	rock.freeze = true

func _on_body_entered(body: Node2D) -> void:
	if body is Player:
		call_deferred("go")
		body.state_machine.change_state(body.StateCutscene)
		DialogueMain.start(data)
		await DialogueMain.on_finished
		body.state_machine.change_state(body.StateNormal)

func go() -> void:
	rock.freeze = false
