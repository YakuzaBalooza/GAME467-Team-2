extends Area2D
#This is an older script, and I believe a later or improved version was used for the
#(now scrapped) sit down interactable (replaced with simple collision enter).

##Dialogue data to use in cutscene.
@export var data: DialogueData

func _on_body_entered(body: Node2D) -> void:
	if body is Player:
		DialogueMain.start(data)
