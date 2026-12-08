extends Node2D
#Main script for final level's map (despite it being named playtest 3).
#Handles the intro cutscene's special effects (background dim, music fade in).

##Dialogue data to use in cutscene.
@export var data_intro : DialogueData

func _ready() -> void:
	await get_tree().create_timer(0.25).timeout #Wait a bit after loading into scene
	
	#Start cutscene (player state, etc.)
	$Player.state_machine.change_state($Player.StateCutscene)
	DialogueMain.start(data_intro)
	await DialogueMain.on_finished
	
	#Fade rect out and fade music in when cutscene is done
	var tween := create_tween()
	tween.tween_property($ColorRect, "modulate", Color(1.0, 1.0, 1.0, 0.0), 0.5)
	fade_music_in()
	await tween.finished
	
	#Return player to normal state when fade tween is done
	$Player.state_machine.change_state($Player.StateNormal)

##Fades the game music in.
func fade_music_in() -> void:
	var music := create_tween()
	$Mw.volume_linear = 0.0
	music.tween_property($Mw, "volume_linear", 0.2, 1.0)
	$Mw.play()
