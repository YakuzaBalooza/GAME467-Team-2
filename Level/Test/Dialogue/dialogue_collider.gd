extends Area2D
#Main trigger for starting cutscenes.

##Dialogue data to use in cutscene.
@export var res : DialogueData

##Whether this cutscene has already been seen or not, if true then don't show it again.
var seen : bool = false

func _on_body_entered(body: Node2D) -> void:
	#Only trigger cutscene if body was player and we haven't already seen it
	if body is Player and !seen:
		seen = true
		
		#Typical cutscene start and end logic
		DialogueMain.start(res)
		body.state_machine.change_state(body.StateCutscene)
		await DialogueMain.on_finished
		body.state_machine.change_state(body.StateNormal)
