extends Node2D
#This script just plays the Butterfly decor's float animation.

func _ready() -> void:
	$AnimationPlayer.play("Float")
	$AnimationPlayer.advance(0)
	$AnimationPlayer.seek(randf_range(0,1))
