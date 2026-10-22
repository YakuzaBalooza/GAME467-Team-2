extends StaticBody2D

signal activated

var is_pressed := false

func hit() -> void:
	if is_pressed:
		return
	is_pressed = true
	activated.emit()
