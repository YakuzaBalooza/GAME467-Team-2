class_name GameCamera extends Camera2D
#GameCamera is the main camera used in the game scene.
#A unique class is used for the convenience of a function to change target position.

func _ready() -> void:
	#Initialize global reference to self
	Global.camera = self

##Change target position for this GameCamera.[br]
##Position Smoothing is used to smoothly lerp to new_target.
func set_target_position(new_target: Vector2) -> void:
	global_position = new_target
