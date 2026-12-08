class_name TextPrompt extends Area2D
#Displays the assigned InputPrompts on screen when the player enters.

##The InputPrompt to make appear when this space is entered.
@export var InputPrompts : Array[InputPrompt]

func _on_body_entered(body: Node2D) -> void:
	if body is Player: #Show prompts on collision enter
		do_state(true)

func _on_body_exited(body: Node2D) -> void:
	if body is Player: #Hide prompts on collision exit
		do_state(false)

##Changes the state of the assigned prompts (true for show, false for hide)
func do_state(b: bool) -> void:
	for i in InputPrompts:
		i.set_state(b)
