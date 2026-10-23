class_name Interactable extends Area2D

##The action to show in the InputPrompt for this Interactable.
@export var Action : String = "Interact"

var in_range: bool = false

func _ready() -> void:
	$InputPrompt.Action = Action
	$InputPrompt.setup()

func player_entered(body: Node2D) -> void:
	if body is Player:
		in_range = true
		$InputPrompt.set_state(true)

func player_exited(body: Node2D) -> void:
	if body is Player:
		in_range = false
		$InputPrompt.set_state(false)

func _unhandled_input(_event: InputEvent) -> void:
	if Input.is_action_pressed("Interact") and in_range:
		player_interact()

func player_interact() -> void:
	pass
