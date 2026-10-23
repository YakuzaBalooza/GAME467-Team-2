extends Interactable

@export var data : DialogueData

func player_interact() -> void:
	DialogueMain.start(data)
	Global.player.state_machine.change_state(Global.player.StateCutscene)
	await DialogueMain.on_finished
	Transition.switch_scenes("res://UI/Title/title.tscn")
