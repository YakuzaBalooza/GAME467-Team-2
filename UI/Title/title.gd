extends Control
#Main script for Title scene, handles signals from TitleBtn children.

func _on_start_pressed() -> void:
	#Change to main game scene
	Transition.switch_scenes("res://Level/Playtest/playtest_3_map.tscn")

func _on_quit_pressed() -> void:
	#Quit the game (this button should be hidden though for web build!)
	get_tree().quit()
