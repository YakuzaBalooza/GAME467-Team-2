class_name FinalMgr extends Node2D
#This class handles everything with final cutscene, including animation and data.

#References to nodes in scene for animations
var player : Player
var rock : Rock
@export var deity : Deity
@export var corin : Corin

#Dialogue data for each "step" of final cutscene, array index = step index
@export var data : Array[DialogueData]

#Reference to off screen Area2D trigger for ending fade portion
@export var trigger : Area2D

#Reference to ColorRect for ending fade portion
@export var rect : ColorRect

##Triggers the final cutscene.
func the_entire_ending() -> void:
	#Set up player and do first scene step
	player = Global.player
	rock = Global.rock
	player.state_machine.change_state(player.StateCutscene)
	DialogueMain.start(data[0])
	await DialogueMain.on_finished
	
	#Deity fade in appear, next step
	deity.fade_in()
	await deity.fade_in_done
	DialogueMain.start(data[1])
	await DialogueMain.on_finished
	
	#Rock transforms back into human, next step
	corin.fade_in()
	await corin.fade_in_half
	rock.hide()
	await corin.fade_in_done
	DialogueMain.start(data[2])
	await DialogueMain.on_finished
	
	#Deity fades away, next step
	deity.fade_out()
	await deity.fade_out_done
	DialogueMain.start(data[3])
	await DialogueMain.on_finished
	
	#Leif and Corin walk off
	player.start_final_walk()
	corin.start_final_walk()
	
	#Wait until trigger hit before starting elaborate fade out sequence
	await trigger.body_entered
	var tween_fade := create_tween()
	tween_fade.set_parallel()
	tween_fade.tween_property(rect, "modulate", Color(0.0, 0.0, 0.0, 1.0), 0.5)
	tween_fade.tween_property($"../../../../Mw", "volume_linear", 0.0, 0.5)
	await tween_fade.finished
	
	#Before switch to "The End" scene, have last dialogue exchange
	DialogueMain.start(data[4])
	await DialogueMain.on_finished
	await get_tree().create_timer(0.5).timeout
	
	#Finally, switch to "The End" scene
	Transition.switch_scenes("res://UI/End/the_end.tscn")

func _on_area_2d_body_entered(body: Node2D) -> void:
	if body is Player:
		the_entire_ending() #Start final cutscene when Player collides
