extends Control

func _on_start_pressed() -> void:
	get_tree().change_scene_to_file("res://Level/Playtest/playtest_2_map.tscn")

func _on_quit_pressed() -> void:
	get_tree().quit()
