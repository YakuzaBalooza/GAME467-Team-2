extends Node2D

@export var data_intro : DialogueData

func _ready() -> void:
	await get_tree().create_timer(0.25).timeout
	$Player.state_machine.change_state($Player.StateCutscene)
	DialogueMain.start(data_intro)
	await DialogueMain.on_finished
	var tween := create_tween()
	tween.tween_property($ColorRect, "modulate", Color(1.0, 1.0, 1.0, 0.0), 0.5)
	fade_music_in()
	await tween.finished
	$Player.state_machine.change_state($Player.StateNormal)

func fade_music_in() -> void:
	var music := create_tween()
	$Mw.volume_linear = 0.0
	music.tween_property($Mw, "volume_linear", 0.2, 1.0)
	$Mw.play()
