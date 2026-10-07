class_name TextPrompt extends Area2D

##The InputPrompt to make appear when this space is entered.
@export var InputPrompts : Array[InputPrompt]

func _on_body_entered(body: Node2D) -> void:
	if body is Player:
		do_state(true)

func _on_body_exited(body: Node2D) -> void:
	if body is Player:
		do_state(false)

func do_state(b: bool) -> void:
	for i in InputPrompts:
		i.set_state(b)
