extends Control
#Main script for End scene, handles signals from TitleBtn children.

func _on_start_pressed() -> void:
	#Change to title scene
	Transition.switch_scenes("res://UI/Title/title.tscn")
