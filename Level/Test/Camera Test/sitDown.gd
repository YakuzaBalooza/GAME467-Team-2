extends Area2D

@export var data: DialogueData = preload("res://UI/Dialogue/Data/dialogue_event1.tres")


func _on_body_entered(body: Node2D) -> void:
	if body is Player:
		DialogueMain.start(data)
