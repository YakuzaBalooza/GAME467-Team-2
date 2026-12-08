extends Area2D
#Calls do_bark() in colliding Player, which shows given text for given time in speech bubble.

##The text message to display on screen.
@export var bark_text : String = "Heavy..."
##How long (in seconds) to display the text message for.
@export var bark_time : float = 3.0

##Whether this bark has already been seen or not, if true then don't show it again.
var seen : bool = false

func _on_body_entered(body: Node2D) -> void:
	#Only trigger bark if body was player and we haven't already seen it
	if body is Player and !seen:
		seen = true
		body.do_bark(bark_text, bark_time)
