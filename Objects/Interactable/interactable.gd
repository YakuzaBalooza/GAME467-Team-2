class_name Interactable extends Area2D
#Base class for interactable objects, handles input if Player is colliding.
#Ended up going unused and replaced with collider triggers for cutscenes (people were missing these interactables before somehow).

##The action to show in the InputPrompt for this Interactable.
@export var Action : String = "Interact"

##Whether the player is in range of this interactable or not.
var in_range: bool = false

func _ready() -> void:
	#Initialize with updating InputPrompt's information
	$InputPrompt.Action = Action
	$InputPrompt.setup()

func player_entered(body: Node2D) -> void:
	if body is Player: #Allow for input when entering collision
		in_range = true
		$InputPrompt.set_state(true)

func player_exited(body: Node2D) -> void:
	if body is Player: #Disallow input when exiting collision
		in_range = false
		$InputPrompt.set_state(false)

func _unhandled_input(_event: InputEvent) -> void:
	if Input.is_action_pressed("Interact") and in_range:
		player_interact() #Call function for interaction if in range and input is made

##Handles logic for interactions, intended to be overwritten by children of Interactable.
func player_interact() -> void:
	pass
