extends Area2D
#This script is used for the Rock Get cutscene.

##Reference to Rock in scene.
@export var rock : Rock
##Dialogue data to use in cutscene.
@export var data : DialogueData

##Whether this cutscene has already been seen or not, if true then don't show it again.
var seen : bool = false

func _on_body_entered(body: Node2D) -> void:
	#Only trigger cutscene if body was player and we haven't already seen it
	if body is Player and !seen:
		seen = true
		#Move Rock into air
		rock.global_position = global_position + Vector2(0,-15)
		
		#Typical cutscene start and end logic
		body.state_machine.change_state(body.StateCutscene)
		DialogueMain.start(data)
		await DialogueMain.on_finished
		body.state_machine.change_state(body.StateNormal)
