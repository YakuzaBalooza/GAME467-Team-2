extends Interactable

@export var data : DialogueData
@export var go_to_title : bool = false

var seen : bool = false

func player_interact() -> void:
	if Global.player.state_machine.state_cur == Global.player.StateNormal and !seen:
		seen = true
		DialogueMain.start(data)
		Global.player.state_machine.change_state(Global.player.StateCutscene)
		await DialogueMain.on_finished
		if go_to_title:
			Transition.switch_scenes("res://UI/Title/title.tscn")
		else:
			Global.player.state_machine.change_state(Global.player.StateNormal)
