class_name GameCamera extends Camera2D

func _ready() -> void:
	Global.camera = self

##Change target position for this GameCamera.
##Position Smoothing is used to smoothly lerp to new_target.
func set_target_position(new_target: Vector2) -> void:
	global_position = new_target
