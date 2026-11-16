extends Node2D

@export var data_intro : DialogueData

func _ready() -> void:
	await get_tree().create_timer(0.25).timeout
	$Player.state_machine.change_state($Player.StateCutscene)
	DialogueMain.start(data_intro)
	await DialogueMain.on_finished
	var tween := create_tween()
	tween.tween_property($ColorRect, "modulate", Color(1.0, 1.0, 1.0, 0.0), 0.5)
	await tween.finished
	$Player.state_machine.change_state($Player.StateNormal)
