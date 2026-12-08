extends Interactable
#Child of Interactable class, triggers cutscene when interacted with.
#Ended up going unused and replaced with collider triggers for cutscenes (people were missing these interactables before somehow).

##Dialogue data to use in cutscene.
@export var data : DialogueData
##If true, go to title when cutscene is finished (for playtest 2).
@export var go_to_title : bool = false

##Whether this cutscene has already been seen or not, if true then don't show it again.
var seen : bool = false

func player_interact() -> void:
	#Only trigger cutscene if haven't already seen it
	if Global.player.state_machine.state_cur == Global.player.StateNormal and !seen:
		seen = true
		#Start cutscene
		DialogueMain.start(data)
		Global.player.state_machine.change_state(Global.player.StateCutscene)
		await DialogueMain.on_finished
		#Go to title if enabled, else normal cutscene exit
		if go_to_title:
			Transition.switch_scenes("res://UI/Title/title.tscn")
		else:
			Global.player.state_machine.change_state(Global.player.StateNormal)
