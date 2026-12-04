class_name Deity extends Node2D

signal fade_in_done
signal fade_out_done

func _ready() -> void:
	hide()

func fade_in() -> void:
	show()
	$AnimationPlayer.play("fade_in")
	await $AnimationPlayer.animation_finished
	fade_in_done.emit()

func fade_out() -> void:
	$AnimationPlayer.play("fade_out")
	await $AnimationPlayer.animation_finished
	fade_out_done.emit()
