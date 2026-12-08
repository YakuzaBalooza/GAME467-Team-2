class_name Deity extends Node2D
#Deity is the big spirit at the top of the mountain.
#This script just handles the animations for the final cutscene for this character.

##Emitted when the Deity's fade in animation is finished.
signal fade_in_done
##Emitted when the Deity's fade out animation is finished.
signal fade_out_done

func _ready() -> void:
	#Hide the Deity on start to prevent it possibly being visible.
	hide()

##Fades the Deity in.
func fade_in() -> void:
	show()
	$AnimationPlayer.play("fade_in")
	await $AnimationPlayer.animation_finished
	fade_in_done.emit()

##Fades the Deity out.
func fade_out() -> void:
	$AnimationPlayer.play("fade_out")
	await $AnimationPlayer.animation_finished
	fade_out_done.emit()
