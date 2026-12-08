@tool #Tool script because of DebugColor logic
extends Node2D
#ScreenBase is the base level scene used for each screen/level.
#It has the nodes (both objects and "folders") that all levels utilize.

##The debug color to modulate this screen to, for use in editor.[br]
##[br]
##This was mostly for "sectioning off" each "act" of the bigger levels to keep track of what's been done.
@export var DebugColor : Color = Color.WHITE

func _process(_delta: float) -> void:
	if Engine.is_editor_hint():
		$ObjScreen.modulate = DebugColor #Modulate ObjScreen using debug color
