extends Control

func _on_start_pressed() -> void:
	Transition.switch_scenes("res://Level/Playtest/playtest_3_map.tscn")

func _on_quit_pressed() -> void:
	get_tree().quit()
