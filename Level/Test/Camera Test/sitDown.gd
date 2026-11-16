extends Area2D

@export var data: DialogueData

func _on_body_entered(body: Node2D) -> void:
	if body is Player:
		DialogueMain.start(data)
