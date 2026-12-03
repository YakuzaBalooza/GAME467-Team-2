extends Area2D

@export var bark_text : String = "Heavy..."
@export var bark_time : float = 3.0

var seen : bool = false

func _on_body_entered(body: Node2D) -> void:
	if body is Player and !seen:
		seen = true
		body.do_bark(bark_text, bark_time)
