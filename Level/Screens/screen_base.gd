@tool
extends Node2D

@export var DebugColor : Color = Color.WHITE

func _process(_delta: float) -> void:
	if Engine.is_editor_hint():
		$ObjScreen.modulate = DebugColor
