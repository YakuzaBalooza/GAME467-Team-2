extends Interactable

@export var data : DialogueData

func player_interact() -> void:
	if Global.player.state_machine.state_cur == Global.player.StateNormal:
		DialogueMain.start(data)
		Global.player.state_machine.change_state(Global.player.StateCutscene)
		await DialogueMain.on_finished
		Global.player.state_machine.change_state(Global.player.StateNormal)
